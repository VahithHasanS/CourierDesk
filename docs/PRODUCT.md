# Product

Last updated: 2026-12-13 IST (desktop D1)

## Vision

CourierDesk is the daily operations cockpit for a one-man courier branch. It turns saved courier bills into live business intelligence: who owes money, what was collected, what must be remitted, which shipments are moving, which complaints are open, and whether the month actually made a profit.

The app must feel like a calm, premium tool — not an accounting spreadsheet and not a toy. It should be faster than a notebook and trustworthy enough to run the branch on.

## Primary user

**The branch owner/operator (the user's father).**

- Runs PC-4 in Namakkal, mostly alone.
- Knows the business deeply, but has no time for analysis during peak hours.
- Needs fast entry, clear numbers and answers without training.
- Uses a single Android phone; a tablet may be used at the counter later.

## Secondary users

- The user (son) who sets up the app, imports data, and reviews reports.
- Future: branch staff with restricted roles.

## Jobs to be done

1. **Book a parcel fast** without retyping a known customer's details.
2. **Know what is due** from each customer and collect a partial or full payment.
3. **Know what must be remitted** to the courier company this week.
4. **Track a shipment** and answer "where is my parcel?" without searching paper.
5. **Log and resolve complaints** with follow-up reminders.
6. **See the truth** about revenue, commission, expenses and profit for any period.
7. **Find anything** — customer, phone, bill number, AWB — in seconds.
8. **Protect the data** with backups and an optional app lock.

## Pain today

- Courier bills are the only data source, and they are paper.
- Peak-hour pressure makes analysis impossible.
- No reliable view of dues, excess, commission or profit.
- Tracking and complaints live in memory or on scraps of paper.
- One person cannot be both operator and analyst.

## v1 scope

- Customer profiles with autocomplete and auto-fill.
- Courier bill composer with the approved field set and smart defaults.
- Payment ledger, derived status, dues and excess.
- Bill detail, invoice PDF and share.
- Manual shipment tracking timeline.
- Weekly settlement/remittance tracking.
- Commission engine with configurable rates.
- Expenses, reports, P&L, customer and source analysis.
- Complaints with follow-ups.
- Dashboard, global search, notifications.
- Theme studio, haptics, animations, responsive phone/tablet layouts.
- Plain local backup/restore and export (ADR-016).
- Optional PIN + biometric app lock.

## Desktop edition (v2.0.0, in progress)

The same product on a laptop or shop PC. Not a stretched phone: a keyboard-first
workspace with dense tables, batch actions, a command palette and wide reports
for month-end work. Same data, same ledger, same sync; the phone stays the field
device. Scope and limitations: [`DESKTOP.md`](DESKTOP.md).

Desktop does not add a cloud provider, telemetry, multi-user roles or schema
changes. Anything that would change money rules or the sync protocol requires a
separate decision.

## Not in v1

- Multi-branch tenancy UI and real-time collaboration (offline-first delta sync to the owner's own instabox server shipped in v1.2.0; see docs/SYNC.md).
- Multiple branches and staff roles.
- Courier company API integration.
- OCR of paper bills.
- COD, service charges, GST and other charge types.
- Windows/Linux builds in v1 (delivered later as the v2.0.0 desktop edition; see the desktop section).
- Play Store release (sideload first).

## Success measures

- A repeat booking can be completed in under 60 seconds.
- Every rupee collected and remitted reconciles to a bill or settlement record.
- Month-end profit can be produced without touching paper.
- Zero overflow at 320 px width and text scale 2.0.
- A fresh agent can resume the project from `AGENTS.md` and `docs/STATE.md` alone.

## Product principles

1. **Speed beats features on the hot path.** The bill composer is the most important screen.
2. **Truth beats convenience.** Financial data is append-only and auditable.
3. **One hand, one thumb.** Primary actions live in the bottom third of the screen.
4. **Calm density.** Show a lot, but with hierarchy, whitespace and restraint.
5. **Offline is a feature, not a fallback.**
6. **No dead ends.** Every state has a next action.
7. **Configurable, not hard-coded.** Sources, rates, categories and palettes are data.
8. **Future-proof by subtraction.** Avoid clever abstractions until the second use case exists.
