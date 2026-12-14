# Phase 3 (desktop UI) — Remittance + Invoices destinations

Date: 2026-12-14 · Branch `feat/desktop` · ADR-036.

## What shipped

- **Rail/router**: 8 → 10 destinations (Invoices after Bills in Workspace,
  Remittance after Money in Finance), matching StatefulShellRoute
  branches, Ctrl+9 / Ctrl+0 shortcuts. Shell goldens regenerated
  (diff confined to the rail column).
- **Statements service** (`lib/core/demo/statements.dart`): pure
  `buildRemittance` / `buildInvoice` / `nextInvoiceNumber` with unit tests
  (snapshot vs fallback commission, pending exclusion, inclusive end day,
  per-year numbering).
- **PDFs**: `BillPdf.buildRemittanceStatement` (A5 statement family) and
  `BillPdf.buildInvoice` (A5, party box, lines table, total in words,
  exclusion note, signatures) — byte tests added.
- **Remittance workspace**: period chips (Today / This week / This month /
  Custom) drive a live preview strip (Booked / Commission / Payable /
  Bills / Amt pending); Create freezes the snapshot (blocked with a
  message when no priced bills); grid + detail pane with Print (print
  dialog) and Delete (confirm).
- **Invoices workspace**: billable-customer menu picker + period presets;
  preview strip (Priced bills / Subtotal / Paid / Due / Amt pending);
  Create issues the next `INV-<year>-<seq>`; grid + detail with frozen
  lines, Print and Delete (number never reused).

Live app (seeded data, Xvfb 1600×1000):

![remittance](p3-remittance-1600x1000.png)
![invoices](p3-invoices-1600x1000.png)

(Week preview matches the Money settlement week figures exactly — same
aggregation path. Invoice detail/print flows are covered by widget tests.)

## Tests

- `statements_test` (4), PDF tests (+1 remittance/invoice), remittance +
  invoices workspace suites (5 + 5), shell destinations test updated to
  ten, shortcuts green.
