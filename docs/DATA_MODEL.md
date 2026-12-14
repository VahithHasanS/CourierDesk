# Data Model

Last updated: 2026-12-15 IST (schema v8; D5.7 audit)

## Conventions

- UUID v4 text primary keys, generated client-side.
- Timestamps stored as UTC milliseconds since epoch; displayed in Asia/Kolkata.
- Money stored as **integer paise**. Weight stored as **integer grams**. Never use `double` for money.
- Every table has `created_at` and `updated_at`; financial tables use soft delete via `deleted_at`.
- `branch_id` exists from day one, defaulting to the single PC-4 branch, so multi-branch is additive.
- Booleans are integers in SQLite; Drift maps them.
- Rates stored in basis points (1% = 100 bp) and snapshotted on bills.
- Migrations are versioned and tested. Never edit a released migration.
- Schema version is now **8** (see `lib/core/database/app_database.dart`: `schemaVersion => 8`); backup format is **v5**. Migration coverage lives in `test/core/migration_test.dart`; backup round-trips in `test/core/backup_codec_test.dart`.

## Entity relationship

```mermaid
erDiagram
  BRANCHES ||--o{ CUSTOMERS : has
  BRANCHES ||--o{ BILLS : has
  CUSTOMERS ||--o{ BILLS : from_customer
  BILLS ||--o{ BILL_PAYMENTS : has
  BILLS ||--o{ SHIPMENT_EVENTS : has
  BILLS ||--o{ COMPLAINTS : may_have
  CUSTOMERS ||--o{ COMPLAINTS : may_have
  BOOKING_SOURCES ||--o{ BILLS : source
  COURIER_PARTNERS ||--o{ BILLS : partner
  COURIER_PARTNERS ||--o{ COMMISSION_RULES : rules
  BOOKING_SOURCES ||--o{ COMMISSION_RULES : rules
  COURIER_PARTNERS ||--o{ REMITTANCES : settles
  EXPENSE_CATEGORIES ||--o{ EXPENSES : groups
  COMPLAINTS ||--o{ COMPLAINT_FOLLOWUPS : has
```

## Implemented in Drift (core tables)

`lib/core/database/app_database.dart` (generated `app_database.g.dart`) is live and wired into the Riverpod controllers: startup loads all rows into the `initial*Provider`s, and every mutation (register/payment/tracking/customer/expense/complaint writes, clear-all, replace-all) persists back. Money stays integer paise; enums store their Dart names; primary keys are the existing text IDs.

| Drift table | Backs | Notes |
|---|---|---|
| `bills_table` | bills list/detail, tracking | `commission_rate_bp` snapshot column (v2); `actualKnown` and `kind` and `quantity` columns (v3); `paid_paise` is a derived cache of the ledger sum, recomputed on every payment write |
| `bill_payments_table` | payment history per bill (v2) | Auditable rows (amount/method/paid_at/note). Register writes an opening row when paid>0; recordPayment appends rows; migration backfilled one opening row per previously-paid bill; bill status derives from sums |
| `bulk_documents_table` | per-document status and consignee for bulk bills | New in v3: id, bill_id, to_name, to_city, to_phone, to_pincode, to_address, tracking_id?, status (ShipmentStatus, default booked), created_at, updated_at. Each row = one document within a bulk bill. |
| `expenses_table` | expenses | category stored by enum name |
| `complaints_table` | complaints | priority/status by enum name, nullable follow-up, `tracking_id` column (v8, nullable) |

| Column | Type | Notes |
|---|---|---|
| id | text PK | UUID |
| bill_id | text FK | cascade restrict — all documents for a bulk bill |
| to_name | text | consignee name per document |
| to_city | text | consignee city per document |
| to_phone | text? | consignee phone per document |
| to_pincode | text? | 6 digits when present |
| to_address | text? | consignee address per document |
| tracking_id | text? | per-document tracking ID (nullable) |
| status | text | Booked/Picked up/In transit/Out for delivery/Delivered/RTO/Cancelled, default Booked |
| occurred_at | int | when status changed |
| created_at / updated_at | int | timestamps |

Index: bill_id, status, occurred_at.

### bills (updated in v3)

| Column | Type | Notes |
|---|---|---|
| id | text PK | UUID |
| branch_id | text FK | |
| bill_no | text | unique, configurable format |
| booking_date | int | date-only, stored at local noon to avoid TZ drift |
| submitted_at | int | automatic |
| from_customer_id | text? | null for walk-in |
| from_name | text | snapshot, required |
| from_phone | text? | snapshot |
| from_address | text? | snapshot |
| from_city | text | default NAMAKKAL |
| from_pincode | text? | default 637001 under rule |
| to_customer_id | text? | optional link |
| to_name | text | required |
| to_phone | text? | |
| to_address | text? | |
| to_city | text | required |
| to_pincode | text? | |
| booked_by_source_id | text FK | Branch/Route/CCC/PC-4/Other |
| booked_by_custom | text? | when Other |
| actual_paise | int | required, ≥ 0 |
| booking_account | text | CASH / CREDIT |
| weight_grams | int? | optional |
| payment_method | text | Wallet/UPI/Bank Transfer/Cheque/Other |
| remarks | text? | |
| courier_partner_id | text? | optional |
| awb | text? | indexed, optional |
| commission_rate_bp | int | snapshot, 0 if unset |
| commission_paise | int | snapshot |
| courier_payable_paise | int | actual − commission |
| status | text | active / deleted (payment status is derived) |
| kind | text | small (default) or bulk |
| quantity | int | 1 for small; ≥1 for bulk |
| actualKnown | int | 1 = known, 0 = pending; defaults to 1 |
| trackingId | text? | nullable; AWB stays the courier number |
| commissionRateBp | int | snapshot at creation; 0 if unset |
| commissionPaise | int | snapshot |
| courierPayablePaise | int | actual − commission at creation |

Derived, not stored: paid total, balance/excess, payment status. Compute in queries or a view.

Index: bill_no unique, booking_date, from_customer_id, to_city, awb, status, courier_partner_id.

### bill_payments

| Column | Type | Notes |
|---|---|---|
| id | text PK | UUID |
| bill_id | text FK | cascade restrict |
| amount_paise | int | > 0 |
| method | text | Wallet/UPI/Bank Transfer/Cheque/Other |
| paid_at | int | date/time |
| reference | text? | UPI ref, cheque no |
| note | text? | |
| created_at / updated_at / deleted_at | int | adjustments use new rows |

Index: bill_id, paid_at. The first payment may be created with the bill in the same transaction.

### bulk_documents (new in v3)

| Column | Type | Notes |
|---|---|---|
| id | text PK | UUID |
| bill_id | text FK | cascade restrict — all documents for a bulk bill |
| to_name | text | consignee name per document |
| to_city | text | consignee city per document |
| to_phone | text? | consignee phone per document |
| to_pincode | text? | 6 digits when present |
| to_address | text? | consignee address per document |
| tracking_id | text? | per-document tracking ID (nullable) |
| status | text | Booked/Picked up/In transit/Out for delivery/Delivered/RTO/Cancelled, default Booked |
| occurred_at | int | when status changed |
| created_at / updated_at | int | timestamps |
| deleted_at | int | soft delete |

Index: bill_id, status, occurred_at.

### booking_sources

| Column | Type | Notes |
|---|---|---|
| id | text PK | |
| name | text | Branch, Route, CCC, PC-4, Other |
| is_system | int | seeded, renameable |
| is_active | int | |
| sort_order | int | |

### courier_partners

| Column | Type | Notes |
|---|---|---|
| id | text PK | |
| name | text | |
| tracking_url_template | text? | `{awb}` placeholder |
| is_active | int | |

### commission_rules

| Column | Type | Notes |
|---|---|---|
| id | text PK | |
| courier_partner_id | text? | null = any |
| booking_source_id | text? | null = any |
| rate_type | text | percentage / fixed |
| rate_bp | int? | for percentage |
| fixed_paise | int? | for fixed |
| effective_from | int | |
| effective_to | int? | null = open |
| priority | int | higher wins |
| created_at / updated_at | int | |

Resolution: most specific partner+source, then partner, then source, then global; highest priority breaks ties.

### remittances (settlements, schema v7 — implemented)

Living table: `remittances_table` (see "Schema v7" below for the shipped
shape). The blueprint columns above (partner/paid_at allocation) were
superseded by ADR-036: a remittance is a **statement snapshot** for a
period (gross, commission, payable, counts, excluded-pending count),
created from priced bills and never rewritten by later bill edits.

### shipment_events

| Column | Type | Notes |
|---|---|---|
| id | text PK | |
| bill_id | text FK | |
| status | text | Booked/Picked up/In transit/Out for delivery/Delivered/RTO/Cancelled |
| location | text? | |
| note | text? | |
| occurred_at | int | |
| created_at | int | append-only |

Index: bill_id, occurred_at.

### expenses

| Column | Type | Notes |
|---|---|---|
| id | text PK | |
| category_id | text FK | |
| amount_paise | int | > 0 |
| spent_at | int | |
| method | text | |
| note | text? | |
| receipt_path | text? | copied into app storage |
| recurring_template_id | text? | future |
| created_at / updated_at / deleted_at | int | |

### expense_categories

| id | name | is_system | sort_order |

Seeded: Rent, Salary, Fuel, Packaging, Internet/Phone, Electricity, Courier charges, Misc.

### complaints

| Column | Type | Notes |
|---|---|---|
| id | text PK | |
| ticket_no | text | unique sequential |
| customer_id | text? | |
| bill_id | text? | |
| category | text | Delay/Loss/Damage/Behaviour/Billing/Other |
| subject | text | required |
| description | text? | |
| priority | text | low/normal/high/urgent |
| status | text | open/in_progress/resolved/closed |
| assigned_to | text? | |
| resolution | text? | |
| opened_at | int | |
| resolved_at | int? | |
| created_at / updated_at / deleted_at | int | |

### complaint_followups

| id | complaint_id | due_at | note | done_at | created_at |

### attachments

| id | owner_type | owner_id | path | mime | bytes | created_at |

Attachments are copied into the app documents directory, not referenced in place.

### audit_events

| Column | Type | Notes |
|---|---|---|
| id | text PK | |
| entity_type | text | bill, payment, customer, settlement… |
| entity_id | text | |
| action | text | create/update/delete/restore/merge |
| before_json | text? | redacted where needed |
| after_json | text? | |
| occurred_at | int | append-only |

### counters

For concurrency-safe bill and ticket numbers.

| Column | Type | Notes |
|---|---|---|
| key | text PK | e.g. bill:2026-12 |
| value | int | incremented in a transaction |

## Views / derived queries

- `bill_totals`: bill id, paid total, balance, excess, derived status.
- `customer_totals`: bills, gross, paid, outstanding, last booking.
- `period_summary`: gross bookings, collections, commission, expenses, remittances.
- `courier_payable`: per period/partner.

## Migration policy

1. Add a new schema version; never edit a shipped migration.
2. Test upgrade from the previous version with representative data.
3. Provide a backup reminder before a destructive migration.
4. Record the change in `DECISIONS.md` and `STATE.md`.
5. Keep a `schema_version` visible in diagnostics.

## Seed data

- Branch: PC-4.
- Sources: Branch, Route, CCC, PC-4, Other.
- Payment methods: Wallet, UPI, Bank Transfer, Cheque, Other.
- Expense categories as above.
- No fake customers or bills in release; demo data only when the user opts in.
## Cloud sync schema (v4 client + server, 2026-12-13)

Client (Drift v4, migration `from < 4`, column adds are pragma-guarded
because tables created by earlier steps in the same upgrade already use
the current definition):

- `sync_outbox` — id, mutation_id UNIQUE, entity, entity_id, op,
  base_seq, payload_json, created_at, attempts, last_error. Written in
  the same transaction as the entity change.
- `sync_meta` — single row (id=1): device_id, account_id, email,
  last_seq, epoch, last_sync_at, last_error.
- `sync_conflicts` — push conflicts awaiting Keep mine / Use server.
- `syncVersion`, `deletedAt`, `updatedAt` added to bills,
  bulk_documents (version+deleted only), customers, expenses, complaints.

Server (PostgreSQL, `server/src/migrations/0001_init.sql`): tenant
tables mirror the client fields (text PKs, BIGINT paise) plus
`accounts`, `users`, `devices`, `sync_changes` (BIGSERIAL feed),
`processed_mutations` (idempotency), `audit_log` (append-only).
See docs/SYNC.md for the protocol and docs/ARCHITECTURE.md for topology.

Schema **v6** adds `bill_activity` (id, bill_id, kind, summary,
detail_json, created_at, actor) — append-only per-bill audit timeline,
synced like payments and preserved across bill deletion.

Schema **v5** adds `sync_events` (id, at, kind, summary, pushed, pulled,
duration_ms, ok) — the local sync activity history behind
Settings → Cloud sync → Sync analysis. Newest 100 rows kept.

## Schema v7 — remittances + invoices (2026-12-14, ADR-036)

Client (migration `from < 7` creates both tables; existing data untouched):

- `remittances_table` — id, period_start/period_end (datetime), gross_paise,
  commission_paise, payable_paise, bill_count, booking_count,
  excluded_pending_count, note, created_at + sync_version/deleted_at/updated_at.
- `invoices_table` — id, number (`INV-<year>-<seq>`), customer_id,
  customer_name/customer_phone (snapshotted), from_date/to_date,
  subtotal_paise, bill_count, excluded_pending_count, lines_json (frozen
  line snapshots: bill_id, bill_no, date, to_name, to_city, actual_paise,
  paid_paise), created_at + sync columns.

Server (`0003_remittances_invoices.sql`): mirror tables with `account_id`,
BIGINT paise, `version_seq`, `deleted_at`, `updated_at`; sync entities
`remittances` + `invoices` (invoice lines travel as the `lines_json` string).
Backup format **v5** adds `remittances` + `invoices` arrays; v1–v4 restore
with empty lists. Both tables join RESET wipe, epoch-reset wipe and restore
replace-all.

Schema **v8** adds `complaints.tracking_id` (nullable): the small-bill
Tracking ID a complaint refers to. Filled manually in the complaint sheet
or auto-filled by raise-from-bill; mobile tile subtitle and the desktop
grid/detail surface it. Server migration 0004 adds the column; backup
carries `trackingId` (older files restore as null).

## Desktop edition (v2.0.0)

Desktop reads and writes the same Drift database (schema v8: v7 since ADR-036, plus the v8 complaint `tracking_id`)
through the same DAOs and controllers. Desktop-only UI preferences (window
bounds, splitter widths, column layout, density, saved views, composer drafts)
are stored in local preferences, are not part of any synced entity, and must
never be added to the backup or sync payload as business data.
