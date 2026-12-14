# Phase 2 — Bills stats strip (desktop/mobile parity)

Date: 2026-12-14 · Branch `feat/desktop` · Owner-requested Phase 2, first slice.

## What shipped

A quiet divided stats strip above the desktop Bills grid
(`lib/features/desktop/bills/bills_stats_strip.dart`), aggregating exactly
like the mobile `_BillsStatsStrip`:

| Cell | Rule |
|---|---|
| Bills | Count of bills in scope |
| Bookings | Σ `bookingCount` (bulk = quantity documents) |
| Gross | Σ actual (priced bills only) |
| Collected | Σ paid (all bills — mobile parity) |
| Due | Σ due (priced bills only), danger colour when > 0 |
| Documents done (bulk tab) | `done/total` completed bulk documents |
| Amt pending (when > 0) | Count of amount-pending bills |

**Scope (owner-confirmed on mobile):** kind + date range + booked-by. Search
text and the payment/bulk chips narrow the grid only — a widget test proves
the strip totals do not move while searching. Amount-pending bills count
towards bookings but never towards gross/due.

Accessibility: the strip carries one semantics summary
("Bill totals for this kind, date and source: 6 bills, 6 bookings, ₹4,874
gross, ₹3,050 collected, ₹1,824 due, 1 amount pending"); values use tabular
figures and scale down inside their column (no overflow at 900 px / 2.0).

## Evidence

Golden (1440×900, regenerated deliberately):

![bills golden](p2-bills-1440x900.png)

Live app under Xvfb (1600×1000, seeded demo data — note the red
`Amt pending 1` cell):

![bills live](p2-bills-1600x1000.png)

## Tests

- `BillsStats.fromBills` unit test (mixed small/bulk/pending fixture,
  documents-done percent).
- Widget tests: small-tab totals, bulk-tab documents cell, search-scope
  independence.
- Existing bulk-tab test updated: `0/10` now legitimately appears in the
  grid cell **and** the strip (`findsWidgets`).

## Gates

- `flutter analyze` clean · bills workspace suite 25/25.
- Full gate run recorded in `docs/STATE.md` for this commit.
