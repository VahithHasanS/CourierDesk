# Data Model

Last updated: 2026-12-11 14:06 IST

## Conventions

- UUID v4 text primary keys, generated client-side.
- Timestamps stored as UTC milliseconds since epoch; displayed in Asia/Kolkata.
- Money stored as **integer paise**. Weight stored as **integer grams**. Never use `double` for money.
- Every table has `created_at` and `updated_at`; financial tables use soft delete via `deleted_at`.
- `branch_id` exists from day one, defaulting to the single PC-4 branch, so multi-branch is additive.
- Booleans are integers in SQLite; Drift maps them.
- Rates stored in basis points (1% = 100 bp) and snapshotted on bills.
- Migrations are versioned and tested. Never edit a released migration.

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

## Implemented in Drift (schema v2)

`lib/core/database/app_database.dart` (generated `app_database.g.dart`) is live and wired into the Riverpod controllers: startup loads all rows into the `initial*Provider`s, and every mutation (register/payment/tracking/customer/expense/complaint writes, clear-all, replace-all) persists back. Money stays integer paise; enums store their Dart names; primary keys are the existing text IDs.

| Drift table | Backs | Notes |
|---|---|---|
| `bills_table` | bills list/detail, tracking | `commission_rate_bp` snapshot column (v2); `paid_paise` is a derived cache of the ledger sum, recomputed on every payment write |
| `bill_payments_table` | payment history per bill (v2) | Auditable rows (amount/method/paid_at/note). Register writes an opening row when paid>0; recordPayment appends rows; migration backfilled one opening row per previously-paid bill; bill status derives from sums |
| `expenses_table` | expenses | category stored by enum name |
| `complaints_table` | complaints | priority/status by enum name, nullable follow-up |

Not yet implemented (planned entities below): `branches`, `shipment_events`, remittances and commission-rule tables. Schema bumps go through `MigrationStrategy.onUpgrade` with `schemaVersion` incremented; never edit a released migration. v1→v2 migration is covered by `test/core/migration_test.dart`.

## Tables

### branches

| Column | Type | Notes |
|---|---|---|
| id | text PK | UUID |
| name | text | e.g. PC-4 |
| address | text? | |
| phone | text? | |
| gstin | text? | future |
| logo_path | text? | copied into app storage |
| created_at / updated_at | int | |

### app_settings

Key/value store for theme, onboarding, business profile, defaults, notification preferences.

| Column | Type | Notes |
|---|---|---|
| key | text PK | typed access in code |
| value | text | JSON or primitive |
| updated_at | int | |

### customers

| Column | Type | Notes |
|---|---|---|
| id | text PK | UUID |
| branch_id | text FK | default branch |
| name | text | required, normalised for search |
| phone | text? | normalised, indexed |
| address | text? | |
| city | text? | default NAMAKKAL on bill, not forced here |
| pincode | text? | 6 digits when present |
| booking_account | text | CASH / CREDIT, default CASH |
| notes | text? | |
| tags | text? | JSON array |
| is_archived | int | soft archive |
| created_at / updated_at / deleted_at | int | |

Indexes: phone, lower(name), city, is_archived.

### bills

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
| created_at / updated_at / deleted_at | int | |

Derived, not stored: paid total, balance/excess, payment status. Compute in queries or a view.

Indexes: bill_no unique, booking_date, from_customer_id, to_city, awb, status, courier_partner_id.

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

### remittances (settlements)

| Column | Type | Notes |
|---|---|---|
| id | text PK | |
| courier_partner_id | text? | null = consolidated |
| period_start / period_end | int | week/month |
| amount_paise | int | > 0 |
| paid_at | int | |
| method | text | |
| reference | text? | |
| note | text? | |
| created_at / updated_at / deleted_at | int | |

Courier payable for a period = sum of bill `courier_payable_paise` for that period − remittances. v1 does not allocate remittances to individual bills; it reconciles at period/partner level. Allocation can be added later without changing bills.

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
