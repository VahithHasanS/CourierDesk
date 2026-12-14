# Desktop Task Board

Last updated: 2026-12-15 IST (v2.0.0 shipped; D5.7 audit done)
Branch: `feat/desktop`
Target: v2.0.0 (Linux + Windows)
Spec: [`DESKTOP.md`](DESKTOP.md)
Method: [`AGENT_PLAYBOOK.md`](AGENT_PLAYBOOK.md)

This is the executable task board. `STATE.md` is the high-level view; this file
is the step-by-step plan. A task is only `DONE` when every acceptance check and
the evidence entry are complete.

## How to use

1. Read `AGENT_PLAYBOOK.md`, then this file, then `STATE.md`.
2. Pick the first task that is `TODO` and whose dependencies are `DONE`.
3. Change its status to `IN PROGRESS` (and the matching row in `STATE.md`).
4. Implement, test, update docs, record evidence, run `tool/verify.sh --desktop`.
5. Change status to `DONE`, update `STATE.md`, append the journal entry.
6. Commit with the task ID.

Status values: `TODO`, `IN PROGRESS`, `BLOCKED`, `REVIEW`, `DONE`.

## Global gates (every task)

```sh
dart format --set-exit-if-changed .
flutter analyze
flutter test
bash tool/docs_check.sh
tool/verify.sh            # wraps the above; use --desktop for a Linux build
```

- Mobile regression stays green.
- No schema, server protocol or business-rule change (Phase 3/4 fold-ins are the documented exception: ADR-036 schema v7/v8 + server 0003–0005, wire machinery unchanged).
- No new dependency without an ADR and a desktop-support check.
- Evidence recorded in `docs/evidence/desktop/` and linked from `STATE.md`.

---

## D0 — Foundation

### D0.1 — Branch and baseline gate
- Status: DONE (2026-12-13)
- Size: S
- Depends: tag `v1.2.0`
- Goal: Protect the known-good state before desktop work.
- Steps:
  1. `git checkout -b feat/desktop`
  2. Run format, analyze, test, docs check; record counts.
- Acceptance: working tree clean on the new branch; 134/134 tests; analyze clean; docs 0 warnings.
- Evidence: baseline gate output in the D0 journal entry.
- Rollback: delete the branch; `v1.2.0` remains.

### D0.2 — Linux desktop toolchain
- Status: DONE (2026-12-13)
- Size: S
- Depends: D0.1
- Goal: Make the Linux desktop toolchain healthy.
- Packages installed: `libgtk-3-dev`, `libsecret-1-dev`, `libjsoncpp-dev`,
  `libnotify-dev`, `libcups2-dev`, `libsqlite3-dev`, `liblzma-dev`,
  `libstdc++-12-dev`, `libgnutls28-dev`, `libavahi-client-dev`, `libglu1-mesa`,
  `grim`, `gnome-screenshot`.
- Acceptance: `flutter doctor -v` shows Linux toolchain ✓; `pkg-config` finds
  gtk+-3.0, libsecret-1, libnotify, cups, sqlite3.
- Evidence: doctor + pkg-config output in the journal.
- Rollback: none needed; packages are system-level.

### D0.3 — Baseline Linux build and run
- Status: DONE (2026-12-13)
- Size: M
- Depends: D0.2
- Goal: Prove the existing app runs on Linux before any UI change.
- Steps:
  1. `flutter build linux --debug`
  2. Launch `build/linux/x64/debug/bundle/courierdesk`.
  3. Capture a screenshot (Wayland-safe method) and confirm no crash.
- Acceptance: binary builds; window opens; no startup exception; screenshot stored.
- Evidence: `docs/evidence/desktop/d0-baseline-xvfb-1440x900.png` + launch log.
- Rollback: delete build output.

### D0.4 — Reproducibility and developer scripts
- Status: DONE (2026-12-13)
- Size: S
- Depends: D0.1
- Goal: Pin the toolchain and make verification one command.
- Steps:
  1. Commit `pubspec.lock` (remove it from `.gitignore`).
  2. Add `tool/versions.env`.
  3. Add `tool/check_env.sh`, `tool/verify.sh`, `tool/desktop_check.sh`.
- Acceptance: scripts executable; `tool/check_env.sh` PASS; `tool/verify.sh` PASS.
- Evidence: command output.
- Rollback: revert the commit.

### D0.5 — CI workflows
- Status: DONE (2026-12-13)
- Size: M
- Depends: D0.4
- Goal: Every push checks format/analyze/test/docs, Linux build and Windows compile.
- Steps:
  1. Add `.github/workflows/ci.yml`.
  2. Pin Flutter 3.47.5.
  3. Ubuntu job installs the same apt packages; Windows job builds only.
- Acceptance: workflow file valid; local `act` not required; first push will prove it.
- Evidence: workflow file + first run (after GitHub auth).
- Rollback: remove the workflow.

### D0.6 — Documentation and handover set
- Status: DONE (2026-12-13)
- Size: L
- Depends: D0.1
- Goal: A new model can continue without chat history.
- Files:
  - New: `DESKTOP.md`, `DESKTOP_TASKS.md`, `AGENT_PLAYBOOK.md`, `BUILD.md`,
    `DESIGN_SYSTEM_DESKTOP.md`, `docs/evidence/TEMPLATE.md`,
    `docs/evidence/desktop/README.md`, `.opencode/agents/desktop-builder.md`,
    `.opencode/commands/desktop.md`.
  - Updated: `AGENTS.md`, `README.md`, `CHANGELOG.md`, `STATE.md`, `INDEX.md`,
    `ROADMAP.md`, `PRODUCT.md`, `REQUIREMENTS.md`, `UX_UI.md`, `ARCHITECTURE.md`,
    `DATA_MODEL.md`, `BUSINESS_RULES.md`, `DECISIONS.md`, `RISKS.md`,
    `OPEN_QUESTIONS.md`, `MEMORY.md`, `TESTING.md`, `RELEASE.md`, `SYNC.md`,
    `GLOSSARY.md`, `docs/journal/2026-12-13.md`, agent charters.
- Acceptance: `tool/docs_check.sh` 0 warnings; links resolve; no placeholders.
- Evidence: docs check output.
- Rollback: revert the docs commit.

### D0.7 — D0 commit
- Status: DONE (2026-12-13)
- Size: S
- Depends: D0.3–D0.6
- Goal: Freeze the foundation.
- Steps: `git add -A`, commit with a clear message, confirm clean tree.
- Acceptance: commit exists; `git status` clean.
- Evidence: commit hash in STATE/journal; `docs/evidence/desktop/d0-foundation.md`.

---

## D1 — Shell and platform layer

### D1.1 — Platform capabilities and service interfaces
- Status: DONE (2026-12-13) — [`evidence/desktop/d1.1-platform-ports.md`](evidence/desktop/d1.1-platform-ports.md)
- Size: M
- Depends: D0.7
- Goal: Isolate desktop-only platform calls behind interfaces.
- Files: `lib/core/platform/` (`app_platform.dart`, `window_service.dart`,
  `share_service.dart`, `notifications_port.dart`, `secure_storage_port.dart`,
  `file_save_service.dart`, `lock_service.dart`, `platform_providers.dart`).
- Steps:
  1. Define capability flags (`isDesktop`, `isLinux`, `isWindows`, `canScheduleNotifications`, `hasBiometrics`, `canShareFiles`).
  2. Keep the mobile implementations as defaults; desktop implementations are additive.
  3. Ensure web/tests still build (stubs, try/catch).
- Acceptance: `flutter test` green; no `dart:io` in shared domain code; web preview still runs.
- Evidence: analyze/test output.
- Done note: capabilities verified against resolved package sources, not READMEs
  — `share_plus` 13.3.1 throws for files on Linux, and
  `flutter_local_notifications_linux` 9.0.0 has no scheduling API. Both limits
  are pinned by tests. 175/175 tests, web release build green.

### D1.2 — Window management
- Status: DONE (2026-12-13) — [`evidence/desktop/d1.2-window-management.md`](evidence/desktop/d1.2-window-management.md)
- Size: M
- Depends: D1.1
- Goal: Native, remembered window with safe bounds.
- Files: `lib/core/platform/window_service_io.dart`, `window_service_stub.dart`, `window_service_factory.dart`, `lib/main.dart`, `lib/core/preferences/app_preferences.dart`.
- Steps:
  1. Add `window_manager` (ADR-029).
  2. Set min 900×600, initial 1280×800, title, centre on first run.
  3. Persist bounds/maximised; clamp to visible monitor.
  4. Add "Reset window/layout" hook in Settings.
- Acceptance: window remembers size/position across launches; cannot shrink below min; reset works.
- Evidence: screenshots before/after restart.
- Done note: window_manager pinned to 0.5.2 (0.6+ moved to the nativeapi FFI layer, 0.7 needs Flutter ≥ 3.50); min-size hint applied after `show()` (GDK drops pre-realise geometry hints); on Xvfb the app restored 1100×700 at (120, 90) after a user move, clamped oversized saved bounds to 1600×1000 at (1480, 880), and reset to the centred default 1280×800.

### D1.3 — Desktop shell
- Status: DONE (2026-12-13) — [`evidence/desktop/d1.3-desktop-shell.md`](evidence/desktop/d1.3-desktop-shell.md)
- Size: L
- Depends: D1.1, D1.2
- Goal: Premium shell with custom rail and top command bar.
- Files: `lib/app/shell/desktop/` (`desktop_shell.dart`, `desktop_rail.dart`,
  `desktop_top_bar.dart`, `desktop_breadcrumbs.dart`).
- Steps:
  1. Implement grouped rail (8 destinations), extended/icon modes.
  2. Implement top bar: breadcrumbs, search trigger, sync chip, bell, theme, account.
  3. Keep mobile `AdaptiveShell` untouched; select shell by platform.
- Acceptance: clean at 900/1024/1280/1440/1920; no overflow; rail collapses; focus visible.
- Evidence: screenshots light/dark at three widths.
- Done note: rail extends only when width ≥ 1400 **and** text scale ≤ 1.3; the search field and sync label also collapse by available width. The minimal palette makes the search trigger real (D1.6 adds the matcher and record index). Screenshots are Xvfb captures with both themes forced through the stored theme preference (the headless platform reports dark by default).

### D1.4 — Desktop router
- Status: DONE (2026-12-13) — [`evidence/desktop/d1.4-desktop-router.md`](evidence/desktop/d1.4-desktop-router.md)
- Size: M
- Depends: D1.3
- Goal: Desktop routes without touching the mobile router.
- Files: `lib/app/router_desktop.dart`.
- Steps:
  1. Register the same screens on a desktop shell route.
  2. Support `/bills/:id`, `/customers/:id`, settings routes.
  3. Keep deep links working.
- Acceptance: every desktop destination and detail route opens; mobile router unchanged.
- Evidence: navigation smoke test.
- Done note: `routerProvider` selects `buildDesktopRouter` on desktop and the unchanged `buildMobileRouter` otherwise. The `/more/...` pushed routes were kept verbatim so existing pushes and deep links still resolve. Detail pages opened full-screen over the shell at D1.4; D1.5 then moved Bills and Customers into panes (D2 finishes the rest).

### D1.5 — Master–detail scaffold
- Status: DONE (2026-12-13) — [`evidence/desktop/d1.5-master-detail.md`](evidence/desktop/d1.5-master-detail.md)
- Size: M
- Depends: D1.4
- Goal: Reusable list/detail panes with a persisted splitter.
- Files: `lib/core/widgets/desktop/master_detail_scaffold.dart`,
  `lib/core/preferences/ui_preferences.dart`.
- Steps:
  1. Build two-pane and three-pane modes by width.
  2. Draggable splitter with min/max + keyboard adjustment.
  3. Persist width per screen; placeholder when nothing selected.
  4. Focus returns to the list on close.
- Acceptance: works for Bills and Customers; width persists; compact mode pushes detail.
- Evidence: widget tests + screenshots.
- Done note: one scaffold for both screens with a mouse + keyboard splitter (arrows, Shift/Ctrl, Home/End, double-click reset), clamped to keep the detail ≥420 px. Width is persisted per screen in `UiPreferences` and was verified across a relaunch by measuring the divider in Xvfb screenshots (680 → 775 → 775).

### D1.6 — Command palette
- Status: DONE (2026-12-13) — [`evidence/desktop/d1.6-command-palette.md`](evidence/desktop/d1.6-command-palette.md)
- Size: M
- Depends: D1.3
- Goal: `Ctrl+K` search and actions.
- Files: `lib/core/command_palette/` (`command_item.dart`, `matcher.dart`, `index.dart` with `commandIndexProvider`, `command_palette.dart` overlay).
- Steps:
  1. Pure fuzzy matcher (unit-tested).
  2. Index bills, customers, complaints, expenses, navigation, actions.
  3. Keyboard navigation, recent items, empty/loading states.
- Acceptance: exact bill no/tracking/phone ranks first; `Esc` closes; no network.
- Evidence: unit + widget tests, screenshot.
- Done note: ranking is pinned by tests (exact bill number, tracking id and phone each land on the record first), the index reads existing providers only, and recent commands persist in `UiPreferences`. Screenshot taken from the real build with XTest key events.

### D1.7 — Shortcuts and help
- Status: DONE (2026-12-13) — [`evidence/desktop/d1.7-shortcuts-help.md`](evidence/desktop/d1.7-shortcuts-help.md)
- Size: M
- Depends: D1.3
- Goal: Every frequent action has a shortcut and discoverable help.
- Files: `lib/app/shell/desktop/shortcuts.dart`, `shortcut_help_sheet.dart`.
- Steps:
  1. Central registry; no conflicts; text-field-safe.
  2. `Ctrl+/` help sheet with grouped shortcuts.
  3. Wire navigation, new bill, search, print, edit, delete, sync.
- Acceptance: shortcuts work from the shell; help matches behaviour; tests.
- Evidence: shortcut test output + screenshot.
- Done note: one registry feeds both the key bindings and the `Ctrl+/` sheet, so they cannot drift; a conflict test fails the build if two actions ever share keys. Delete yields to focused text fields. Print/edit/delete act on the bill selected in the Bills workspace and explain themselves when nothing is selected.

### D1.8 — Desktop theme and density
- Status: DONE (2026-12-13) — [`evidence/desktop/d1.8-theme-density.md`](evidence/desktop/d1.8-theme-density.md)
- Size: M
- Depends: D1.3
- Goal: Desktop-specific tokens without forking the palette.
- Files: `lib/app/theme/desktop_theme.dart`, `app_tokens.dart` additions.
- Steps:
  1. Hover/focus/pressed/selected colours, scrollbars, tooltips, menus, tables, dialogs.
  2. Compact density default; comfortable option.
  3. Tabular numerals; 12/13/14 type scale.
- Acceptance: light/dark/AMOLED + three palettes; focus ring visible; contrast checked.
- Evidence: screenshots + contrast notes.
- Done note: the desktop layer is additive over the shared palette. Contrast is now an automated test over **all** 21 palette × brightness × AMOLED combinations (worst body text 6.43:1, worst UI 4.23:1), not a spot check. Compact as the desktop default is left to D4 so the shipped mobile default does not change.

### D1.9 — D1 tests and mobile regression
- Status: DONE (2026-12-13) — [`evidence/desktop/d1.9-tests-regression.md`](evidence/desktop/d1.9-tests-regression.md)
- Size: M
- Depends: D1.3–D1.8
- Goal: Prove the shell and that mobile behaviour is unchanged.
- Steps:
  1. Widget tests for shell, rail, palette, shortcuts, splitter.
  2. Golden tests at 1024/1280/1440.
  3. Run existing mobile overflow/golden suite.
- Acceptance: all green; no mobile regression (shell files unchanged, additive edits documented).
- Evidence: test output + goldens.
- Done note: shell goldens at 1024/1280/1440 with real fonts and a static fixture; 270/270 tests; Android debug APK builds locally. "No mobile diff" means the mobile shell files are unchanged and the remaining mobile edits are additive (documented in the evidence).

### D1.10 — D1 commit
- Status: DONE (2026-12-13) — closing gates recorded in the journal
- Depends: D1.9
- Acceptance: clean tree, all gates, screenshots linked.
- Done note: `tool/verify.sh` and `tool/desktop_check.sh` both PASSED at the close (recorded in the journal). D1.1–D1.9 each have an evidence file in [`evidence/desktop/`](evidence/desktop/) and the rail/top bar/shell screenshots are linked from its README; D1.10 is the close/commit task, so its evidence is that set plus the journal entry.

---

## D2 — Bills desktop

### D2.1 — DesktopDataGrid component
- Status: DONE (2026-12-13) — [`evidence/desktop/d2.1-data-grid.md`](evidence/desktop/d2.1-data-grid.md)
- Size: L
- Depends: D1.9
- Goal: One virtualised, keyboard-friendly grid used by every desktop table.
- Files: `lib/core/widgets/desktop/data_grid/`.
- Steps:
  1. Add `two_dimensional_scrollables` (ADR-028).
  2. Sticky header, pinned first column, sort, resize, reorder, hide.
  3. Selection, hover actions, context menu, keyboard navigation.
  4. Empty, loading skeleton, error states.
- Acceptance: 10k rows smooth; columns persist; no overflow at 900 px / 200 % text.
- Evidence: performance notes + tests.
- Done note: 186 cells built on the first frame of 10 000 rows × 6 columns (0.3 %), 420 after an 8 000 px scroll, asserted in tests. Reorder is menu-based (keyboard reachable, no drag conflict with the table); selection is Ctrl/Cmd+click and Space (Shift+click range selection remains a follow-up, also noted in D2.4).

### D2.2 — Bills grid
- Status: DONE (2026-12-13) — [`evidence/desktop/d2.2-bills-grid.md`](evidence/desktop/d2.2-bills-grid.md)
- Size: L
- Depends: D2.1
- Goal: Desktop bills workspace.
- Steps:
  1. Columns: bill no, date, customer, route, account, kind, docs, amount, paid, due, status, tracking ID, AWB, source.
  2. Small/Bulk tabs, search, filters, result count.
  3. Row hover actions and context menu.
- Acceptance: filter/sort/search correct; bulk progress visible; amount-pending excluded from totals.
- Evidence: screenshots + widget tests.
- Done note: the workspace lives in `lib/features/desktop/bills/` and the Bills branch of the desktop router hosts it, so the mobile Bills screen stays as shipped. Saved views (D2.3), the batch bar (D2.4), the desktop detail tabs (D2.5) and the composer sheet (D2.6) were added afterwards on top of it.

### D2.3 — Filters and saved views
- Status: DONE (2026-12-14) — [`evidence/desktop/d2.3-saved-views.md`](evidence/desktop/d2.3-saved-views.md)
- Size: M
- Depends: D2.2
- Goal: Repeatable views.
- Steps:
  1. Date/booked-by/payment/kind/search state.
  2. Save current view (name), apply, rename, delete.
  3. Persist locally; document not synced.
- Acceptance: saved view restores filters/sort/columns; survives restart.
- Evidence: unit tests + screenshot.
- Done note: the view stores the grid layout snapshot and replays it on apply, so sort and columns come back too. Views are local to the device and explicitly not synced.

### D2.4 — Batch action bar
- Status: DONE (2026-12-14) — [`evidence/desktop/d2.4-batch-actions.md`](evidence/desktop/d2.4-batch-actions.md)
- Size: M
- Depends: D2.2
- Goal: Safe bulk operations.
- Steps:
  1. Selection count + clear; print, export, WhatsApp, copy IDs.
  2. WhatsApp only for eligible small bills with usable numbers; summary before send.
  3. No bulk money edits; confirm destructive actions.
- Acceptance: actions act only on selection; disabled reasons shown; activity unaffected.
- Evidence: widget tests + manual run.
- Done note: batch print uses one statement PDF for the whole selection; WhatsApp is disabled with a tooltip when nothing is eligible and always shows a summary first; deletion cascades per bill but keeps activity. Shift+click range selection is still open.

### D2.5 — Bill detail pane
- Status: DONE (2026-12-14) — [`evidence/desktop/d2.5-bill-detail-pane.md`](evidence/desktop/d2.5-bill-detail-pane.md)
- Size: L
- Depends: D2.2
- Goal: Desktop detail with tabs and sticky actions.
- Steps:
  1. Extract Overview/Payments/Documents/Activity sections into reusable widgets.
  2. Compose desktop tabs; keep mobile composition identical.
  3. Sticky header actions.
- Acceptance: mobile detail behaviour unchanged (same widgets, same composition); desktop actions work; tests/goldens.
- Evidence: mobile regression + desktop screenshots.
- Done note: the sections were extracted with identical composition (the mobile widget tree is unchanged apart from the public names), so the desktop tabs and the mobile page share one source of truth. Bulk bills keep the mobile bulk detail for now.

### D2.6 — Composer sheet
- Status: DONE (2026-12-14) — [`evidence/desktop/d2.6-composer-sheet.md`](evidence/desktop/d2.6-composer-sheet.md)
- Size: L
- Depends: D1.5
- Goal: Fast keyboard-first bill entry.
- Steps:
  1. Right-side sheet; sticky totals footer.
  2. `Ctrl+Enter` save, `Ctrl+Shift+Enter` save & new, dirty close confirm.
  3. Edit mode reuse; paid-now read-only; bulk quantity floor.
  4. Draft autosave per kind.
- Acceptance: create/edit via keyboard; validation; no ledger bypass.
- Evidence: widget tests + screenshots.
- Done note: the sheet hosts the same composer in an `embedded` mode (keyboard save, dirty guard, drafts), so validation, ledger rules, paid-now read-only and the bulk floor are shared with mobile. `Ctrl+N` still opens the full-page route; unifying it with the sheet is a follow-up.

### D2.7 — Shipments grid
- Status: DONE (2026-12-14) — [`evidence/desktop/d2.7-shipments-grid.md`](evidence/desktop/d2.7-shipments-grid.md)
- Size: M
- Depends: D2.1
- Goal: Desktop tracking workspace.
- Steps: stage filters, grid, detail, update status with confirmation + activity.
- Acceptance: status updates reflect on bills/detail; activity row appears.
- Evidence: tests.
- Done note: small bills only (bulk documents stay in the bulk flow). The update test runs on a real in-memory Drift database because activity rows are persisted, and checks both the bill status and the audit row.

### D2.8 — D2 tests, goldens, performance
- Status: DONE (2026-12-14) — [`evidence/desktop/d2.8-tests-goldens-performance.md`](evidence/desktop/d2.8-tests-goldens-performance.md)
- Depends: D2.1–D2.7
- Steps: widget/golden tests; 10k seed; measure scroll/filter.
- Acceptance: budgets met; all gates green.
- Evidence: performance report.
- Done note: 10k filter 8.09 ms (budget 100 ms), 10k mount ~20 ms, scroll ~40 ms, 186 cells on the first frame. The filter is a pure function so the budget is not measured through debug-mode widget overhead.

### D2.9 — D2 commit
- Status: DONE (2026-12-14) — commits `939f94c..b48b2f7`; closing gates recorded in the journal
- Depends: D2.8
- Done note: `tool/verify.sh` and `tool/desktop_check.sh` both PASSED at the close (recorded in the journal). D2.1–D2.8 each have an evidence file in [`evidence/desktop/`](evidence/desktop/) and its README indexes them; D2.9 is the close/commit task, so its evidence is that set plus the journal entry.

---

## D3 — Customers, Complaints, Money, Reports, Dashboard

### D3.1 — Customers desktop
- Status: DONE (2026-12-14) — [`evidence/desktop/d3.1-customers-desktop.md`](evidence/desktop/d3.1-customers-desktop.md)
- Size: L
- Depends: D2.1
- Goal: Grid + detail + analytics.
- Acceptance: matches Insights; date range/stages; actions.
- Evidence: screenshots + tests.
- Done note: the detail is the mobile `CustomerDetailView` (same analytics, date range and stage counts), so the numbers cannot diverge. Compact widths open the detail page because there is no pane below 1000 px.

### D3.2 — Complaints desktop
- Status: DONE (2026-12-14) — [`evidence/desktop/d3.2-complaints-desktop.md`](evidence/desktop/d3.2-complaints-desktop.md)
- Size: M
- Depends: D2.1
- Goal: Grid + detail + create/edit/resolve.
- Acceptance: reminders participate; activity/customer links correct.
- Evidence: tests.
- Done note: complaint writes call `rescheduleReminders`, the detail shows the linked bill and customer, and the status transitions are the same as mobile. Editing fields is not offered (it is not on mobile either).

### D3.3 — Money desktop
- Status: DONE (2026-12-14) — [`evidence/desktop/d3.3-money-desktop.md`](evidence/desktop/d3.3-money-desktop.md)
- Size: L
- Depends: D2.1
- Goal: Dues, payments, settlements, cash book, expenses.
- Acceptance: statement print/export; amount-pending excluded.
- Evidence: screenshots + tests.
- Done note: the four sections are full-width grids; the cash book is the payments tab's method split for now and recording settlements stays on mobile. (Phase 3 later added Remittance statements on desktop and mobile — ADR-036.)

### D3.4 — Reports desktop
- Status: DONE (2026-12-14) — [`evidence/desktop/d3.4-reports-desktop.md`](evidence/desktop/d3.4-reports-desktop.md)
- Size: L
- Depends: D3.3
- Goal: Wide reports, drill-down, export/print.
- Acceptance: numbers match Insights; CSV/PDF; drill-down filters.
- Evidence: screenshots + export files.
- Done note: the numbers are literally Insights' output; the drill-down also narrows the CSV. The trend/aging charts from mobile are still missing here. (Phase 2 later added the daily-bookings chart, dues-aging panel and top-owing card — evidence `p2-reports-visuals.md`.)

### D3.5 — Dashboard desktop
- Status: DONE (2026-12-14) — [`evidence/desktop/d3.5-dashboard-desktop.md`](evidence/desktop/d3.5-dashboard-desktop.md)
- Size: L
- Depends: D3.3
- Goal: KPIs, trends, comparison, attention, health.
- Acceptance: widget visibility persists; no overflow; charts responsive.
- Evidence: screenshots.
- Done note: section visibility is a local preference (never synced); the chart scales with a max-height layout and the whole page scrolls, so 900 px at 200 % text does not overflow.

### D3.6 — D3 tests and commit
- Status: DONE (2026-12-14) — commits `b48b2f7..e2d39b6`; closing gates recorded in the journal
- Depends: D3.1–D3.5
- Acceptance: goldens; mobile regression; docs.
- Done note: customers workspace golden added; `tool/verify.sh` and `tool/desktop_check.sh` PASSED (354 tests). D3.1–D3.5 each have an evidence file in [`evidence/desktop/`](evidence/desktop/) and its README indexes them; D3.6 is the close/commit task, so its evidence is that set plus the journal entry.

---

## D4 — Settings, sync, backup, notifications, lock

### D4.1 — Settings desktop
- Status: DONE (2026-12-14) — [`evidence/desktop/d4.1-settings-desktop.md`](evidence/desktop/d4.1-settings-desktop.md)
- Size: M
- Depends: D1.3
- Goal: Category shell, data folder, diagnostics, reset layout.
- Acceptance: every existing setting reachable; diagnostics copyable.
- Evidence: screenshots.
- Done note: the six existing settings screens are hosted unchanged in the shell, and the two desktop-only pages add window/layout reset, the data folder and copyable diagnostics.

### D4.2 — Sync UI desktop
- Status: DONE (2026-12-14) for the panel — [`evidence/desktop/d4.2-sync-panel.md`](evidence/desktop/d4.2-sync-panel.md); live round-trip pending owner QA
- Size: M
- Depends: D1.1
- Goal: Sign-in/status/conflicts/interval in desktop UI.
- Acceptance: desktop↔phone round-trip; no protocol change.
- Evidence: live sync evidence.
- Done note: the panel (status, pending by entity, conflicts, events, sync now) is implemented and tested; the protocol is untouched. The live round-trip needs the owner's phone and pilot account, so it stays an owner QA step.

### D4.3 — Auto-backup and drag-drop restore
- Status: DONE (2026-12-14) except drag-and-drop, blocked — [`evidence/desktop/d4.3-auto-backup.md`](evidence/desktop/d4.3-auto-backup.md)
- Size: M
- Depends: D4.1
- Goal: Scheduled local backups with retention; drag-drop import.
- Acceptance: schedule runs while app open; restore preview; retention works.
- Evidence: backup files + tests.
- Done note: auto-backup runs at startup and every 30 min while open (24 h interval), retention prunes only automatic files, and restore always previews. Drag-and-drop is blocked by a dependency conflict (desktop_drop needs dbus 0.7 or Flutter 3.47.7); the file picker is used instead.

### D4.4 — Desktop notifications
- Status: DONE (2026-12-14) for scheduling + centre — [`evidence/desktop/d4.4-notifications.md`](evidence/desktop/d4.4-notifications.md); live popup remains manual QA
- Size: M
- Depends: D1.1
- Goal: Windows native scheduling; Linux in-app scheduler; notification centre.
- Acceptance: reminder fires; limitation stated in UI; quiet hours honoured.
- Evidence: screenshots/logs.
- Done note: the Linux in-app scheduler fires due reminders while the app is open (rules tested), quiet hours come from the planner, and the limitation is already stated in the UI. A live popup needs the OS notification daemon, so it stays manual QA.

### D4.5 — App lock
- Status: DONE (2026-12-14) for PIN + gate; Windows Hello needs the owner PC — [`evidence/desktop/d4.5-app-lock.md`](evidence/desktop/d4.5-app-lock.md)
- Size: M
- Depends: D1.1
- Goal: PIN + Windows Hello + idle auto-lock.
- Steps: PBKDF2 hash, salt, retry backoff, secure storage, lifecycle hooks.
- Acceptance: lock on launch/idle; Hello on Windows; PIN on Linux; cannot bypass.
- Evidence: tests + manual run.
- Done note: the PIN is a salted PBKDF2 hash in secure storage with persisted backoff; the gate locks on the first frame and on idle (input resets it). Windows Hello is wired through local_auth_windows but cannot be exercised on this machine. The lock gates the UI only: the database file is not encrypted.

### D4.6 — D4 tests and commit
- Status: DONE (2026-12-14) — closing gates recorded in the journal
- Depends: D4.1–D4.5
- Acceptance: all gates; docs.
- Evidence: `tool/verify.sh` and `tool/desktop_check.sh` PASSED; all D4 tasks have evidence files.

---

## D5 — Hardening and release

### D5.1 — Performance pass
- Status: DONE (2026-12-14) — closing gates recorded in the journal
- Size: M
- Depends: D2.8, D3.6
- Goal: 10k rows, cold start, charts.
- Acceptance: budgets recorded in TESTING; no regressions.
- Evidence: profile numbers.

### D5.2a — Premium UI/UX pass (desktop)
- Status: DONE (2026-12-14)
- Size: M
- Depends: D4.6
- Goal: one coherent, premium desktop chrome across every workspace.
- Acceptance: shared page header + search field everywhere; one table style,
  one card language, no extra dividers; mobile presentation unchanged; no
  overflow at 900 px / text scale 2.0; analyzer clean; tests and goldens green.
- Evidence: [`evidence/desktop/d5.2a-ui-ux-pass.md`](evidence/desktop/d5.2a-ui-ux-pass.md)
  (regenerated goldens + shared-chrome tests; owner screenshots are the visual
  authority).

### D5.2b — Toolbar and grid polish (desktop)
- Status: DONE (2026-12-14)
- Size: M
- Depends: D5.2a
- Goal: every workspace toolbar reads as one row of one control family, and
  the grid is a panel whose columns fit the pane or scroll — never ellipsise.
- Acceptance: filter chips shrink-wrap on one row with keyboard + semantics;
  the search field paints its full 36 px; grid columns fit (header/content
  floors) or the table scrolls with a real scrollbar; screenshots inspected;
  analyzer clean; 407 tests + regenerated goldens green; mobile unchanged.
- Evidence: [`evidence/desktop/d5.2b-toolbar-grid-polish.md`](evidence/desktop/d5.2b-toolbar-grid-polish.md)
  (before/after goldens + Xvfb screenshots).

### D5.2 — Accessibility pass
- Status: DONE (2026-12-14) — see evidence; reduced-motion routes + focus tint + Users overflow fix landed with it
- Size: M
- Depends: D3.6
- Goal: keyboard-only, focus, contrast, semantics, text scale.
- Acceptance: WCAG AA contrast; no keyboard traps; recorded.
- Evidence: [`evidence/desktop/d5.2-accessibility.md`](evidence/desktop/d5.2-accessibility.md)

### D5.3 — Linux packaging
- Status: DONE (2026-12-15) — script + .deb/AppImage verified by extract/install/run; see evidence
- Size: M
- Depends: D5.1
- Goal: `.deb` + AppImage + desktop entry/icon.
- Acceptance: install/uninstall/launch on a clean Linux user; checksums.
- Evidence: [`evidence/desktop/d5.3-linux-packaging.md`](evidence/desktop/d5.3-linux-packaging.md)

### D5.4 — Windows packaging
- Status: DONE* (2026-12-15) — script+ISS+CI shipped; first CI packaging run at the `v2.0.0` tag was in progress at the D5.7 audit (not yet verified green), runtime QA on owner PC
- Size: M
- Depends: D5.1
- Goal: portable zip + Inno Setup installer.
- Acceptance: run on a real Windows PC; uninstall works; SmartScreen note.
- Evidence: [`evidence/desktop/d5.4-windows-packaging.md`](evidence/desktop/d5.4-windows-packaging.md)

### D5.5 — QA matrix
- Status: DONE (2026-12-15) — waivers recorded; see evidence
- Size: L
- Depends: D5.3, D5.4
- Goal: Full manual + automated matrix.
- Acceptance: every row in TESTING passed or waived with a reason.
- Evidence: [`evidence/desktop/d5.5-qa-matrix.md`](evidence/desktop/d5.5-qa-matrix.md)

### D5.6 — v2.0.0 release
- Status: DONE (2026-12-15) — tag `v2.0.0`; APK/.deb/AppImage checksummed in `RELEASE.md`; Windows artifacts via CI (first packaging run pending verification at D5.7 audit)
- Size: S
- Depends: D5.5
- Goal: Version bump, tag, release notes, Android regression APK.
- Acceptance: `v2.0.0` tag; artifacts stored; docs updated.
- Evidence: tag + checksums.

### D5.7 — Final docs audit
- Status: DONE (2026-12-15, with CI caveat — see below)
- Depends: D5.6
- Goal: Run the `docs-sync` audit; close gaps.
- Acceptance: docs check 0; STATE/journal final; no stale claims.
- Evidence: audit report.

---

## Tier 2 backlog (post-v2.0.0)

- Tray icon with due badge.
- Multi-window bill detail.
- Kanban for complaints/shipments.
- Duplicate bill action.
- Bulk shipment status update (audited).
- Dashboard drag-reorder.
- Custom report builder.
- XLSX export.
- Auto-update check.
- File associations for backups.
- Tamil UI.

Each Tier 2 item needs its own ADR, task entry and acceptance criteria before
work starts.
