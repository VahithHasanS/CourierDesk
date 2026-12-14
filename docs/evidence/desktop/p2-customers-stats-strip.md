# Phase 2 — Customers filters + stats strip

Date: 2026-12-14 · Branch `feat/desktop` · Owner-requested Phase 2, slice 2.

## What shipped

- **Booked-in date filter** (new): All dates / This month / Last 30 days /
  Custom… (native range picker). Matches customers with ≥1 booking inside
  the window (bill `customerId` + `bookingDate`; presets are
  inclusive-start/exclusive-end windows, injectable `now` for tests). Lives
  in the same one-row toolbar as search + account chips + Only dues.
- **Stats strip** (`CustomersStatsStrip` over the shared `DesktopStatsStrip`):
  Customers · With dues · Credit a/c · Bookings · Outstanding · Avg due.
  Scope = account + only-dues + booked-in range; search never moves it
  (Bills-strip rule, widget-tested). The header subtitle stays whole-book,
  so page summary and filtered analysis read as two honest levels.
- **Shared extraction:** `DesktopStatsStrip` and `DesktopFilterMenuButton`
  moved to `lib/core/widgets/desktop/`; Bills strip/button rewired onto them
  (bills golden diff confined to the filter-button surface token,
  inspected).

Golden (1440×900):

![customers golden](p2-customers-1440x900.png)

Live app (1600×1000, seeded data):

![customers live](p2-customers-1600x1000.png)

## Tests

- `CustomersStats.fromCustomers` unit test (counts, average due).
- Widget tests: default strip values, This-month filtering via the real
  menu, search-scope independence.
- Bills workspace + golden green after the shared-widget rewiring.

## Gates

- `flutter analyze` clean · customers suite 10/10.
- Full gate recorded in `docs/STATE.md` for this commit.
