# Phase 2 — Reports visuals (mobile parity)

Date: 2026-12-14 · Branch `feat/desktop` · Owner-requested Phase 2, slice 4.

## What shipped

Desktop Reports gains the mobile visual set, all from the same `Insights`
helpers (so figures cannot diverge):

- **Daily bookings** bar chart (`Insights.dailyTrend`, same day-count
  mapping as mobile: today/week 7, month 14, year 12) with tooltip amounts
  and one semantics summary.
- **Dues aging** panel (`Insights.aging` as of the period end) using the
  shared `DesktopBreakdownPanel` share bars — promoted from Money to
  `lib/core/widgets/desktop/` (Money rewired, tests green).
- **Breakdown cards upgraded**: each Booked-by / Account / Payment-method
  slice now shows a share bar plus `n bookings · %` caption under the
  amount. Drill-down tap behaviour and keys unchanged.
- **Top owing customers** card (`Insights.topCustomers`, dues only):
  ranked rows, tap opens the customer (desktop route).

Layout: trend + aging side by side, then a responsive 4/2/1-column card
grid (replaces the fixed-height horizontal scroll strip). Verified no
overflow at 900 px × text scale 2.0 (breakdown rows made flexible).

## Evidence

Tall-window capture (1500×1500 widget render, temporary golden test,
removed after capture):

![reports tall](p2-reports-1500x1500.png)

Live app (1600×1000, seeded data):

![reports live](p2-reports-live-1600x1000.png)

## Tests

- New visuals test: trend title, aging buckets/amounts, share captions
  (67%/33% fixtures), top-owing inclusion/exclusion.
- Drill-down and CSV-export tests updated only for `ensureVisible`
  (cards now sit lower in the scroll view); behaviour identical.
- Money suite green after the panel promotion.
