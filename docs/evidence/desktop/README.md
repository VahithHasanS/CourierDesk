# Desktop Evidence

This folder holds the proof for desktop tasks: command output summaries,
screenshots and manual QA notes.

## Naming

- File: `<task-id>-<short-description>.md` and `.png`
- Example: `d1.3-shell-light-1280x800.png`

## Rules

- Use demo or anonymised data. Never capture real customer phone numbers,
  payment details or personal notes.
- Compress screenshots; keep each under ~500 KB.
- State whether a screenshot came from a real display or Xvfb.
- Link the evidence file from `STATE.md` and the task entry.
- A task without evidence is `REVIEW`, not `DONE`.

## Index

| Task | Evidence | Date | Result |
|---|---|---|---|
| D0 foundation (toolchain, baseline run, scripts, CI, docs) | [`d0-foundation.md`](d0-foundation.md) | 2026-12-13 | PASS on Linux; Windows not in scope |
| D1.1 platform capability ports | [`d1.1-platform-ports.md`](d1.1-platform-ports.md) | 2026-12-13 | PASS (175 tests, web build); no UI yet |
| D1.2 window management | [`d1.2-window-management.md`](d1.2-window-management.md) | 2026-12-13 | PASS on Linux (Xvfb): geometry measured; Windows runtime not verified |
| D1.3 desktop shell | [`d1.3-desktop-shell.md`](d1.3-desktop-shell.md) | 2026-12-13 | PASS on Linux (Xvfb): 209 tests, light/dark at 900/1280/1920 |
| D1.4 desktop router | [`d1.4-desktop-router.md`](d1.4-desktop-router.md) | 2026-12-13 | PASS on Linux (Xvfb): 213 tests, 8 destinations + deep links; Windows compile only |
| D1.5 master–detail scaffold | [`d1.5-master-detail.md`](d1.5-master-detail.md) | 2026-12-13 | PASS on Linux (Xvfb): 232 tests, splitter persisted across relaunch |
| D1.6 command palette | [`d1.6-command-palette.md`](d1.6-command-palette.md) | 2026-12-13 | PASS on Linux (Xvfb): 250 tests, ranking pinned |
| D1.7 shortcuts and help | [`d1.7-shortcuts-help.md`](d1.7-shortcuts-help.md) | 2026-12-13 | PASS on Linux (Xvfb): 264 tests, registry conflict-free |
| D1.8 theme and density | [`d1.8-theme-density.md`](d1.8-theme-density.md) | 2026-12-13 | PASS on Linux (Xvfb): 267 tests, contrast AA for all 21 theme combos |
| D1.9 tests and mobile regression | [`d1.9-tests-regression.md`](d1.9-tests-regression.md) | 2026-12-13 | PASS: 270 tests, shell goldens, Android debug APK builds |
| D1.10 D1 milestone close | D1.1–D1.9 files above + [`../../journal/2026-12-13.md`](../../journal/2026-12-13.md) closing gates | 2026-12-13 | PASS: `tool/verify.sh` (270 tests, docs clean) and `tool/desktop_check.sh` (Linux build + headless smoke) |
| D2.1 desktop data grid | [`d2.1-data-grid.md`](d2.1-data-grid.md) | 2026-12-13 | PASS: 290 tests, 186 cells built for 10k rows |
| D2.2 Bills grid | [`d2.2-bills-grid.md`](d2.2-bills-grid.md) | 2026-12-13 | PASS: 298 tests, real-app screenshot with seeded demo data |
| D2.3 saved views | [`d2.3-saved-views.md`](d2.3-saved-views.md) | 2026-12-14 | PASS: 306 tests, filters + grid layout restored; local-only |
| D2.4 batch actions | [`d2.4-batch-actions.md`](d2.4-batch-actions.md) | 2026-12-14 | PASS: 311 tests, selection-scoped actions |
| D2.5 bill detail pane | [`d2.5-bill-detail-pane.md`](d2.5-bill-detail-pane.md) | 2026-12-14 | PASS: 312 tests, real-app screenshot of the tabs |
| D2.6 composer sheet | [`d2.6-composer-sheet.md`](d2.6-composer-sheet.md) | 2026-12-14 | PASS: 317 tests, keyboard save + drafts |
| D2.7 shipments grid | [`d2.7-shipments-grid.md`](d2.7-shipments-grid.md) | 2026-12-14 | PASS: 323 tests on a real in-memory DB |
| D2.8 tests, goldens, performance | [`d2.8-tests-goldens-performance.md`](d2.8-tests-goldens-performance.md) | 2026-12-14 | PASS: 327 tests, 10k filter 8.09 ms (budget 100 ms) |
| D2.9 D2 milestone close | D2.1–D2.8 files above + [`../../journal/2026-12-13.md`](../../journal/2026-12-13.md) closing gates | 2026-12-14 | PASS: `tool/verify.sh` (327 tests, docs clean) and `tool/desktop_check.sh` (Linux build + headless smoke) |
| D3.1 customers workspace | [`d3.1-customers-desktop.md`](d3.1-customers-desktop.md) | 2026-12-14 | PASS: 333 tests, compact width opens the detail |
| D3.2 complaints workspace | [`d3.2-complaints-desktop.md`](d3.2-complaints-desktop.md) | 2026-12-14 | PASS: 339 tests, reminders re-planned on change; widget tests only (no screenshot) |
| D3.3 money workspace | [`d3.3-money-desktop.md`](d3.3-money-desktop.md) | 2026-12-14 | PASS: 344 tests, settlement excludes amount-pending |
| D3.4 reports workspace | [`d3.4-reports-desktop.md`](d3.4-reports-desktop.md) | 2026-12-14 | PASS: 349 tests, drill-down narrows the CSV |
| D3.5 dashboard | [`d3.5-dashboard-desktop.md`](d3.5-dashboard-desktop.md) | 2026-12-14 | PASS: 353 tests, section visibility persists |
| D4.1 settings workspace | [`d4.1-settings-desktop.md`](d4.1-settings-desktop.md) | 2026-12-14 | PASS: 360 tests, diagnostics copyable |
| D4.2 sync panel | [`d4.2-sync-panel.md`](d4.2-sync-panel.md) | 2026-12-14 | PASS for the panel; live round-trip pending owner QA |
| D4.3 auto-backup | [`d4.3-auto-backup.md`](d4.3-auto-backup.md) | 2026-12-14 | PASS: 371 tests; drag-and-drop blocked (dependency) |
| D4.4 notifications | [`d4.4-notifications.md`](d4.4-notifications.md) | 2026-12-14 | PASS for rules + centre; live popup manual QA |
| D4.5 app lock | [`d4.5-app-lock.md`](d4.5-app-lock.md) | 2026-12-14 | PASS for PIN + gate; Windows Hello needs the owner PC |
| D3.6 D3 milestone close | D3.1–D3.5 files above + [`../../journal/2026-12-13.md`](../../journal/2026-12-13.md) closing gates | 2026-12-14 | PASS: `tool/verify.sh` (354 tests, docs clean) and `tool/desktop_check.sh` (Linux build + headless smoke) |
| D4.6 D4 milestone close | D4.1–D4.5 files above + [`../../journal/2026-12-14.md`](../../journal/2026-12-14.md) closing gates | 2026-12-14 | PASS: `tool/verify.sh` (389 tests) and `tool/desktop_check.sh` |
| D5.1 performance pass | (no dedicated evidence file — budgets recorded in `TESTING.md` and [`d2.8-tests-goldens-performance.md`](d2.8-tests-goldens-performance.md)) | 2026-12-14 | PASS: 10k filter 8.09 ms (budget 100 ms), grid virtualisation measured |
| D5.2a premium UI/UX pass | [`d5.2a-ui-ux-pass.md`](d5.2a-ui-ux-pass.md) | 2026-12-14 | PASS: shared chrome on 6 workspaces, 392 tests, goldens regenerated; owner screenshots are visual authority |
| D5.2b toolbar and grid polish | [`d5.2b-toolbar-grid-polish.md`](d5.2b-toolbar-grid-polish.md) | 2026-12-14 | PASS: 407 tests, one-row filter chips, 36 px search field, fitted grid columns; screenshots inspected |
| D5.2 accessibility pass | [`d5.2-accessibility.md`](d5.2-accessibility.md) | 2026-12-14 | PASS: contrast/focus/semantics suites green; reduced-motion + Users overflow fixes; live screen-reader pass waived (D5.5) |
| P2 Bills stats strip | [`p2-bills-stats-strip.md`](p2-bills-stats-strip.md) | 2026-12-14 | PASS: kind+date+source scope, search-independent; golden + screenshot inspected |
| P2 Customers date filter + stats strip | [`p2-customers-stats-strip.md`](p2-customers-stats-strip.md) | 2026-12-14 | PASS: booked-in range filter + shared stats strip extracted |
| P2 Money analytics parity | [`p2-money-analytics.md`](p2-money-analytics.md) | 2026-12-14 | PASS: aging/collection/expense/settlement strips + breakdown panels; live screenshots |
| P2 Reports visuals parity | [`p2-reports-visuals.md`](p2-reports-visuals.md) | 2026-12-14 | PASS: daily bookings chart, aging panel, slice share bars, top-owing card |
| P2 Shipments funnel + SLA | [`p2-shipments-funnel.md`](p2-shipments-funnel.md) | 2026-12-14 | PASS: movement strip, by-stage funnel, Age column |
| P2 Complaints strip + richer rows | [`p2-complaints-stats.md`](p2-complaints-stats.md) | 2026-12-14 | PASS: totals strip, Today/Overdue follow-ups, Description column |
| P2 Dashboard upgrade (Phase 2 complete) | [`p2-dashboard-upgrade.md`](p2-dashboard-upgrade.md) | 2026-12-14 | PASS: commission banner, KPI deltas, real activity feed |
| P3 foundations (schema v7, backup v5) | [`p3-foundations.md`](p3-foundations.md) | 2026-12-14 | PASS: remittances/invoices below UI; local PG smoke; server 0003 deployed |
| P3 desktop UI (Remittance + Invoices) | [`p3-desktop-ui.md`](p3-desktop-ui.md) | 2026-12-14 | PASS: rail 8→10 destinations; screenshot-verified live |
| P3 mobile UI + complaint upgrades (Phase 3 complete) | [`p3-mobile-ui.md`](p3-mobile-ui.md) | 2026-12-14 | PASS: Money Remit + Bills Invoices segments; autocomplete + raise-from-bill |
| D5.3 Linux packaging | [`d5.3-linux-packaging.md`](d5.3-linux-packaging.md) | 2026-12-15 | PASS: `.deb` + AppImage verified by extract/install/run; parcel icon |
| D5.4 Windows packaging | [`d5.4-windows-packaging.md`](d5.4-windows-packaging.md) | 2026-12-15 | PASS* script/ISS authored, CI configured; first CI packaging run pending verification at D5.7 audit; runtime QA on owner PC |
| D5.5 QA matrix | [`d5.5-qa-matrix.md`](d5.5-qa-matrix.md) | 2026-12-15 | PASS with waivers: 459 tests; Windows runtime/printer/tablet-device/AT/Phase-4-phone rows waived with reasons |
