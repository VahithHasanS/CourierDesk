# Decisions

Last updated: 2026-12-15 IST (D5.7 audit)

Architecture Decision Records. New decisions are appended, never rewritten. Format: context, decision, consequences.

## ADR-001 — Offline-first local database

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The branch is a single phone, unreliable connectivity, and private customer data. Cloud sync adds accounts, servers, cost and failure modes.

**Decision:** Store everything locally in SQLite via Drift. Provide encrypted export/import and automatic local snapshots. Cloud sync is a future, opt-in repository layer.

**Consequences:** Works offline, no recurring cost, data ownership. The user must back up. Schema must be sync-ready (UUIDs, timestamps, soft delete, branch id).

## ADR-002 — Flutter, Riverpod, go_router, Drift

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** Need a premium Android phone/tablet app now and Windows/Linux later, with strong testability.

**Decision:** Flutter + Material 3; Riverpod for state; go_router for navigation; Drift for typed SQL and reactive queries; Freezed for models.

**Consequences:** One codebase, good desktop path, strong typing. Requires code generation and discipline. Avoid Android-only APIs in domain/data layers.

## ADR-003 — Money in integer paise, weight in grams

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** Floating-point money causes reconciliation bugs; courier weights are fractional.

**Decision:** Store all money as integer paise and weight as integer grams. Format at the edge.

**Consequences:** Exact arithmetic and safe aggregation. Every input parser and report must respect the unit.

## ADR-004 — Payment status is derived

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** An editable "paid" dropdown would drift from the actual payments and destroy trust.

**Decision:** Derive status from the payment ledger: 0 = Unpaid, partial = Pending, paid ≥ actual = Paid. Corrections use adjustment payments with audit notes.

**Consequences:** Always consistent. Slightly more UI for corrections. Payment edits are traceable.

## ADR-005 — Branch collects and remits; settlement module

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The branch collects the full amount from customers and remits the courier share weekly. Without a settlement ledger, cash and payable are unknowable.

**Decision:** Snapshot commission and courier payable per bill; add weekly remittances, payable, remitted and outstanding. Remittances are pass-through, not expenses.

**Consequences:** Accurate cash and profit. v1 reconciles at period/partner level, not per-bill; allocation can be added later.

## ADR-006 — Commission is configurable; never invented

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The exact branch percentage is not yet known and may vary by partner or source.

**Decision:** Commission rules are data (percentage or fixed, effective dates, partner/source, priority). The onboarding requires the rate. If unset, show a setup prompt and flag reports; never display a fabricated rate.

**Consequences:** Honest reports. Requires a short setup step and rule resolution tests.

## ADR-007 — English now, Tamil-ready

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The branch operates in Tamil Nadu, but the user chose English at launch.

**Decision:** Externalise every string with ARB; use `en_IN` formatting; bundle fonts that support Tamil for future enablement.

**Consequences:** No rewrite for Tamil. Slightly more discipline in widgets.

## ADR-008 — Physical phone + Chrome testing

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** No emulator is installed; the user can connect an Android phone.

**Decision:** Use Chrome for fast visual iteration and a physical Android phone for real rendering, haptics, PDF, sharing and performance. Use widget/golden tests for tablet widths until a tablet is available.

**Consequences:** Real-device confidence. Tablet layout must be verified structurally, not only visually.

## ADR-009 — Signed APK sideload for v1

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The app is for one branch; Play Store review and account setup add delay.

**Decision:** Build and sign an APK, install directly, keep the keystore safe. Prepare for Play Store later.

**Consequences:** Fast delivery. The user must retain the keystore for updates.

## ADR-010 — Documentation as durable memory

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** Chat history is lost; the project spans many sessions and future agents.

**Decision:** Root `AGENTS.md` is the auto-loaded contract. `docs/` is the source of truth. A docs-sync subagent and `tool/docs_check.sh` enforce freshness. Docs are committed with code.

**Consequences:** Fresh starts are safe. Documentation is part of definition of done.

## ADR-011 — No COD or extra charges in v1

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The bill specification contains only actual and paid amounts.

**Decision:** Do not add COD, service charge or GST now. Keep the schema additive for later.

**Consequences:** Simpler forms and reports. A future migration will add charge lines.

## ADR-012 — Future desktop without a rewrite

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** Windows and Linux are future targets.

**Decision:** Keep domain/data layers platform-agnostic; put haptics, notifications, biometrics, sharing and file pickers behind interfaces; use responsive layouts.

**Consequences:** Slightly more upfront abstraction. Desktop later is packaging and platform services, not a rewrite.

## ADR-013 — Release first: finish v1.0 before future features

**Date:** 2026-12-11 · **Status:** Accepted (owner-approved)

**Context:** Core screens exist, but the payments ledger table, printable bill, real backup restore and notification scheduling are missing. The owner chose a daily-usable v1.0 over more features.

**Decision:** Phase 1.5 sequence — payments ledger (schema v2) + commission snapshot → A5 PDF documents → local-file backup v2 → notification engine → signed v1.0.0 release and on-device trial. Future items (sync, OCR, courier APIs, Play Store) wait until v1.0 has run daily for 4–8 weeks.

**Consequences:** Money auditability and printing land before polish. Tablet-specific QA is deferred (ADR-016).

## ADR-014 — Commission is 25%, editable, snapshotted per bill

**Date:** 2026-12-11 · **Status:** Accepted (supersedes the "rate unknown" part of ADR-006)

**Context:** The owner confirmed the branch commission is 25% of the actual amount and wants it editable in Settings at any time.

**Decision:** Default rate 2500 basis points stored in settings (never hard-coded in calculations). Every bill snapshots the rate in force at booking; settlements and reports use the snapshot. Changing the setting affects future bills only. Flat percentage on actual until the owner says it varies by partner/source (Q-02).

**Consequences:** Accurate money from day one, honest history. Settings UI must explain "applies to new bills".

## ADR-015 — A5 portrait printed documents with amount in words

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The branch has a normal printer (no thermal printer). Bills and statements are paper documents customers keep.

**Decision:** Bills/invoices and statements are generated as A5 portrait PDFs (148×210 mm), neat/clean, printer-friendly, amount in words in Indian numbering. Print via system print sheet; share the PDF file.

**Consequences:** One design system for documents; business profile fields (name/address/phone) appear in headers from Settings data.

## ADR-016 — Backup is a plain local file; phone now, tablet later

**Date:** 2026-12-11 · **Status:** Accepted (supersedes "encrypted export" in ADR-001 and Q-12 default)

**Context:** The owner does not want password encryption and will keep the backup as a local file. The app will run on a phone first; a tablet may be used at the counter in future.

**Decision:** Export/restore use plain JSON files chosen by the user (file picker), previewed before replace, with a plain-language warning that the file contains business data. v1.0 targets the phone; tablet layouts remain responsive-tested, with dedicated tablet QA when hardware exists.

**Consequences:** Simpler backup UX, no password-loss risk. File must be stored safely by the user; Drive/cloud copies are a future opt-in.

## ADR-017 — Small/Bulk tab segmentation

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The Bills screen needs to support two distinct bill entry modes with different validation rules, To-segment requirements, and completion workflows. A single list would conflate small and bulk concerns.

**Decision:** The Bills screen uses top-segmented tabs "Small bills" and "Bulk bills" (AppSegmented<BillKind>). Small bills show the From/To segments, Tracking ID field, and Bookings/Shipments filter. Bulk bills hide the To fields, show "No of documents" (1–5000), and show a BulkFilter (All/In progress/Completed/Amount pending). The FAB on the Bills tab mirrors the visible kind; Home FAB always creates a small bill. Changing kind resets the form to a clean state.

**Consequences:** UI has two modes within one screen. Navigation logic must reset form state on kind change. Bulk-document completion is a new UX flow (add/edit/remove documents per bill). Reports must distinguish small vs bulk bookings.

## ADR-018 — CREDIT amount pending and per-bill commission snapshot

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** The branch uses CREDIT customers who may not know the exact amount upfront. The commission rate (25%) is confirmed but must be snapshotted per bill so history does not mutate when the rate changes.

**Decision:** When `actualKnown` is false, the bill status is "Amount pending". The bill is still saved and counts as a booking; payments accumulate but `actualPaise` stays 0 and `commissionPaise` is excluded from gross/commission until the amount is priced. The `commissionRateBp` is snapshotted at creation via `register()`. Changing the global rate in Settings affects only future bills. Reports flag bills with `actualKnown == false` and `commissionRateBp == 0`.

**Consequences:** Honest history. Reports must exclude pending amounts from gross/commission totals. The "Set amount" action (sheet) allows the user to price a pending bill later.

## ADR-019 — Bulk documents and per-document completion

**Date:** 2026-12-11 · **Status:** Accepted

**Context:** Bulk bills group many documents under one bill entry. Each document needs its own consignee details, tracking ID, and shipment status. The bulk receipt PDF must show all documents and their completion progress.

**Decision:** A new Drift table `bulk_documents_table` stores per-document data: id, bill_id, to_name, to_city, to_phone, to_pincode, to_address, tracking_id?, status (ShipmentStatus, default booked), created_at, updated_at. The Bills screen shows a progress tile ("X of Y documents completed"). Users can add/edit/remove documents via a sheet. Each document has its own status timeline. The bulk receipt PDF (`buildBulkReceipt`) renders the bill header, document table with consignee details, payments, and signatures. No per-document invoices are generated — one bulk receipt per bill.

**Consequences:** New database table and DAO methods. Composer must send quantity and kind. Detail screen shows document rows with print/share. Reports must count bulk documents as bookings (quantity) and track their stages independently.

## ADR-020 — Offline-first sync: device is source of truth, server is replica

Accepted 2026-12-13. Drift/SQLite remains authoritative for the UI; all
writes commit locally with an outbox op in the same transaction. The
cloud (self-hosted backend) is a replica/hub. No account = identical
offline behaviour. Sync triggers: start, foreground, connectivity
restored, write (debounced), manual.

## ADR-021 — Custom delta protocol instead of CRDT/off-the-shelf engines

Accepted 2026-12-13. Push (batched, idempotent by mutationId) + pull
(cursor over a BIGSERIAL change feed) over HTTPS/JSON, payloads equal to
BackupCodec v3 shapes. PowerSync/ElectricSQL/Replicache were considered
and rejected for v1: operational weight (MongoDB/services) and Flutter
maturity vs. a simple single-branch domain. Revisit if multi-branch
real-time collaboration is ever required.

## ADR-022 — Backend stack and hosting: Fastify + PostgreSQL + Caddy on instabox

Accepted 2026-12-13. TypeScript API (Fastify, Zod validation, raw `pg`
with versioned SQL migrations), PostgreSQL 16, Caddy reverse proxy,
Docker Compose on the owner's instabox VM under
`/data/home/courierdesk/`. Pilot ingress is the instabox published URL
(port 8080); it wakes an idle-paused box on request. Free-plan runtime
caps/cooldowns are accepted for the pilot because the client is
offline-first; production recommendation is a paid always-on plan or a
small VPS. Systemd timers on the box handle boot, keepalive ping and
nightly pg_dump backups; an external watchdog (owner PC cron / optional
GitHub Actions schedule) pings /healthz every 25 minutes.

## ADR-023 — Closed signup, one owner login, rotating device refresh tokens

Accepted 2026-12-13. Owners are seeded by CLI on the server; there is no
registration endpoint. Passwords are hashed with built-in scrypt;
access tokens are short-lived HS256 JWTs (15 min); refresh tokens are
opaque, rotating, hashed at rest per device, and reuse of a rotated
token revokes the device. One login across devices in v1 (staff role in
schema, no staff UI yet).
(2026-12-14 update) Phase 4 supersedes the last clause: staff UI shipped
(Users & access, staff business-profile lock, admin-approved reset codes) —
see ADR-037.

## ADR-024 — Conflicts: server copy wins by default, user resolves; payments immutable

Accepted 2026-12-13. Mutable entities carry a server version sequence;
stale pushes return the server copy and record a conflict for explicit
Keep mine / Use server resolution. Payments are insert-only and merge by
derivation, so they never conflict. Money fields are re-derived
server-side from the ledger; client-sent derived values are ignored.
Deletes are tombstones (90-day purge); account RESET bumps a sync epoch
so stale devices wipe and re-pull rather than resurrecting rows.

## ADR-025 — Bill editing, deletion and synced activity history

Accepted 2026-12-13. Editing reuses the composer (edit mode) rather than
a separate form; paid-now is read-only in edit mode because the ledger
is the money authority. Deletion cascades locally and syncs as a
tombstone; activity rows are retained for audit. `bill_activity` is an
append-only synced entity (schema v6 / server migration 0002), recorded
by controllers at mutation time with human-readable diffs for edits.

## ADR-026 — Desktop edition, separate shell and router, additive not a fork

Accepted 2026-12-13. The desktop editions (Linux, Windows) share the same
Dart codebase, Drift database, sync engine and business logic as Android.
Desktop gets its own `DesktopShell` and its own router rather than
modifying `AdaptiveShell`/`app/router.dart`, so a desktop regression
cannot break the shipped mobile navigation. Screens, providers, insights
and PDF services are reused, never re-implemented. Unifying routers is
revisited only after v2.0.0.

## ADR-027 — Desktop navigation: rail + command bar, desktop-first 8 destinations

Accepted 2026-12-13. Desktop uses a custom left rail (extended ≥1400,
icon-only below) plus a top command bar, not `NavigationRail` and not a
bottom bar. Destinations: Home, Bills, Customers, Shipments, Money,
Reports, Complaints, Settings. Mobile keeps its five-destination shell.
Desktop has room for first-class Reports/Shipments; hiding them to match
mobile would waste the form factor.
(2026-12-14 update) Phase 3 grows the rail from eight to ten destinations
(Invoices after Bills, Remittance after Money; `Ctrl+9`/`Ctrl+0`). ADR-036.

## ADR-028 — Virtualised two-dimensional grid via `two_dimensional_scrollables`

Accepted 2026-12-13 (implementation in D2). A single
`DesktopDataGrid` wraps `two_dimensional_scrollables` for sticky headers,
pinned first column, virtualised rows and horizontal scrolling. Building
one grid component, rather than one per screen, keeps sorting, selection,
keyboard navigation, column preferences and density consistent. 10k-row
target; no nested `ListView` per row.
(2026-12-14 update) Implemented as `DesktopDataGrid` in D2.1
(`lib/core/widgets/desktop/data_grid/`); see
[`evidence/desktop/d2.1-data-grid.md`](evidence/desktop/d2.1-data-grid.md).

## ADR-029 — Window management with native frame and clamped remembered bounds

Accepted 2026-12-13 (implementation in D1). Use `window_manager` with the
native title bar. Minimum 900×600, default 1280×800, remembered size,
position and maximised state, clamped to a visible monitor on restore so a
disconnected display cannot hide the window. A "reset window/layout"
action exists in Settings. Custom frameless chrome is rejected for
v2.0.0: it multiplies Linux WM edge cases for cosmetic gain.
(2026-12-13 update) `window_manager` is pinned to 0.5.2: 0.6.0 moved to the
`nativeapi` FFI layer and 0.7.x requires Flutter ≥ 3.50. Also, the 900×600
floor must be applied after `show()` — GDK drops pre-realise geometry hints.
Bounds are persisted as JSON under the `desktop.window_bounds` preference and
clamped into the visible monitor on restore; measured on Xvfb in
[`evidence/desktop/d1.2-window-management.md`](evidence/desktop/d1.2-window-management.md).

## ADR-030 — Platform capability ports instead of platform checks in shared code

Accepted 2026-12-13 (implementation D1). Desktop-only capabilities
(window, file save/share, notifications, secure storage availability,
lock/biometrics, data folder) sit behind interfaces in
`lib/core/platform/`. Shared domain code never imports `dart:io`,
`window_manager` or `local_auth`. Web and tests get stubs. This keeps the
existing "core never depends on a feature" rule and keeps `flutter test`
and the Chrome preview working.

## ADR-031 — Desktop keyboard and command palette are first-class

Accepted 2026-12-13. Every frequent action has a shortcut and a visible
affordance, plus a `Ctrl+K` command palette and `Ctrl+/` help sheet.
Shortcuts are registered centrally and are text-field safe. Keyboard-only
operation is an acceptance criterion, not a nice-to-have: the branch PC
may be used without a mouse for long stretches.

## ADR-032 — Desktop notification strategy: honest about Linux

Accepted 2026-12-13 (implementation D4). Windows uses native scheduled
notifications. On Linux the plugin supports only immediate `show()`, so
CourierDesk runs an **in-app scheduler** while open plus an in-app
notification centre, and says so in Settings and the release notes. No
background service, no fake "delivered later" claims.

## ADR-033 — Desktop app lock: PIN everywhere, Windows Hello on Windows

Accepted 2026-12-13 (implementation D4). PIN is PBKDF2-hashed with a
per-install salt, stored in secure storage (libsecret/DPAPI), with
failed-attempt backoff and idle auto-lock. Windows Hello is offered where
`local_auth` supports it; Linux has no trusted biometric plugin, so PIN
only. This also corrects the pre-existing documentation claim that app
lock and biometrics were already complete; the code is written in D4.

## ADR-034 — Desktop packaging: .deb + AppImage, portable zip + Inno Setup

Accepted 2026-12-13 (implementation D5). Linux ships a `.deb` and an
AppImage built from the Flutter bundle; Windows ships a portable zip and
an Inno Setup installer. Binaries are unsigned initially (documented
SmartScreen warning); MSIX/code signing is a later purchase. Every
artifact carries a SHA-256 and install/uninstall notes.

## ADR-035 — Version 2.0.0 for the desktop edition; no schema or protocol change

Accepted 2026-12-13. The desktop edition ships as **2.0.0+6** because it
adds a platform and a major UX edition. Android is re-built and
regression-tested at the same version. There is no database schema change
and no sync protocol change: desktop uses the existing v6 schema and the
existing server. Any future desktop feature that needs a schema or
protocol change requires its own ADR and explicit owner approval.

## ADR-036 — Remittance statements and invoices join v2.0.0 (schema v7)

Accepted 2026-12-14 (owner-approved; supersedes ADR-035's "no schema change"
for these features only). The owner folded three features into v2.0.0:
remittance statements, customer invoices, and complaint upgrades. Client
schema v7 adds `remittances` and `invoices` (immutable snapshots with frozen
figures/lines, synced like bills/customers with version+ tombstone columns);
backup format v5 carries both (v1–v4 files still restore). Server migration
0003 adds the mirror tables and two sync entities; no protocol change (same
push/pull/conflict machinery). Remittances snapshot gross/commission/payable
for a period at creation — amount-pending bills are excluded and counted,
never estimated. Invoices are auto-numbered per calendar year
(`INV-<year>-<seq>`), priced bills only, lines frozen at issue. Roles &
login (Phase 4) need no schema change (server `role` column already exists).

## ADR-037 — Roles and admin-approved password reset (Phase 4)

Accepted 2026-12-14. Accounts carry a server-enforced role (`owner` = admin,
`staff`); admin routes require `owner` (403 otherwise). The owner manages
users from Users & access (create/disable/enable/direct reset; self- and
last-admin-disable refused; devices revoked on disable/reset). Password
recovery has no email: a staff user files a request, an admin approves it
and hands over a 6-digit code (15 minutes, single-use, hash-only storage).
Client-side the session role persists (`cd.role`, `/me` backfill for legacy
sessions); staff see Business profile + commission read-only. Server
migrations 0004 (complaint tracking, ADR-038) + 0005 (reset requests),
deployed to the pilot box; no client schema change. Sign-in stays unified:
email + password, device name auto-derived.

## ADR-038 — Complaint Tracking ID (schema v8)

Accepted 2026-12-14. Complaints gain an optional `tracking_id`: the
small-bill Tracking ID the complaint refers to. Entered manually in the
complaint sheet or auto-filled by raise-from-bill (with customer, bill no
and route/account/AWB seed); shown on the mobile complaint tile and the
desktop grid/detail. Client Drift v8 (pragma-guarded column), BackupCodec
carries `trackingId` (older files restore as null), server migration 0004.
Reference only — it never alters bill tracking or money.

## ADR-039 — Sync converges automatically (conflicts and rejections)

Accepted 2026-12-15 (owner request: "make the sync fully automated even in
the conflicts and errors"). The client now rebases queued upserts on the
version it last pulled before pushing; a remaining conflict is resolved
without prompting (newer `updatedAt` wins, immutable ledgers keep the cloud
copy, otherwise the local edit is re-pushed on top of the server version);
a permanently rejected op is dropped and re-queued from the current local
row when that payload differs, instead of throwing and blocking the queue.
Every decision is recorded as a sync event. The manual conflict inbox and
Keep mine / Use server stay for rows created by older versions, but new
syncs should not produce any. No protocol (wire) change: the server's
baseSeq/conflict semantics are unchanged.

## ADR-040 — Client batch: messaging, capitals, invoices, customer delete, report range

Accepted 2026-12-26 (owner request on the live client app; existing client
data must not be altered). WhatsApp/SMS acknowledgements share one template
(Sir/Madam greeting, bold editable business-profile branding in WhatsApp
markdown, From→To route, status, Tracking ID; no bill number or amount).
Business text entry is uppercased while typed and existing rows are shown
in capitals (display/PDF only) so stored records and sync payloads are never
rewritten for case. Invoices gain a Today preset and a Custom range and list
every customer; bills match by customer id or case-insensitive sender name.
Customer deletion asks explicitly between customer-only (bills kept) and
customer plus linked bills. Reports gain a Custom range. No schema, sync
protocol or money-rule change.
