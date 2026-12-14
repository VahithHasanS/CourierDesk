# Phase 2 — Dashboard upgrade (banner, deltas, activity feed)

Date: 2026-12-14 · Branch `feat/desktop` · Owner-requested Phase 2, slice 7 (final).

## What shipped

- **Commission banner** (mobile parity): when no branch rate is set, an
  amber banner under the hero — "Set your commission rate … We will never
  guess it" — with a **Set up now** action pushing `/more/business`
  (desktop route exists). The Commission KPI caption now keys off
  `hasCommission` (> 0), so a 0 rate reads "Rate not set", not "At 0%".
- **KPI deltas on every flow tile**: Collected and Commission now carry the
  month-over-month delta (same `_delta` as Booked) alongside bookings/rate.
- **Recent activity feed** (new hideable section): the mobile list is a
  `const []` stub — desktop ships the real thing. `recentDashboardActivity`
  merges booked bills, payments, logged complaints and expenses
  newest-first (limit 8), rendered with kind-tinted icon chips, detail
  lines and relative times. Pure helper, unit-tested incl. the
  amount-pending wording.

## Evidence

Tall capture with no rate set (banner + KPIs + feed):

![dashboard tall](p2-dashboard-1500x1750.png)

Live app with rate set (deltas on Collected/Commission):

![dashboard live](p2-dashboard-live-1600x1000.png)

## Tests

- Unit: feed merge order/limit/details.
- Widget: feed rows + delta captions with rate; banner + "Rate not set"
  without; existing hide/persist + overflow tests green (new section joins
  the Customise set).
