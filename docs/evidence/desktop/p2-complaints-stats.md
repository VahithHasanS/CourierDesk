# Phase 2 — Complaints strip + richer rows

Date: 2026-12-14 · Branch `feat/desktop` · Owner-requested Phase 2, slice 6.

## What shipped

- **Stats strip** (`ComplaintsStatsStrip`): Total · Open · Follow-up due ·
  High priority · Logged this month. Scope = every complaint (chips'
  scope; search/status narrow the grid only). Due/High cells turn danger
  colour when non-zero.
- **Richer Follow-up cell**: `Overdue Nd` (danger, bold) / `Today`
  (danger, bold) / plain date; resolved complaints stay muted. Shared
  pure helpers `complaintFollowUpLabel/Due` (date-only, injectable `asOf`).
- **Description column** in the grid (single-line ellipsis) so the row
  reads without opening the detail; pane widened (initial 880 / max 920,
  customer/category floors trimmed to fund it).

![complaints live](p2-complaints-1600x1000.png)

## Tests

- Unit: stats aggregation (open/due/high/this-month incl. resolved
  exclusion) and follow-up label boundaries with fixed `asOf`.
- Widget: strip cells, `Overdue 3d` / `Today` cells, description text.
- Existing detail test updated: the shared fixture description now
  legitimately appears in grid rows too (`findsWidgets`).
