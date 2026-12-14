# Phase 2 — Shipments funnel + SLA strip

Date: 2026-12-14 · Branch `feat/desktop` · Owner-requested Phase 2, slice 5.

## What shipped

- **Movement strip** (`ShipmentsStatsStrip` over the shared strip): Moving ·
  Out for delivery · Delivered · Oldest waiting (days) · Stuck 7d+ —
  scope = every small bill (chips' scope; search/stage filter narrow the
  grid only). Oldest/Stuck turn danger-coloured only when breaching 7 days.
- **By-stage funnel panel** (`DesktopBreakdownPanel` with count formatter):
  non-zero stages in pipeline order with share bars. Yields (hidden) on
  windows shorter than 760 px or text scale > 1.5 so the grid always keeps
  a usable share — the strip still carries the headline figures there.
- **Age column** in the tracking grid: whole days since booking,
  right-aligned, danger colour for still-moving bills older than 7 days.

Pure aggregation (`ShipmentsStats.fromBills`, injectable `asOf`) unit-tested
with dated fixtures; widget tests cover strip/panel rendering and the
status-update flow (now scroll-aware: the detail pane is shorter with the
strip above it, and the sheet chip tap is scoped by widget type).

`DesktopBreakdownPanel` gained an optional `amountLabel` formatter
(counts for the funnel; money elsewhere unchanged).

## Evidence

![shipments live](p2-shipments-1600x1000.png)

(Live seeded data: 6 moving, oldest 3 d, Age column 0–3 d.)
