# CourierDesk Sync Protocol

Version 1.0 (2026-12-13). The app is **offline-first**: Drift/SQLite on
the device is the source of truth for the UI. The server is a replica
and multi-device hub. With no account signed in, the app behaves exactly
like the offline-only build — sync is strictly opt-in.

Server: Fastify/TypeScript + PostgreSQL 16 behind Caddy, deployed with
Docker Compose on the owner's instabox box (`infra/` in this repo).
Pilot ingress: the instabox published URL for port 8080.

## Principles

1. Writes happen locally first, in one Drift transaction together with
   an outbox row (schema v4). Nothing is ever lost offline.
2. Payments are an append-only ledger on both sides. Paid totals and
   payment status are always derived; the server recomputes them and
   ignores client-supplied derived values.
3. Every push op carries a unique `mutationId`; the server dedupes by
   `(account_id, mutation_id)`, so retries after network failure are safe.
4. Conflicts never overwrite silently: the server returns its copy and
   the client resolves it automatically (see "Conflict automation"), keeping
   the losing side in the event history rather than discarding it silently.
5. Tenant isolation: every row carries `account_id`; the API scopes all
   queries from the JWT claims, never from client-sent account ids.

## Endpoints

| Method & path | Auth | Purpose |
|---|---|---|
| `GET /healthz` | none | Liveness (also the keepalive wake target) |
| `POST /v1/auth/login` | — | `{email, password, deviceName}` → tokens + deviceId |
| `POST /v1/auth/refresh` | refresh token | Rotates refresh token; replaying a rotated-away token revokes the device |
| `POST /v1/auth/logout` | access | Revokes this device |
| `POST /v1/auth/change-password` | access | Verifies current password, revokes other devices |
| `GET /v1/me` | access | User, account, epoch, device |
| `POST /v1/sync/push` | access | Batch of ops (≤200), per-op results |
| `GET /v1/sync/pull?since=&limit=&epoch=` | access | Delta page from the change feed |
| `GET /v1/sync/status` | access | Latest seq, epoch, server time |
| `GET/POST /v1/admin/users`, `POST /v1/admin/users/:id/access`, `POST /v1/admin/users/:id/reset-password` | owner | User management (Phase 4) |
| `GET /v1/admin/reset-requests`, `POST /v1/admin/reset-requests/:id/approve` | owner | Approve password-reset requests (mints the code) |
| `POST /v1/auth/request-reset` | — | Files a password-reset request (always answers ok) |
| `POST /v1/auth/reset-with-code` | — | Resets the password with an admin-approved 6-digit code |

Errors: `{ "error": { "code": "...", "message": "..." } }` with 400
validation, 401 auth, 429 login rate-limit.

Access tokens are HS256 JWTs (15 min). Refresh tokens are opaque,
rotating, stored hashed per device (90 days sliding).

## Push

```json
POST /v1/sync/push
{ "protocol": 1, "ops": [
  { "mutationId": "019…uuidv7", "entity": "bills", "entityId": "b-…",
    "op": "upsert", "baseSeq": 12, "payload": { …BackupCodec v5 shape… } }
]}
```

Payloads use exactly the `BackupCodec` v5 JSON shapes (bills, payments,
bulk documents, customers, expenses, complaints, bill activity,
remittances, invoices). The server validates
with Zod schemas mirroring those shapes: money is integer paise ≥ 0,
quantity 1–5000, `actualKnown: false` only for CREDIT accounts.

Per-op results:

- `accepted` (+ `serverSeq`): applied; change-feed row written.
- `conflict` (+ `serverVersion`, `serverPayload`): `baseSeq` did not
  match the server's current version; nothing was overwritten.
- `rejected` (+ `error`): validation or rule failure; client parks the op.

Payments (`bill_payments`) are insert-only and dedupe by id — two devices
recording payments merge by derivation. Deletes of payments are rejected
except through the account reset op.

### Account reset (epoch)

`{ "entity": "_account", "op": "reset", "payload": { "epoch": N } }`
with `N` greater than the account epoch wipes all tenant rows and the
change feed atomically and sets the new epoch. Other devices detect the
epoch change on pull, wipe locally, and full-sync from 0 — a stale device
can never resurrect cleared data.

## Pull

`GET /v1/sync/pull?since=<seq>&limit=500&epoch=<known epoch>`

Response: `{ epoch, epochMismatch, resyncRequired, changes[], cursor, hasMore, latestSeq }`

Each change: `{ seq, entity, entityId, op: upsert|delete, payload|null }`.
Bill payloads carry the server-derived `paidPaise`. Cursor paging only
(never OFFSET). If the client's epoch is stale, or its cursor fell behind
the purge horizon, `epochMismatch`/`resyncRequired` tell it to wipe local
synced tables and pull from 0.

## Change feed & versions

`sync_changes(seq BIGSERIAL, account_id, entity, entity_id, op)` is the
single ordered feed per account. Each entity row stores `version_seq` =
the seq of its last accepted change; that is the `baseSeq` clients push
against. Tombstones (`deleted_at`) are purged with their change rows
after 90 days by a nightly job (clients behind the horizon resync).

## Client engine (lib/core/sync/)

- Outbox rows are written in the same Drift transaction as the entity
  change (`persistWithOutbox` in demo_providers via controllers).
- `SyncCoordinator.syncNow()` is single-flight: push (≤200/page) then
  pull until `!hasMore`, then controllers reload from Drift.
- Triggers: app start, foreground resume, connectivity restored,
  600 ms-debounced after local writes, a 2-minute periodic timer while
  the app is open, and manual Sync now (Cloud sync screen button and
  the status strip on Bills/Customers).
- Failures: token refresh once on 401; network errors back off
  (2s…60s cap + upcoming attempts park on `rejected` with the server
  error shown in Settings → Cloud sync). Every failure is classified by
  `lib/core/sync/sync_errors.dart` (`describeSyncFailure`) so the words
  match the cause: hosting cooldown, offline, expired session, other.
- **Hosting cooldown:** a 409 with `machine_cooldown` (instabox free-plan
  pause) sets a cooldown until the provider's `retryAfterSeconds`.
  Automatic attempts (start, connectivity, 2-minute timer, backoff) wait
  out that window instead of earning another 409, the message names the
  resume time ("paused by its provider until 4:05 PM"), and the event is
  recorded as `sync_cooldown`. Manual **Sync now** always runs and shows
  the live reason. The mobile sign-in screen maps the same error, so a
  pause never reads like a wrong server address.
- Conflicts are resolved automatically (see "Conflict automation"). Rows
  left in `sync_conflicts` by older app versions can still be resolved by
  hand with **Keep mine** (re-push against the server version, audited) or
  **Use server**.

## Conflict automation

Three mechanisms keep sync converging without a person:

1. **Rebase before push.** Every queued upsert is sent with
   `baseSeq = max(queued baseSeq, the sync version this device last pulled
   for that row)`. A stale base sequence is the main source of conflicts, so
   a device that has already seen the server's change no longer conflicts
   with it.
2. **Automatic resolution.** If the server still answers `conflict`:
   the server payload is applied and its version kept when it carries a
   newer `updatedAt` than the local payload; immutable ledgers (payments,
   bill activity) always keep the cloud copy; otherwise the local edit is
   re-pushed on top of the server version. Each decision is recorded as a
   `conflict_auto_resolved` event; the manual inbox stays empty for new
   conflicts.
3. **Rejected ops never block the queue.** A `rejected` op (a schema
   validation error, e.g. an old remittance snapshot without
   `periodStart`) is dropped from the outbox and, when the current local row
   would produce a different payload, re-queued from that row. When the
   payload would be identical, it is dropped for good. Either way it is
   recorded as a `sync_rejected` event and the rest of the queue continues.
   The initial upload sweep covers remittances and invoices too, so unsynced
   rows of those entities converge on the next start or sign-in.

## Keepalive & box lifecycle

The instabox free plan idle-pauses after ~30 min and caps each run
(120 min growing with use toward 480 min) with cooldowns after runtime
expiry. Mitigations, in order of importance:

1. **External watchdog** (`infra/keepalive/keepalive.sh`, PC cron every
   25 min, plus an optional GitHub Actions schedule): a GET to the
   published `/healthz` wakes an idle-paused box and counts as use.
2. **In-box systemd timers** (`infra/box-setup.sh`): stack at boot,
   25-min in-box ping, nightly 02:15 `pg_dump` backup (14 dumps kept).
3. **Client tolerance:** 20–60 s timeouts, retry/backoff, and full
   offline operation mean pauses only delay sync — they never lose data.

A published-port request wakes an idle-paused box; a user-stopped box
must be started manually (`instabox start`). Long-term production
recommendation: a paid always-on plan or small VPS (see DECISIONS).

## Backups

- Server: nightly `pg_dump` (custom format) on the box +
  `instabox pull` copies to the owner PC. Restore drill per release.
- Device: plain-JSON backup **v5** is the disaster path (carries bills,
  payments, bulk documents, customers, expenses, complaints, bill activity,
  remittances and invoices; v1–v4 files still restore).

## Sync analysis & indicators

- Every sync outcome is appended to the local `sync_events` history
  (schema v5, newest 100 kept): successes with pushed/pulled counts and
  duration, failures/rejections with the reason, sign-in/out, conflict
  detection and resolution. Settings → Cloud sync → **Sync analysis**
  shows the last result, pending uploads grouped by entity, and the
  recent activity list.
- Indicators (icon + text, never colour alone): Home header cloud icon
  (off / syncing / done, amber dot = pending, red dot = conflicts or
  failure), a slim status strip under the stats card on Bills and
  Customers (hidden while signed out), and the status card on the
  Cloud sync screen. Tapping the strip syncs now, or opens Cloud sync
  when conflicts need a decision.

## Bill activity entity

`bill_activity` (schema v6 client / server migration 0002) is an
append-only synced entity like payments: created, edited (with a
field-diff summary), amount set, payment recorded, tracking/status
changes, tracking-ID changes, quantity changes, bulk document
completed/updated/deleted, and bill deleted. Activity rows survive bill
deletion (audit retention) and are included in backup files
(`billActivity`, backup version 4 — older files restore with none).

## Remittance + invoice entities (schema v7, server migration 0003)

`remittances` and `invoices` sync like bills/customers (versioned rows,
tombstone deletes, conflict on stale baseSeq). Invoice lines travel as the
`lines_json` TEXT column (the client encodes its line snapshots into one
JSON string; backup files embed them as a list — the codec accepts both).
Backup version 5 carries both collections; older files restore with none.
The server must run migration 0003 before clients push these entities —
older servers reject unknown entities per-op and the client keeps them
queued offline-first.

## Roles & password reset (Phase 4, server 0005)

Accounts have roles (`owner` = admin, `staff`). The JWT carries the role;
admin routes (`/v1/admin/*`) require `owner` server-side (403 otherwise):
list/create users, disable/enable (self-disable and last-admin-disable
refused, devices revoked), direct password reset. Password recovery has
no email: `POST /v1/auth/request-reset` always answers ok (no account
enumeration) and files a pending request; an admin approves it in Users &
access, which mints a 6-digit code shown **once** to the admin (15-minute,
single-use, hash-only storage); the user submits it via
`/v1/auth/reset-with-code`. Staff clients hide user management and lock
business-profile/commission editing; the server guard is authoritative
for user management. The seeded owner from `seed.ts` is the first admin.

## Client roles (Phase 4)

Login/refresh responses carry `user.role`; the client persists it with the
session (`cd.role`) and exposes `SyncUiState.isAdmin` (role `owner`). Staff
accounts: user management entry points are hidden (mobile Cloud sync →
Users & access; desktop Settings category) and Business profile +
commission are read-only with a lock banner; the server's admin guard
remains authoritative for user management itself. Forgot password runs
entirely in-app: request → admin approves in Users & access and hands over
the 6-digit code → reset with the code (all devices of that user are
signed out by a reset).

## Desktop clients (v2.0.0)

No protocol (wire machinery) change. Desktop uses the same auth, outbox, push/pull, conflict and
epoch-reset flow as Android; sign-in is unified — email + password only,
with the device name auto-derived client-side ("This phone" / "This
computer", no separate sync identity). The only platform differences are seams:
secure-token storage (libsecret/DPAPI with a session fallback when no keyring
exists) and connectivity detection. Desktop never sends UI preferences, window
state or saved views to the server.
