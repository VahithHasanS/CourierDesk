# Phase 2 — Money analytics (mobile parity)

Date: 2026-12-14 · Branch `feat/desktop` · Owner-requested Phase 2, slice 3.

## What shipped

Every Money tab now carries the same analytical furniture as mobile,
computed from the same providers (`monthMetricsProvider`,
`weekMetricsProvider`, `Insights.aging`) so phone and desktop cannot drift:

- **Dues** — stats strip: With dues · Total due · one cell per non-zero
  aging bucket (0–15 / 16–30 / 31–60 / 60+ days, mobile labels). Toolbar
  summary simplified to a count; Print statement unchanged.
- **Payments** — strip: Payments · Collected · This month · Collection
  rate % (month gross basis, mobile definition). New `MoneyBreakdownPanel`:
  "Collected by method" with share bars (replaces the old toolbar string
  that ellipsised `UPI ₹400 · Wallet ₹500 …` into one line).
- **Expenses** — strip: Expenses · Total spent · This month · Top category.
  Breakdown panel: "Spent by category" with share bars.
- **Settlement** — week strip mirroring the mobile hero facts: Payable this
  week · Commission this week · Booked this week · Amt pending. When no
  commission rate is set the payable/commission cells read `—` (never a
  misleading remit-everything figure); the existing last-7-days/all-time
  cards and notes stay below.

Spot check (seeded data): week booked ₹9,934 → commission ₹2,484 (25%,
per-bill rounding) → payable ₹7,451; payments collection rate 33%
(₹5,850 of ₹17,574 booked this month).

## Evidence (live app, Xvfb, 1600×1000)

![dues](p2-money-dues-1600x1000.png)
![payments](p2-money-payments-1600x1000.png)
![settlement](p2-money-settlement-1600x1000.png)

(Expenses tab verified live with the seeded empty book: strip shows zeros,
`—` top category, breakdown panel hidden.)

## Tests

- Existing money tests updated from toolbar-string assertions to
  strip/panel assertions (same figures, new presentation): aging bucket
  presence/absence, method breakdown amounts + shares (56%/44%),
  category panel, settlement week-strip labels.
- Full suite green at the gate recorded in `docs/STATE.md`.
