# Business Rules

Last updated: 2026-12-15 IST (D5.7 audit)

This file is the financial source of truth. Read it before touching money, bills, payments, commission or reports.

## Units and formatting

- Money: integer **paise**. ₹1 = 100 paise. Never use `double` for money.
- Weight: integer **grams**. Display kg with up to 3 decimals.
- Currency: INR, Indian digit grouping (`en_IN`), symbol ₹.
- Timezone: Asia/Kolkata. Dates displayed `dd MMM yyyy`, times 12-hour with am/pm.
- Rates: basis points. 20% = 2000 bp. 1 bp = 0.01%.

## Bill fields and requiredness

| Field | Required | Default / rule |
|---|---|---|
| Booking date | yes | today |
| From customer name | yes | selected customer or typed |
| From address | no | blank |
| From city | no | `NAMAKKAL` when empty |
| From pincode | no | `637001` when empty and the city was empty/auto-filled |
| From phone | no | trim; normalise +91 when provided |
| To customer name | yes | |
| To address | no | |
| To city | **yes** | save blocked when blank |
| To pincode | no | 6 digits when present |
| To phone | no | trim/normalise |
| Booked by | yes | default Branch |
| Actual amount | yes | ≥ 0, paise |
| Paid amount | no | ≥ 0, paise; creates a payment row |
| Booking account | yes | CASH default; CREDIT allowed |
| Weight | no | > 0 grams |
| Payment method | yes | Wallet default |
| Remarks | no | |
| Submitted date | auto | immutable creation timestamp |

## The auto-fill rule (exact)

1. If From city is empty, set it to `NAMAKKAL`.
2. If From pincode is empty **and** the From city was empty before step 1 (i.e. it was auto-filled or is now empty), set pincode to `637001`.
3. If the user typed a city, a blank pin stays blank.
4. Apply this on blur/save, show the filled values, and let the user override.
5. Selecting a saved customer fills their address, city, pincode and phone; only non-empty fields overwrite defaults.

## Balance and payment status (v3)

Let `A` = actual paise, `P` = sum of non-deleted payment paise, `K` = actualKnown (0 or 1).

- If `K == 0` → **Amount pending** (price not yet set); the bill counts as a booking and payments accumulate, but `A` stays 0 and `commissionPaise` is excluded from gross/commission until priced.
- If `K == 1` and `P == 0` → **Unpaid**.
- If `K == 1` and `0 < P < A` → **Pending** (partially paid).
- If `K == 1` and `P >= A` → **Paid**.
- Status is **derived and read-only**. Corrections happen by recording a new payment/adjustment, never by silently editing history.
- `A == 0` with `K == 0` is allowed only for an explicit no-charge bulk bill; status is AmountPending, and reports treat it as pending (excluded from gross until priced).
- Balance/excess = `P − A` when `K == 1`; when `K == 0`, excess is shown as pending balance.

## Payments

Let `A` = actual paise, `P` = sum of non-deleted payment paise, `K` = actualKnown (0 or 1).

- If `K == 0` → **Amount pending** (price not yet set); the bill counts as a booking and payments accumulate, but `A` stays 0 and `commissionPaise` is excluded from gross/commission until priced.
- If `K == 1` and `P == 0` → **Unpaid**.
- If `K == 1` and `0 < P < A` → **Pending** (partially paid).
- If `K == 1` and `P >= A` → **Paid**.
- Status is **derived and read-only**. Corrections happen by recording a new payment/adjustment, never by silently editing history.
- Every payment has amount > 0 (adjustments may be negative but must not make the sum negative for a bill without an audit note).
- A payment can be partial. Overpayment is allowed.
- Payment method and paid-at date are required; reference/note optional.
- Deleting a payment is a soft delete plus an audit event; it recalculates status.
- The initial "paid amount" on the bill form is a payment record created in the same transaction as the bill.
- Editing a bill never changes past payments; the user records a new payment/adjustment instead.

## Commission (v3)

The branch collects the full amount and remits the courier share weekly.

Let `r` = branch commission rate in basis points, `A` = actual paise, `K` = actualKnown.

- When `K == 1`: `commission = round(A × r / 10000)` paise, `courier_payable = A − commission`.
- When `K == 0`: `commission = 0` and `courier_payable = A`; the amount is pending, so commission is excluded from gross and reports flag it.
- Snapshot both on the bill at creation via `commissionRateBp`. A later rate change never rewrites history.
- If no rate is configured, `r = 0` and the app shows "Set your commission rate" instead of presenting zero as truth; reports flag missing configuration.
- Resolution order for a rule: partner+source → partner → source → global; higher priority wins; effective dates must include the booking date.
- Rate can be percentage or fixed paise for future flexibility.
- **No source payouts in v1.** The schema may support them later.
- **Commission at risk** = commission on bills whose paid total is less than actual. It is informational, not a deduction from earned commission.

## Weekly settlement / remittance

- Default settlement week: Monday 00:00 to Sunday 23:59 IST. Configurable start day later.
- Courier payable for a period = sum of `courier_payable` on active bills booked in the period (excluding amount-pending bills).
- Remittances are recorded with date, partner (optional), period, amount, method and reference.
- Outstanding payable = payable for period − remittances allocated to that period.
- v1 reconciles at period/partner level; no per-bill allocation. This is deliberate and documented.
- Remittances are pass-through, not expenses.

## Remittance statements and invoices (schema v7, ADR-036)

- A **remittance statement** snapshots one period (day / week / custom):
  gross booked value, commission kept (per-bill snapshot rate, daily/weekly
  totals via the same rule as settlement), payable remainder, bill and
  booking counts. Amount-pending bills in the period are **excluded and
  counted**, never estimated; pricing one later does not rewrite the
  statement — create a new one for the corrected period.
- A remittance is a statement of what is payable, not proof of payment:
  dispatching money to the courier stays outside the app (no paid_at/method
  allocation in v1), exactly as before.
- An **invoice** covers one customer and one date range, priced bills only
  (amount-pending excluded and counted). Lines freeze bill number, date,
  consignee, city, actual and paid at issue; the total is the sum of line
  actuals. Numbers auto-increment per calendar year (`INV-2026-0001…`) from
  the stored invoices — deleting an invoice does not reuse its number
  downward (next = max existing + 1 for that year; see code).
- Both are ordinary synced records: created on either platform they appear
  on the other; deleting one tombstones it through sync.
- **Complaint Tracking ID (schema v8):** a complaint may carry the small-bill
  Tracking ID it refers to — entered manually in the complaint sheet or
  auto-filled by raise-from-bill. It is a reference only: it never changes
  bill tracking, statuses or money. Older backups restore it as null.

## Revenue, profit and reports

Definitions used everywhere:

| Metric | Definition |
|---|---|
| Gross bookings | sum of actual on active bills in the period (by booking date) |
| Collections | sum of payments received in the period (by paid-at date) |
| Outstanding | sum of max(actual − paid, 0) as of the report end date |
| Excess | sum of max(paid − actual, 0) |
| Commission earned | sum of commission on active bills in the period (accrual) |
| Courier payable | sum of courier_payable on active bills in the period |
| Remitted | sum of remittances in the period |
| Expenses | sum of non-deleted expenses in the period |
| Net profit | commission earned − expenses |
| Cash in hand | collections − remittances − cash expenses (cash-basis view) |

- Default report basis is **accrual** for commission and **cash** for collections; the UI labels both.
- Period comparisons use the immediately previous equal-length period, clamped to month boundaries where relevant.
- Aging buckets: 0–15, 16–30, 31–60, 61+ days since booking date, for bills with outstanding > 0.
- Top customers rank by gross bookings; also show outstanding.
- Source performance ranks by bookings, gross and commission.
- City report uses To city, normalised (trim, title case, collapse spaces).
- Shipment performance: delivered on time, in transit age, RTO rate; thresholds configurable.

## Bill numbering

- Default format: `CD-YYMM-####` (example `CD-2612-0001`).
- Prefix, separators, year/month tokens and padding are configurable.
- Sequence resets monthly by default; configurable.
- Allocate inside a transaction using the `counters` table. Never `SELECT MAX + 1` outside a transaction.
- Numbers are immutable once assigned. Soft-deleted numbers are not reused.
- Show a preview in the composer; edit only in Settings, not per bill.

## Validation and normalisation

- Trim all text; collapse internal whitespace; title-case names and cities for display, store normalised lowercase for search.
- Phone: digits only; accept 10-digit Indian numbers; store with optional +91; display as entered-normalised.
- Pincode: 6 digits when present.
- Amounts: parse Indian-style input; reject negatives; cap at a sane maximum (₹10,00,000 per bill) with a warning.
- Weight: positive, up to 1000 kg with a warning.
- Dates: booking date cannot be in the future beyond today + 1 day; no hard limit on past dates but warn beyond 5 years.
- Duplicate warning: same To name/city + same actual amount within 24 hours. Warning only.
- Remarks length 500; notes 2000.

## Edge cases

- Customer deleted/archived: bills keep snapshots and remain valid.
- Bill edited after a payment: payments stay; snapshot fields update; audit records before/after.
- Negative or zero actual: allowed only with a note; commission 0; report separates it.
- Excess payment: shown as excess, not negative due.
- Rate missing: no fake commission; setup prompt and report flag.
- Currency/rounding: always round half away from zero at the paise level; never round at display only.
- Timezone: store UTC, display IST; "today" uses IST.
- Duplicate bill number after restore: prevented by immutable numbers.
- Deleting a settlement: soft delete + audit; payable recalculates.

## Security and audit

- Financial creates/updates/deletes/restores write an `audit_events` row.
- Audit rows are append-only and include actor (local user/device), timestamp, entity and before/after JSON.
- No financial record is hard-deleted by the UI.
- Backups include audit events and attachments.

## Cloud sync rules (ADR-020..024)

- Local writes always succeed offline and enqueue a sync op atomically.
- Payments are the money authority on both sides: immutable, append-only,
  inserted by id. Bill paid totals and payment status are derived from
  the ledger everywhere; the server recomputes and ignores client-sent
  derived values.
- `actualKnown=false` is accepted by the server only for CREDIT bills.
- Push conflicts (stale base version) never overwrite: the user resolves
  per record (Keep mine re-pushes audited; Use server accepts the cloud
  copy). There is no silent last-write-wins for money records.
- Deletes sync as tombstones and purge after 90 days. Typed RESET bumps
  the account sync epoch; stale devices wipe and re-pull instead of
  resurrecting cleared rows.
- Accounts have roles since Phase 4 (v2.0.0): `owner` = admin (manages
  users, approves password-reset codes), `staff` (normal sync; cannot open
  user management and sees Business profile + commission read-only — the
  server guard is authoritative). Each device holds its own rotating
  refresh token and can be revoked independently. Sync is off until a
  user signs in on a device. See `SYNC.md` §Roles.

## Editing and deleting bills

- Edit (small and bulk) goes through the composer in edit mode: all
  fields prefilled; Paid-now is not editable there (payments stay
  ledger-only — use Record payment). Bulk quantity may not drop below
  the completed-document count.
- Delete requires confirmation, removes the bill with its payments and
  documents locally, and syncs a tombstone to every device. The
  commission snapshot and bill number of surviving records never change.
- Every create/edit/amount/payment/tracking/document/delete appends a
  `bill_activity` row (synced, append-only) shown as the bill's
  Activity timeline. Deleting a bill keeps its activity as audit trail.

## Desktop batch operations (v2.0.0)

- Batch actions (print, export, WhatsApp, copy IDs) never change money. There is
  no "set amount" or "mark paid" batch action.
- Payments are recorded per bill through the ledger; a batch action may not
  create, edit or delete payment rows.
- Batch delete exists on the desktop Bills workspace only: count-confirmation
  first, then the same per-bill cascade/tombstone as single delete. There is
  still no batch money edit of any kind.
- Amount-pending CREDIT bills remain excluded from gross, commission and
  outstanding totals on every desktop surface, exactly as on mobile.
