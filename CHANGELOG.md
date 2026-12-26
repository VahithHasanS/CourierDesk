# Changelog

All notable changes to CourierDesk are recorded here. Format follows Keep a Changelog, and the project uses semantic versioning.

## [Unreleased]

### Changed — Desktop UI upgrade Phase 1: dark rail (2026-12-26)

- The desktop rail is now always dark, derived from the active palette (deep green with the Emerald palette, matching the owner-approved concept images), with a bright selected pill. Light/dark/AMOLED content theming is unchanged; mobile is untouched. Per-screen restyling follows in later phases. No data, schema or sync change.


### Added — Client batch (2026-12-26, ADR-040)

- WhatsApp acknowledgement rewritten: "Hello Sir/Madam, <name>", bold editable business-profile branding, From name+city → To name+city, Status, Tracking ID and thank-you; bill number and amount removed. The same plain-text message is available over SMS for numbers without WhatsApp, and phone numbers open the dialler in small bills and customer profiles.
- Business text is entered and saved in capitals; existing records display in capitals on screen and in PDFs without rewriting stored data. The default business name is "The Professional Courier PC-4 Namakkal Trichy Road" (legacy "PC-4 Courier Desk" prefs upgrade automatically).
- Invoices: Today (daily) preset plus Custom range; every customer is selectable, including customers with no bills yet (bills match by customer id or sender name); invoice issue is also reachable from the customer profile. Applies to small and bulk bills.
- Customers can be added, edited share the same form, and deleted with an explicit choice: customer only (bills and history kept) or customer plus all linked bills.
- Reports gain a Custom date range alongside Today/Week/Month/Year on mobile and desktop.


### Changed — Standalone desktop redesign: ledger book (2026-12-26)

- Desktop is now a standalone ledger-book experience alongside mobile (which is unchanged): serif printed headings (bundled Liberation Serif), desk/sheet/rule surfaces, ruled index rail, ledger registers, folio detail sheets for bills/customers/complaints/invoices/remittances, Dashboard masthead sheet, and composer/settings presented as ledger sheets over the same validated logic.
- No schema, sync, provider or data changes; desktop files only.

### Changed — Desktop UI upgrade Phases 2–4: shared components + per-screen restyle (2026-12-26)

- KPI-card variant of the desktop stats strip (Customers, Money tabs) and a highlighted "Open" cell on Complaints.
- Tracking-stage stepper on the desktop bill Overview; deep-gradient hero header on the desktop customer pane; details + timeline cards on desktop complaint detail; New bill / New bulk bill actions on the desktop Dashboard hero.
- Shipments/Settings/composer inherit the new rail and tokens. Mobile unchanged; no schema, sync or provider changes. Invented concept items (pagination, bank/payout, assign agent, payment links, taxes, QR) were not adopted.

### Changed — Post-release UI and sync follow-ups (2026-12-15)

- Bill detail (mobile small/bulk and desktop Overview) reordered: the three summary containers first, then payments, details, tracking id, tracking timeline, actions and activity (small); documents → payments → details → actions → activity (bulk).
- The mobile bill detail now names the customer at the top, and the details card gains the booking date (plus the bulk type and CASH/CREDIT account).
- Desktop data grids are flat panels: the shadow is gone and the table is inset with padding from the pane edges.
- AWB is hidden everywhere in the UI and PDFs (the field stays in the data model and backups); tracking IDs are unchanged.
- Sync self-heals: queued uploads are rebased on the pulled server version before pushing, conflicts are auto-resolved instead of waiting in the inbox, and a rejected op is repaired from the current local row (or dropped) instead of blocking the queue. Fixes the `(id: Required; periodStart: Required; periodEnd: Required)` stuck upload.

## [2.0.0] — 2026-12-15

### Changed — Desktop premium UI pass (D5.2a)

- One page chrome on every desktop destination: a shared `DesktopWorkspaceHeader` (large title, one muted summary line, right-aligned actions, optional toolbar, bottom hairline) and a shared `DesktopSearchField` (sunken surface, leading glyph, clear button only with text, theme focus ring). Bills, Customers, Complaints, Shipments, Reports and Money now compose both instead of carrying per-screen headers; the extra dividers are gone.
- Refined desktop theme layer: panel surface/border/shadow tokens, calmer table header and row dividers, a 3 px selected-row accent, primary tint on the focused row, boxed empty states, and shared card/dialog/menu/tooltip/snackbar/tab styling.
- Shell chrome: gradient rail surface with a hairline border and calmer selected pill, elevated top bar, and a quiet pill for the current breadcrumb.
- Dashboard gets the single approved gradient hero ("Branch overview") plus icon-chip KPI tiles with tabular figures; Reports uses the same KPI/breakdown card language; Settings has a restyled side navigation.
- Command palette, bill composer sheet (radius/border/shadow) and bill detail tabs share the same elevation and control metrics.

### Changed — Mobile Bills full-screen scroll

- The mobile Bills pane (small and bulk) now scrolls as one surface: title, stats, search, tabs and filters scroll away together and the bill list gets the full screen height instead of a small fixed viewport. Layout, order and design are otherwise unchanged.

### Changed — QA matrix recorded (D5.5)

- The full 459-test suite plus device/packaging evidence is recorded row-by-row in `docs/evidence/desktop/d5.5-qa-matrix.md`, with explicit waivers (Windows runtime QA, office-printer output, physical tablet, live screen-reader pass, Phase-4 phone re-check pending USB). The desktop responsive matrix now includes 2560×1440.

### Added — Windows packages (D5.4)

- `tool/build_windows_packages.ps1` produces the portable zip and compiles the Inno Setup installer (per-user install, shortcuts, uninstaller) from `tool/windows/courierdesk.iss`; CI's windows job is configured to build and upload both (the first packaging run at the `v2.0.0` tag was still in progress at the D5.7 audit — installer compilation is **not yet verified**). The Windows executable icon is the new parcel mark. Install/launch QA runs on the owner's Windows PC.

### Added — Linux packages (D5.3)

- `tool/build_linux_packages.sh` produces an installable `.deb` (bundle under `/opt/courierdesk`, desktop entry, hicolor icons, minimal Depends) and a portable AppImage. CourierDesk also gets a real icon at last — a parcel mark on brand green (`assets/icons/icon-1024.png`) — replacing the stock Flutter logo in the Linux packages and the Android launcher icons.

### Changed — Accessibility pass (D5.2)

- Desktop focus is more visible (tinted M3 focus overlay alongside the custom focus rings), the composer sheet and command palette now honour reduced-motion (no slide/scale when animations are disabled), and a 320px/200% audit bug in Users & access (role pills overflowing) is fixed. Contrast (all palettes, AA), keyboard map, semantics summaries and text-scale overflow suites are green across the new screens.

### Added — Roles & login (Phase 4 complete)

- Branch accounts now have roles. The owner (admin) manages logins from a new Users & access screen (mobile Cloud sync and desktop Settings): create/disable staff accounts and reset passwords directly. Staff sign in normally but cannot open user management and see Business profile + commission read-only. Forgot password works without email: request a code, the admin approves it in Users & access and hands over the 6-digit code (15 minutes, one use), then set a new password in-app. Server-enforced throughout (migrations 0004+0005 already live).

### Added — Complaint Tracking ID

- Complaints now carry the small-bill Tracking ID: a field in the complaint sheet (manual entry), auto-filled when raising a complaint from a bill, shown in the desktop grid/detail and the mobile list subtitle. Schema v8 + server migration 0004; older backups restore with no tracking ID.

### Added — Mobile Remittance & Invoices, complaint upgrades (Phase 3 complete)

- Phone Money gains a Remit segment with the same period preview/create/print flow, and Bills gains an Invoices segment (customer picker, period presets, preview, issue, detail sheet with Print/Share PDF/Delete).
- The complaint sheet now autocompletes the customer from the customer book while typing, and bills can raise a complaint in one tap — mobile bill details (small and bulk) and the desktop detail pane prefill customer, bill number and a route/account/tracking/AWB seed. Phase 3 (Remittance + Invoices + Complaint upgrades) is complete across schema, sync, server and both platforms.

### Added — Desktop Remittance & Invoices screens (Phase 3)

- Two new desktop destinations (rail grows to ten; Ctrl+9 / Ctrl+0). Remittance previews a day/week/month/custom period live (booked, commission, payable, excluded pending) and saves it as a frozen statement you can print or delete. Invoices pick a customer and period, preview priced bills, then issue an auto-numbered invoice (INV-<year>-<seq>) with frozen lines, printable as an A5 PDF. Mobile tabs and complaint upgrades follow next.

### Added — Remittance & invoice foundations (Phase 3, schema v7)

- New stored records land below the UI: remittance statements and customer invoices (Drift schema v7, backup format v5, two new sync entities with server migration 0003). Both snapshot their figures at creation — amount-pending bills are excluded and counted, invoice lines freeze at issue — and sync between phone and desktop like bills. Screens, PDFs and the production server deploy follow in the next slice.

### Changed — Desktop Dashboard upgrade (Phase 2 complete)

- The Dashboard shows the commission banner when no branch rate is set (with a Set up now action), month-over-month deltas on the Collected and Commission tiles, and a real Recent activity feed merging bookings, payments, complaints and expenses newest-first — hideable from Customise like the other sections. This completes the Phase 2 per-screen analytics pass (Bills, Customers, Money, Reports, Shipments, Complaints, Dashboard).

### Changed — Desktop Complaints insights (Phase 2)

- Complaints gains a totals strip (Total, Open, Follow-up due, High priority, Logged this month), follow-up cells that read `Today` or `Overdue Nd` in the danger colour while a complaint is unresolved, and a Description column so rows are readable without opening the detail. The status chips and search remain in the same single toolbar row.

### Changed — Desktop Shipments funnel (Phase 2)

- Shipments gains a movement strip (Moving, Out for delivery, Delivered, Oldest waiting, Stuck 7d+), a By-stage funnel panel with share bars, and an Age column in the tracking grid flagging still-moving parcels older than seven days. On short windows or very large text the funnel panel steps aside so the grid keeps its share of the height; the strip remains.

### Changed — Desktop Reports visuals (Phase 2)

- Reports gains the mobile visual set from the same Insights helpers: a Daily bookings bar chart (7/14/12-day mapping by period), a Dues aging panel as of the period end, share bars with booking counts on every breakdown slice, and a Top owing customers card whose rows open the customer. The breakdown strip is now a responsive card grid instead of a horizontally scrolling fixed-height row; drill-down taps behave exactly as before.

### Changed — Desktop Money analytics (Phase 2)

- Every Money tab gains mobile-parity analytics from the same metrics providers: Dues shows a totals strip with an aging-bucket cell per non-zero band (0–15 / 16–30 / 31–60 / 60+ days); Payments shows collected, this-month and collection-rate figures plus a "Collected by method" share-bar breakdown; Expenses shows this-month and top-category figures plus a "Spent by category" breakdown; Settlement leads with this week's payable, commission, booked value and amount-pending count (blank payable/commission until a rate is set). The old single-line toolbar summaries that truncated method and category amounts are replaced by these panels.

### Changed — Desktop Customers booked-in filter and totals (Phase 2)

- Customers toolbar gains a booked-in date filter (All dates / This month / Last 30 days / Custom range) that keeps customers with at least one booking in the window, alongside the existing search, account and only-dues filters in the same single row.
- A divided stats strip above the grid shows Customers, With dues, Credit accounts, Bookings, Outstanding and Average due for the current account/dues/date filter; typing in search narrows the grid only. The header summary remains whole-book.

### Added — Desktop Bills totals strip (Phase 2)

- The desktop Bills screen gains a divided totals strip above the grid — Bills, Bookings, Gross, Collected, Due — using the same scope and rules as the phone (kind + date + booked-by; amount-pending bills never inflate gross/due). The bulk tab adds a Documents-done cell (completed of total), and amount-pending bills get their own cell when present. Searching or filtering payments narrows the grid only, never the strip.

### Changed — Desktop toolbar and grid polish (D5.2b)

- Filter chips on Customers, Complaints, Reports and Shipments now use one shared `DesktopFilterChip`: it shrink-wraps to its label (the old `Container(alignment:)` inside a `Wrap` expanded to full run width and stacked the filters into full-width bars), stands 36 px tall like every other control, activates with Tab/Enter/Space, and announces its label once to screen readers. Selection is also carried by weight and border width, not colour alone.
- The desktop search field paints its decorator across the full 36 px box, so it matches the chips and buttons beside it on Bills, Customers, Money, Reports, Shipments and Complaints instead of reading as a small strip.
- The data grid is a real panel (surface, radius, hairline, soft shadow, clipped) with overlay scrollbars, and its columns now fit the pane: header and per-column content floors decide the widths, the columns scale up to fill the space when the floors fit, and the table scrolls horizontally otherwise — column headers are never ellipsised. The horizontal scrollbar appears only when the table can actually pan.
- Pane defaults and content floors tuned on Customers, Complaints, Bills, Shipments and Money so real values (bill numbers, routes, AWBs, phone numbers, status pills) render in full at 1440×900 and 1600×1000; empty customer cells show `—` everywhere.
- Golden tests load the MaterialIcons font from the Flutter SDK cache, so the goldens show real icons instead of boxes; all five desktop goldens were regenerated deliberately.
- 3 new tests cover the shared header/search contract; the desktop goldens were regenerated deliberately after the pass. Mobile presentation is unchanged.

### Changed — Sync failures read as their real cause

- New shared classifier `lib/core/sync/sync_errors.dart`: hosting-provider
  cooldown (409 `machine_cooldown`), offline, expired session and other HTTP
  statuses each get their own wording instead of one generic message.
- The sync engine now waits out a cooldown until the provider's
  `retryAfterSeconds` (automatic attempts pause; manual **Sync now** always
  runs) and records a `sync_cooldown` event, so the 2-minute timer stops
  hammering a paused box.
- Mobile Cloud sync sign-in no longer reports a hosting pause as
  "please check the server address and try again".
- Tests: `test/core/sync_errors_test.dart` (7) + a cooldown behaviour test in
  the sync engine suite.

### Fixed — Sync server upsert with client-managed timestamps

- The push endpoint now strips server-managed `updated_at`/`deleted_at` from the client field list before building the upsert. Bulk documents send `updatedAt`, which previously produced the column twice and PostgreSQL rejected the whole statement; queued bulk documents now push cleanly.
- Verified against the live instabox deployment (`/healthz` OK, desktop outbox drained 37 → 0).

### Added — Desktop edition foundation (v2.0.0 foundation slice)

- Linux and Windows desktop editions from the same Flutter codebase, Drift database and sync engine. Desktop gets a separate shell and router so the shipped Android navigation cannot regress.
- Handover documentation set: `DESKTOP.md` (spec), `DESKTOP_TASKS.md` (executable D0–D5 board with acceptance and evidence), `AGENT_PLAYBOOK.md` (working method for any model), `BUILD.md` (toolchains), `DESIGN_SYSTEM_DESKTOP.md` (tokens/components), evidence template and index.
- Developer tooling: `tool/versions.env`, `tool/check_env.sh`, `tool/verify.sh` (format + analyze + tests + docs) and `tool/desktop_check.sh` (adds Linux build and a headless Xvfb smoke run).
- CI (`.github/workflows/ci.yml`): gate job, Linux release build + tarball, Windows release compile, Android debug build.
- `pubspec.lock` is now committed for reproducible builds.
- `tool/docs_check.sh` now requires the desktop docs, checks the task board, and skips `node_modules`/`dist` when validating links (fixing the pino README false failure).
- Verified on Linux: the unchanged Android app builds and launches as a desktop window (Impeller on Mesa); `flutter analyze` clean; 134/134 tests pass; docs check 0 warnings. Windows is not verified yet (no Windows host; CI compiles only).
- CI fixes after the first run: `PUB_CACHE` is no longer placed inside the workspace (it made the docs link scan read package sources), `tool/docs_check.sh` skips `.pub-cache` and reports link failures through its own summary, and the Windows job installs `unzip` before `subosito/flutter-action`.

### Added — Desktop D1.1: platform capability ports

- `lib/core/platform/`: `AppPlatform` capability flags for Android, iOS, Linux, Windows, macOS, web and unknown (no `dart:io`), a pure `WindowBounds` model with safe clamping and tolerant persistence, and ports for window control, sharing, save dialogs/folder reveal, notifications, secure storage and app lock, wired through Riverpod providers.
- Platform limits verified against the resolved packages instead of assumed: Linux cannot attach files to a share sheet (`share_plus` throws) and cannot schedule notifications (`flutter_local_notifications_linux` has no scheduling API), so those two are explicit capabilities with in-app fallbacks.
- 41 new unit tests (175 total) covering the capability matrix, window clamping, and every port's behaviour when a plugin or keyring is missing.

### Added — Desktop D1.2: window management

- `window_manager` pinned to 0.5.2 plus `screen_retriever`; `window_service_io.dart` (real service), `window_service_stub.dart` (web) and `window_service_factory.dart` (conditional export) so the `dart:io` import chain never reaches a browser build. `WindowService.restore` gained an optional `screen` and a new `observeGeometry`, so geometry is saved when the user moves/resizes (400 ms debounce) instead of being polled.
- `main.dart` restores remembered geometry before the first frame (default 1280×800 centred, floor 900×600), persists geometry changes and overrides `windowServiceProvider`; bounds are stored as JSON under the `desktop.window_bounds` preference and clamped into the visible monitor on restore.
- Min-size hint is applied after `show()` (GDK drops pre-realise geometry hints) — proved with `xprop`.
- Desktop-only "Window and layout" reset hook on the More screen (hidden on phones); unit and widget tests added.
- Measured on Xvfb (real Linux build): first run `1280x800+160+100`; user move to `1100x700+120+90` saved and restored on relaunch; oversized saved bounds clamped to `1600x1000+1480+880`; reset to centred `1280x800`. Windows runtime still not verified (compile only).
- 11 new tests (186 total).

### Added — Desktop D1.3: desktop shell and command palette

- Desktop shell (`lib/app/shell/desktop/`): grouped left rail (eight destinations in four groups, extended at ≥1400 px and text scale ≤1.3, icon-only below with tooltips and badges), top command bar (breadcrumbs, global search trigger, sync chip, notification and theme menus, account menu), and a platform check in the router that keeps the Android `AdaptiveShell` untouched.
- `DesktopSizes` design tokens (top bar, rail, list pane, aside, content max, palette width, grid rows) added without changing the mobile tokens.
- Command palette (`lib/core/command_palette/`) with grouped results, keyboard navigation (`Ctrl+K`, arrows, Enter, Esc), empty state and footer hints. A simple prefix/substring filter for now; the fuzzy matcher and record index arrive in D1.6.
- 23 new tests (209 total): shell selection per platform, rail modes, branch switching, breadcrumbs, theme menu, palette keyboard paths, and the 900–1920 px overflow matrix including 900 px at text scale 2.0.

### Added — Desktop D1.4: desktop router

- `lib/app/router_desktop.dart` (ADR-026): the desktop shell now hosts eight real branches (Home, Bills, Customers, Money, Reports, Shipments, Complaints, Settings) plus every pushed route the app uses (`/bills/new`, `/bills/:billId`, `/customers/:customerId`, `/more/*`), so deep links and in-screen pushes keep working on Linux and Windows.
- `routerProvider` selects the desktop router on desktop platforms and otherwise the mobile router, whose routes were not changed (`buildMobileRouter`).
- `BillsScreen` gained an additive `initialView` parameter so the Shipments destination opens the Shipments segment; mobile keeps the default.
- The shell now routes a location that names a destination to its branch and pushes anything deeper (breadcrumbs, account menu), so no control opens a second copy of the shell.
- 4 new tests (213 total): every destination opens its screen, Shipments opens its segment, deep links resolve without throwing, and the bulk composer kind is preserved.

### Added — Desktop D1.5: master–detail scaffold

- `MasterDetailScaffold` (`lib/core/widgets/desktop/`): one pane below 1000 px, list + detail above it and an optional aside at ultra width. The splitter resizes by mouse drag or keyboard (arrows, Shift/Ctrl for larger steps, Home/End, double-click reset) and is clamped so neither pane becomes unusable.
- `UiPreferences` (`lib/core/preferences/`): layout-only preferences stored per screen (`desktop.split.<screen>`), ignoring corrupt values and kept separate from business data.
- Bills and Customers now use the scaffold instead of hard-coded pane widths, and their “wide” decision uses the pane width (shell rail excluded) so the selection and the visible panes always agree. Closing the detail returns focus to the list.
- 19 new tests (232 total): layout modes, drag/keyboard/persistence/clamping, focus handling, layout preferences, and an integration check that both screens render the scaffold.

### Added — Desktop D1.6: command palette index

- Fuzzy matcher (`lib/core/command_palette/matcher.dart`): exact > prefix > word boundary > substring > subsequence, scored across a command's label, subtitle and hidden keywords (phone number, tracking id, AWB, route). Group order is preserved and the best match leads each group.
- Command index: the palette now finds the eight desktop destinations, bills, customers, complaints and expenses (newest first, capped per group) and runs actions (new bill, new bulk bill, cloud sync, toggle theme). It reads the app's existing providers only — no network and no second copy of the data.
- Recent commands are remembered in `UiPreferences` and shown first when the palette opens empty.
- 18 new tests (250 total) for the ranking bands, keyword hits, group ordering, recents, index coverage and identifier-first results.

### Added — Desktop D1.7: shortcuts and help

- One shortcut registry (`lib/app/shell/desktop/shortcuts.dart`) feeds both the key bindings and the `Ctrl+/` help sheet, so the help can never advertise a key that is not wired. A conflict test fails the build if two actions ever share an activator.
- Bindings: `Ctrl 1`–`Ctrl 8` for the eight destinations, `Ctrl K` search, `Ctrl /` help, `Ctrl N` new bill, `Ctrl Shift N` new bulk bill, `Ctrl P` print the selected bill, `Ctrl E` edit it, `Delete` delete it (with confirmation) and `Ctrl R` sync now.
- Text-field safety: Delete is disabled while a text field has focus (it keeps deleting characters there); search and help stay available while typing.
- `confirmDeleteBill` gained a `popOnSuccess` flag so the desktop shell can reuse it without popping the shell.
- 14 new tests (264 total): registry integrity and hints, help open/close, destination digits, composer, Delete without a selection, and Delete ignored while typing.

### Added — Desktop D1.8: desktop theme and density

- Desktop theme layer (`lib/app/theme/desktop_theme.dart`): a `DesktopTheme` extension with hover/pressed/selected surfaces, the focus-ring colour, table header and row divider colours, 36/44 px grid rows, 32/36 px controls, a dense 28/22/18/15/13/11 type scale and tabular figures, plus desktop component themes for scrollbars, tooltips, menus, dialogs, data tables, dividers, text selection and list tiles.
- Applied only on desktop platforms, on top of the shared palette builder; the mobile theme is unchanged.
- Contrast is now checked automatically for all 21 palette × light/dark × AMOLED combinations (WCAG AA; worst body text 6.43:1, worst UI 4.23:1), so a new palette cannot ship unreadable.
- 3 new tests (267 total).

### Added — Desktop D1.9: shell goldens and mobile regression

- Golden tests for the desktop shell at 1024×700, 1280×800 and 1440×900, rendered with the real bundled fonts and a deterministic content fixture (dashboard data depends on the date and would not be stable).
- Full regression pass: 270/270 tests (including the unchanged mobile widget, overflow, DAO and sync suites) and a locally built Android debug APK; the mobile shell files are byte-identical to `main`.

### Desktop D1 complete

- D1 (desktop shell foundation) closed: platform ports, remembered window, eight-destination shell, desktop router, master–detail scaffold, command palette, shortcut registry + help, desktop theme and shell goldens. `tool/verify.sh` (270 tests, docs clean) and `tool/desktop_check.sh` (Linux debug build + headless smoke) both pass. Evidence: `docs/evidence/desktop/`.

### Added — Desktop D2.1: desktop data grid

- `DesktopDataGrid` (`lib/core/widgets/desktop/data_grid/`) on top of `two_dimensional_scrollables` (ADR-028): virtualised rows and columns, sticky header, pinned first column, sortable/resizable/reorderable/hideable columns, caller-owned selection, keyboard navigation (↑/↓/Home/End/Enter/Space), hover row actions, a right-click context menu and skeleton/empty/error states.
- Column widths, order, hidden columns and sort persist per grid in `UiPreferences` (`desktop.grid.<key>`), with corrupt values falling back to defaults.
- Immediate single-click selection: double click is detected by click timing instead of `onDoubleTap`, which would delay every click by the double-tap timeout.
- 20 new tests (290 total), including a virtualisation measurement: 186 cells built on the first frame of 10 000 rows × 6 columns.

### Added — Desktop D2.2: Bills workspace

- `BillsDesktopWorkspace` (`lib/features/desktop/bills/`): Small/Bulk tabs, search, date/source/payment/bulk filters, a live summary (`N shown · ₹ booked · ₹ due · N amount pending`) and the desktop data grid with bill no, date, customer, route, account, documents (bulk progress), amount, paid, due, status, tracking ID, AWB and source.
- Row hover actions and a context menu for print, WhatsApp (small bills with a usable number), edit and delete (with confirmation); the existing bill detail sits beside the list in the master–detail pane.
- Amount-pending bills are excluded from the totals and counted separately, matching the mobile rules.
- The desktop Bills branch hosts the workspace; the mobile Bills screen is unchanged.
- 8 new tests (298 total).

### Added — Desktop D2.3: saved views

- Saved views for the desktop Bills workspace: a view stores the search text, date preset (with custom range), source, payment/bulk filter, the Small/Bulk tab and a snapshot of the grid layout (column order, widths, hidden columns and sort), and applying it restores all of them.
- Views are managed from the Bills toolbar (apply, save current, rename, delete) and persisted locally in `UiPreferences`; they are explicitly **not** synced to the cloud.
- 8 new tests (306 total).

### Added — Desktop D2.4: batch actions

- Batch bar for the desktop Bills workspace (multi-selection with Ctrl/Cmd+click or Space): print the selection as one A5 statement, export exactly the selection as CSV through the native save dialog, WhatsApp eligible customers with a summary before anything opens, copy the bill numbers, clear, and delete with a count confirmation.
- No bulk money edits exist: payments stay on the ledger, one bill at a time.
- 5 new tests (311 total).

### Added — Desktop D2.5: tabbed bill detail pane

- The bill detail sections (`BillStatusBanner`, `BillMoneySection`, `BillRouteSection`, `BillTrackingSection`, `BillPaymentsSection`, `BillActivitySection`, `BillMetaSection`) are now reusable widgets composed identically by the mobile detail, so a rule or layout fix reaches both platforms.
- New desktop `BillDetailPane`: sticky header with the bill identity and actions (record payment / set amount, print, share PDF, WhatsApp, edit, delete) plus Overview, Payments, Documents and Activity tabs, hosted in the Bills workspace.
- 1 net new test (312 total).

### Added — Desktop D2.6: composer sheet

- Right-side composer sheet for desktop bill entry (560–760 px, full height, slide + fade over a dismissible barrier), opened by New bill, New bulk bill and Edit in the Bills workspace.
- Keyboard-first composer mode: `Ctrl+Enter` saves, `Ctrl+Shift+Enter` saves and starts the next bill, a dirty close asks before discarding, and per-kind drafts autosave and are offered for restore on the next open.
- Mobile keeps the full-screen composer presentation unchanged; the sheet mode is opt-in.
- 5 new tests (317 total).

### Added — Desktop D2.7: shipments workspace

- Desktop Shipments workspace (`lib/features/desktop/shipments/`): small bills only, stage chips with counts for every shipment status, search over bill number, customer, city, AWB, tracking id and phone, a tracking grid (AWB, tracking id, status pill) with update/edit actions, and the bill detail beside it.
- Status updates reuse the tracking sheet and the ledger controller, so the bill and its activity trail update together; the desktop router's Shipments branch hosts the workspace while mobile keeps its Bills segment.
- 6 new tests (323 total), including the audit row check against a real in-memory database.

### Added — Desktop D2.8: D2 tests, goldens and performance

- 10 000-bill performance test: the Bills filter (now a pure `filterDesktopBills`) runs in a **8.09 ms** median, well under the 100 ms budget; the workspace mounts in ~20 ms and scrolls in ~40 ms while the grid builds only 186 cells on the first frame.
- Bills workspace golden at 1440×900 (real fonts, fixture bills) to catch layout regressions.
- 4 new tests (327 total).

### Desktop D2 complete

- D2 (Bills desktop) closed: desktop data grid, Bills workspace, saved views, batch actions, tabbed bill detail, composer sheet, shipments workspace, plus performance tests and a Bills workspace golden. `tool/verify.sh` (327 tests, docs clean) and `tool/desktop_check.sh` (Linux debug build + headless smoke) both pass. Evidence: `docs/evidence/desktop/`.

### Added — Desktop D3.1: customers workspace

- Desktop Customers workspace (`lib/features/desktop/customers/`): customers with dues summary, search over name/phone/city, account and "only dues" filters, New customer, a sortable customers grid (bookings, outstanding, last booking) with WhatsApp/copy-phone actions, and the existing customer analytics detail beside it.
- Compact widths (< 1000 px) in the Bills, Customers and Shipments workspaces now open the detail page when a row is selected, matching mobile instead of doing nothing.
- 6 new tests (333 total).

### Added — Desktop D3.2: complaints workspace

- Desktop Complaints workspace (`lib/features/desktop/complaints/`): summary, search, status chips with counts, a sortable complaint grid (date, customer, category, priority, status, follow-up, bill) and a detail with the mobile follow-up transitions (start, reopen, resolve); below 1000 px the detail opens in a dialog.
- Complaint changes re-plan local reminders through a scheduler extracted from `main.dart` (`rescheduleReminders`), so follow-up dates participate in the reminder plan.
- Shared `StatusPill.priority`/`StatusPill.complaint` constructors and a fix for the complaint sheet's controller lifecycle (disposed during its exit animation).
- 6 new tests (339 total).

### Added — Desktop D3.3: money workspace

- Desktop Money workspace (`lib/features/desktop/money/`) with Dues (aging, total, A5 statement, record payment), Payments (ledger joined to bills, method split, CSV export), Expenses (category totals, add sheet) and Settlement (7-day and all-time booked / commission / remittance, using each bill's commission snapshot, with explicit amount-pending and missing-rate notes).
- The Money branch of the desktop router hosts it; mobile keeps its Money screen.
- 5 new tests (344 total).

### Added — Desktop D3.4: reports workspace

- Desktop Reports workspace (`lib/features/desktop/reports/`): period chips with a custom date range, six KPI cards from the shared `BusinessMetrics`, tappable Booked by / Account type / Payment method breakdowns that drill the bill table down, CSV export of exactly the visible rows through the save dialog, and an A4 report PDF through `BillPdf.buildReport`.
- Every number comes from the same `Insights` helpers as the mobile reports.
- 5 new tests (349 total).

### Added — Desktop D3.5: dashboard

- Desktop dashboard (`lib/features/desktop/dashboard/`): KPI strip from the shared business metrics with a month-over-month delta, a 14-day booked-value trend chart, a Needs-attention list (dues, open complaints, amount-pending bills), a Health card (sync state plus the offline-first note) and quick actions.
- Section visibility is customisable and persisted locally; it is never synced.
- 4 new tests (353 total).

### Desktop D3 complete

- D3 (Customers, Complaints, Money, Reports, Dashboard desktop workspaces) closed: Customers with analytics detail, Complaints with follow-up transitions and reminder re-planning, Money (dues, payments, expenses, settlement), Reports with drill-down and CSV/PDF export, Dashboard with persisted section visibility, plus a Customers workspace golden. `tool/verify.sh` (354 tests, docs clean) and `tool/desktop_check.sh` (Linux debug build + headless smoke) both pass. Evidence: `docs/evidence/desktop/`.

### Added — Desktop D4.1: settings workspace

- Desktop settings shell (`lib/features/desktop/settings/`) with eight categories: the six existing settings screens hosted unchanged (Appearance, Business profile, Cloud sync, Backup & import, Reminders, About) plus desktop-only Window & layout (reset window, reset every layout memory, open data folder) and Diagnostics (platform, paths, counts, sync state, copyable).
- The Settings branch of the desktop router hosts it; mobile keeps its More hub.
- 6 new tests (360 total).

### Added — Desktop D4.2: sync activity panel

- Settings → Sync activity on desktop: current sync state, pending uploads by entity, the conflict inbox with Keep mine / Use cloud, recent sync events and Sync now. Sign-in, password change and sign-out stay in Cloud sync.
- It reads the existing sync engine only; the protocol and server are unchanged.
- 2 new tests (362 total); the live desktop↔phone round-trip remains an owner QA step.

### Added — Desktop D4.3: automatic backups

- Shared backup service (`lib/core/backup/backup_service.dart`): payload building, writing, listing, retention pruning, tolerant parsing and applying; the mobile data screen now delegates to it instead of keeping its own copy of the rules.
- Automatic local backups on desktop: at startup and every 30 minutes while the app is open, a backup is written when the last one is 24 hours old, retention keeps the newest N automatic files (manual exports are never pruned), and the run time is recorded. Backups cannot run while the app is closed and the UI says so.
- Settings → Auto-backup: toggle, retention choice, Back up now, Restore from file, the backup file list with per-file restore, and a preview before anything is replaced.
- Drag-and-drop restore is blocked by a dependency conflict (`desktop_drop` needs `dbus` 0.7 or Flutter 3.47.7) and documented; restore works through the file picker.
- 9 new tests (371 total).

### Added — Desktop D4.4: in-app reminders and notification centre

- Linux desktop now fires due reminders itself while the app is open (the notification plugin has no scheduling API there): every 30 seconds the app re-plans and shows items that became due in the last 5 minutes, without repeating one in the same session or one older than the last recorded firing. Windows and Android keep native OS scheduling.
- The notification centre (bell) lists the planned reminders with their times, above the Reminders settings entry; quiet hours are honoured by the planner.
- 5 new unit tests (376 total).

### Added — Desktop D4.5: app lock

- PIN lock with a salted PBKDF2-HMAC-SHA256 hash in the platform's secure storage (120k iterations), constant-time comparison, and a persisted, capped exponential backoff after wrong attempts so a restart cannot skip it.
- The lock screen appears on the very first frame at launch and after the configured idle time; pointer and key input reset the idle timer. Settings → App lock sets, changes or removes the PIN and chooses the timeout.
- Windows adds Windows Hello through `local_auth_windows`; Linux is PIN only (no biometric implementation). The UI is explicit that the lock protects the screen, not the database file on disk.
- 13 new tests (389 total).

### Added — Cloud sync pilot (offline-first)

- Self-hosted backend (Fastify + PostgreSQL + Caddy) deployed on the owner's instabox VM; pilot ingress via the instabox published URL, with boot/keepalive/backup systemd timers and an external 25-minute watchdog.
- Sync engine: local writes queue in a Drift outbox (schema v4) and sync when online — batched idempotent push, cursor delta pull, server-derived money from the payments ledger, explicit conflict resolution (Keep mine / Use cloud), tombstone deletes and an epoch-based reset.
- Settings → Cloud sync: owner sign-in (closed signup, per-device rotating refresh tokens in secure storage), live status, manual Sync now, conflict inbox, change password, sign out. The app remains fully usable offline without an account.
- WhatsApp acknowledgement: every small bill can message its consignee on WhatsApp (booking + tracking status, delivery ack when delivered) when a mobile number exists; bulk bills message per completed document.
- Bill edit & delete (small and bulk, synced tombstones) and a synced per-bill activity history — created, edited (with diffs), payments, tracking and document events shown as a timeline on every bill.
- Sync analysis & indicators: pending-by-type breakdown, last-result counts/duration, recent sync activity history; status strips on Bills/Customers and colour-coded Home badge; periodic auto-sync while the app is open.

### Fixed (v1.1 hardening pass, 2026-12-13)

- Home screen now counts bulk documents as bookings everywhere "booked" is shown (Today hero, monthly tiles, Money month header, Reports captions) — a bulk bill of 87 documents reads "87 bookings", not "1".
- CREDIT small bills can now actually be saved as Amount pending (controller previously forced every small bill to known-amount).
- Bulk documents now load at startup (they previously vanished on restart), are included in backup v3 export/restore, and are cleared by typed RESET.
- Bills screen: Small/Bulk tabs share state with the shell FAB; Bulk filters (All / In progress / Completed / Amount pending) now filter; search matches Tracking IDs and completed bulk-document details; bulk tiles show completion progress; wide pane opens the bulk detail.
- Bills screen gained a proper summary statistics strip (Bills / Bookings / Gross / Collected / Due per tab) replacing the earlier plain-text attempt.
- Reports: real CSV and PDF exports (period bills, breakdowns, booking counts); donut breakdowns for Booked by, Account type and Payment methods (from the payments ledger); top destinations exclude bulk/pending rows.
- Business profile: address, phone and GSTIN are editable and printed on bills/PDFs; removed the stale Phase-1 placeholder. Money screen copy and weekly settlement no longer include amount-pending bills.

## [1.0.0] - 2026-12-11

First signed release for the PC-4 branch phone (sideload).

### Added

- Share backup file from Backup & import (system share sheet — WhatsApp, Drive, email). Found and fixed via live on-device QA, along with stale commission/backup copy from the pre-25% era.

- Payments ledger (schema v2) with derived payment status and per-bill commission snapshots; default commission 25%, editable in Settings.
- A5 portrait PDF bills/invoices (amount in words, payment history) and A5 dues/settlement statements — print or share.
- Local backup files (plain JSON, dated exports) with file-picker restore and CSV file import.
- Local notification engine: payment-due, follow-up, weekly-summary and backup reminders with quiet hours and persisted preferences.
- Real on-device Drift persistence across restarts (landed pre-1.0, P1).

### Changed

- Android: AGP 9.1.1, compileSdk 37, core-library desugaring; release builds are signed with the project keystore (debug fallback only when key.properties is absent).


### Added

- Local notification engine: dues (after 7 days), complaint follow-ups, Monday weekly summary and a Sunday backup nudge — with quiet hours, persisted preferences and in-app Android permission flow.

- Backup v2: dated plain local backup files including the payments ledger; restore from any chosen file with validation and preview; CSV import can pick a file instead of pasting.

- Project documentation system: agent contract, memory, requirements, UX, architecture, data model, business rules, testing, release, roadmap, decisions, questions and glossary.
- Flutter Android project scaffold (`courierdesk`, application id `com.courierdesk.pc4`).
- Documentation sync contract, OpenCode agents and `/resume`, `/sync-docs` commands.
- Documentation validation script.
- Phase 0 UI screens: Home, Bills, Customers, Money, Reports, Complaints, More hub, Appearance, Business profile, Reminders, Backup/data, About, Onboarding (3 pages).
- Adaptive shell: bottom navigation + centred FAB on phone (<600 dp), navigation rail on tablet (≥600 dp) with five destinations.
- Dynamic colour seed support in `ColorScheme.fromSeed` to avoid `material_ui` vs Flutter `ColorScheme` type clash.
- `FittedBox` + `FittedBox.scaleDown` throughout list tiles to prevent overflow at 320 px width and 200% text scale.
- Web support with release build and branding.

### Changed

- Payments are now an auditable ledger (schema v2): every payment is a row, bill paid totals/status derive from ledger sums, and each bill snapshots its commission rate (default 25%, editable in Settings). Existing data migrates automatically.

- Release-first v1.0 plan approved by owner: commission 25% editable/snapshotted, A5 portrait PDF documents with amount in words, plain local-file backup, phone now/tablet future (ADR-013..016). Baseline verified: analyze clean, 75/75 tests.

- Drift database implemented and wired: records now persist on-device across restarts (bills, customers, expenses, complaints); analysis is clean and persistence is covered by tests.

- Backup & import screen is functional on in-memory records: JSON export to app documents, restore with confirmation, CSV paste-import with preview, and a typed-`RESET` reset that clears all records.
- Seed/demo data removed: the app now starts empty (Home, Bills, Customers, Money, Reports, Complaints).
- Notifications: `POST_NOTIFICATIONS` permission declared and a button deep-links to Android per-app notification settings.

- Navigation: 5 primary branches on phone (Home, Bills, Customers, Money, More) replacing 8 rail destinations.
- Tablet rail: 5 destinations (Home, Bills, Customers, Money, More) with list/detail two-pane above 1024 dp.
- Theme controller: text scale clamped 0.85–1.4 at settings level, capped at 2.0 in app builder.
- `AppPaletteColors`: removed `onSurfaceVariant` usage; use `theme.colorScheme.onSurfaceVariant` instead.
- Bill composer: live balance display, duplicate warning, improved save sheet.
- Money screen: FittedBox scale-down for due/paid amounts; tabular MoneyText in metric tiles.
- Reports screen: FittedBox scale-down for percentage/value rows; aging buckets; top customers.
- StatusPill: `FittedBox` + `TextOverflow.ellipsis` on labels.
- Home KPI cards: `FittedBox` + `scaleDown` for money values; `Flexible` on labels.

### Fixed

- `flutter analyze`: all findings resolved — dynamic seed type clash, `expandedRail`→`extendedRail`, unused imports, `colors.onSurfaceVariant`→`theme.colorScheme.onSurfaceVariant`, dead `_call` AppBar action, validator brace issues.
- `flutter test`: all 71 tests pass (previously default counter test only).
- `flutter build apk --debug`: succeeds; web release also builds.
- Fixed `RenderFlex` overflows across dashboard, bills, money, reports, appearance, data, complaints screens at 320×568 at 2.0 text scale.
- Theme persistence via `SharedPreferences` now works reliably with proper mock setup.
- `SetupController.commissionRateBp` properly nullable; never invents a rate.
- `AppPreferences.commissionRateBp` read/write with remove-on-null support.
- `buildAppTheme` accepts `Color? dynamicSeed` parameter for dynamic colour.
- `LayoutBuilder` used for breakpoint-based navigation; `MediaQuery.sizeOf` for width checks.
- `AppSegmented` scrolls horizontally instead of overflowing at large text scales.
- `CupertinoIcons` and `MaterialIcons` tree-shaken successfully in web build.
- `dynamic_color` full-app tests safe; `DynamicColorBuilder` swallows `PlatformException`/null palette.
- Home/KPI cards use `FittedBox`/`scaleDown` to clamp money text width.
- Eliminated fixed-height forms; every page scrollable when content exceeds viewport.
- Text scale 2.0 + 320 px width: all screens pass overflow checks.
- Tablet (1024×1366 at 1.3 text scale): all screens pass overflow checks.
- Compact density keeps 320 px width clean.
- Consistent `TextOverflow.ellipsis` on all truncated labels.
- Android debug APK built and installable.
- Web release build with manifest and favicon.
