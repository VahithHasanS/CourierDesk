# CourierDesk Desktop Edition

Last updated: 2026-12-15 IST (D5.7 audit)
Status: **v2.0.0 shipped** (tag `v2.0.0`, 2026-12-15) — D5.7 final docs audit in progress; Windows runtime QA on the owner's PC still pending
Release: **v2.0.0** (Linux + Windows, same codebase as Android)

This document is the product, UX and technical specification for the desktop
edition. It is the source of truth for what desktop does and does **not** do.
For the executable task board see [`DESKTOP_TASKS.md`](DESKTOP_TASKS.md); for the
mandatory working method see [`AGENT_PLAYBOOK.md`](AGENT_PLAYBOOK.md).

## 1. Purpose

CourierDesk is already an offline-first Android operations cockpit. The desktop
edition brings the same data, the same ledger and the same cloud sync to a
keyboard-and-mouse workspace without forking the codebase or the business rules.

Desktop is not a stretched phone. It is a denser, faster, multi-pane workspace
for the jobs that are painful on a phone:

- Month-end review and reconciliation.
- Batch printing, exporting and WhatsApp acknowledgements.
- Searching across thousands of bills and customers.
- Editing and auditing with a full keyboard.
- Running the branch from a laptop or a shop PC while the phone stays the
  field device.

## 2. Platform support

| Platform | Status | Notes |
|---|---|---|
| Android phone/tablet | Shipped (v1.2.0; rebuilt as 2.0.0+6) | The existing mobile UI is not redesigned by the desktop work |
| Linux desktop | Shipped v2.0.0 | Primary development and QA platform on this machine; `.deb` + AppImage verified by extract/install/run |
| Windows desktop | Shipped v2.0.0 (unsigned) | Portable zip + Inno installer via CI packaging script (first run at tag in progress at D5.7 audit); runtime verification still needs the owner's Windows PC |
| Web (Chrome) | Development preview only | In-memory data; not a supported desktop target |
| macOS | Not targeted | The architecture allows it later; no QA commitment |

Supported Linux baseline: Ubuntu 24.04+ (verified on Ubuntu 26.04, GNOME
Wayland). Supported Windows baseline: Windows 10/11 x64.

## 3. Design principles

1. **Quiet precision.** Calm surfaces, strong hierarchy, no decorative noise.
   The data is the interface.
2. **Keyboard first, mouse friendly.** Every frequent action has a shortcut and
   every shortcut has a visible affordance.
3. **Density with breathing room.** Compact rows for tables, generous spacing
   around groups. Never cramped, never airy for the sake of it.
4. **One obvious next action per screen.** Same product rule as mobile.
5. **No dead ends.** Empty, loading, error, conflict and success states are
   designed, not accidental.
6. **Truthful UI.** Never imply background work that is not happening. Linux
   reminders only fire while the app is open; the UI says so.
7. **Money is never a side effect.** Batch actions cannot silently change money.
   The ledger remains the only authority for payments.
8. **Mobile parity is protected.** Desktop work must not regress Android. The
   mobile shell, routes and widgets stay intact behind tests.

## 4. Window and layout

### 4.1 Window

- Native title bar (no custom frameless chrome in v2.0.0).
- Minimum size **900 × 600**; default **1280 × 800**.
- Remember size, position and maximised state per machine.
- Clamp restored bounds to the current monitor so a disconnected monitor cannot
  hide the window.
- Reset layout action in Settings.
- Single window in v2.0.0. Multi-window is Tier 2.

### 4.2 Breakpoints

| Mode | Window width | Layout |
|---|---|---|
| Compact desktop | 900–999 | Icon rail + one pane; list/detail replaces on selection |
| Medium | 1000–1399 | Icon rail + list + detail split |
| Wide | 1400–1799 | Extended rail + list pane + detail pane |
| Ultra | ≥ 1800 | Wide layout; detail uses a main column + optional 320 px aside |

Mobile breakpoints (< 900) keep the existing Android layout. Desktop never uses
the bottom navigation bar.

### 4.3 Shell regions

```text
┌──────────────────────────────────────────────────────────────┐
│ Top command bar: breadcrumbs · global search · sync · bell · │
│ theme · account                                              │
├────────────┬───────────────────┬─────────────────────────────┤
│ Left rail  │ List pane         │ Detail pane                 │
│ (72/236)   │ (380–520, drag)   │ (fluid, max content width)  │
│            │                   │                             │
└────────────┴───────────────────┴─────────────────────────────┘
```

- **Rail**: brand, grouped destinations, sync indicator, settings, profile.
  Extended at ≥ 1400, icon-only below with tooltips.
- **List pane**: search, filter bar, saved-view selector, result count, grid/list
  toggle, column menu. Resizable; width persisted per screen.
- **Detail pane**: sticky header with title, status, primary actions; tabs;
  scrollable body; optional aside at ultra width.
- **Splitter**: draggable, keyboard adjustable, persisted, clamped to sane
  min/max values.
- **Content max width**: 1400 px for reading-heavy forms; tables may use the full
  pane width.

### 4.4 Responsive rules

- Use `LayoutBuilder`/`MediaQuery.sizeOf`, never fixed heights for text.
- Every pane scrolls independently; no whole-window scroll except onboarding.
- At text scale 2.0 the rail collapses, list pane widens, and detail tabs remain
  reachable without horizontal scrolling.
- Tables scroll horizontally inside their own pane; the page never overflows.
- No layout assumes a mouse-only or keyboard-only user.

## 5. Navigation

### 5.1 Destinations (desktop-first 10)

Rail order is `kDesktopDestinations` (`lib/app/shell/desktop/desktop_destination.dart`); shortcuts are `Ctrl+1..9`, `Ctrl+0` in this order. Invoices and Remittance were added in Phase 3 (rail grew 8 → 10).

| # | Destination | Purpose |
|---|---|---|
| 1 | Home | Dashboard, attention items, quick actions |
| 2 | Bills | Small + bulk bills, filters, batch actions |
| 3 | Invoices | Customer invoices: period preview, issue, print |
| 4 | Customers | Customer list, analytics, history |
| 5 | Money | Dues, payments, cash book, expenses |
| 6 | Remittance | Period remittance statements: preview, create, print, delete |
| 7 | Reports | Booked-by, account, payment, revenue, P&L, exports |
| 8 | Shipments | Small-bill tracking stages and updates |
| 9 | Complaints | Complaints, follow-ups, status |
| 10 | Settings | Appearance, business, sync, data, notifications, about |

Mobile keeps its existing five-destination shell. The desktop rail is additive.

### 5.2 Master–detail

- Selecting a row updates the detail pane **without leaving the list** on wide
  layouts.
- Deep links (`/bills/:id`, `/customers/:id`) select the row and open the pane.
- On compact desktop, selection pushes a full-height detail view with a back
  affordance.
- Closing the detail pane returns focus to the list, not to the top of the app.

### 5.3 Routing

- Desktop uses its own router/shell initially, reusing the same screens and
  providers. The mobile router's routes are untouched in v2.0.0 (the provider
  selects the desktop router by platform; the mobile router is
  `buildMobileRouter`).
- This isolation is deliberate: it protects Android while desktop routing
  matures. Unification is a post-v2.0.0 decision, not a D0–D5 requirement.
- Documented in [`DECISIONS.md`](DECISIONS.md) (ADR-026).

## 6. Screen catalogue

### 6.1 Home / Dashboard
- Hero KPI strip: today, this month, outstanding, commission.
- Revenue trend with previous-period comparison and hover tooltips.
- Attention list: overdue bills, complaints due, backup/sync health.
- Recent activity and quick actions (new bill, new bulk bill, record payment).
- Widget visibility configurable; layout persisted locally.
- No floating action button; quick actions live in the dashboard and top bar.

### 6.2 Bills
- Small/Bulk tabs remain.
- Grid columns: bill no, date, customer, route/to, account, kind, documents,
  amount, paid, due, status, tracking ID, AWB, source.
- Sort, filter, saved views, multi-select, batch print/export/WhatsApp/copy.
- Row hover actions: open, edit, print, WhatsApp, delete.
- Bulk bill rows show completed/total documents; opening expands document rows.
- Amount-pending bills are visibly distinct and excluded from gross/commission.

### 6.3 Bill detail pane
- Tabs: Overview, Payments, Documents (bulk), Activity.
- Sticky header: bill no, status pill, customer, amount, actions.
- Actions: record payment, print, share/save PDF, WhatsApp, edit, delete.
- Payment history and activity timeline read from the same ledger/activity data
  as mobile.
- Mobile detail must render identically to today; desktop composition is
  additive.

### 6.4 Bill composer
- Right-side sheet, 560–760 px, with grouped sections and a sticky totals
  footer (amount, commission, due, status preview).
- Keyboard: `Ctrl+Enter` save, `Ctrl+Shift+Enter` save & new, `Esc` close with
  dirty confirmation.
- Edit mode reuses the form; paid-now is read-only; bulk quantity floor is the
  completed document count.
- Draft autosave per bill kind; drafts are local only.
- Mobile keeps the full-screen composer presentation; the sheet is opt-in.

### 6.5 Customers
- Grid: name, phone, city, account type, bookings, outstanding, last booking.
- Detail tabs: Overview (analytics), Bookings, Complaints.
- Date-range analytics and tracking-stage counts match mobile.
- Actions: create, edit, WhatsApp, call, copy phone, open bookings.

### 6.6 Shipments
- Small bills only in v2.0.0 (same scope as mobile).
- Stage filters: booked, picked up, in transit, out for delivery, delivered,
  returned, cancelled.
- Grid + detail; update status with confirmation and activity row.
- Bulk status update is Tier 2 (must be explicit and audited).

### 6.7 Money
- Dues ledger, payment history, settlements, cash book, expenses.
- Settlement builder with preview and print.
- Statement printing (dues, weekly settlement) reuses the A5 PDF service.
- Amount-pending bills excluded from payable/outstanding until priced.

### 6.8 Reports
- Report hub with cards; wide chart + table split.
- Date range and comparison; drill-down from a slice to a filtered bill list.
- Booked-by, account type, payment method, booking counts, revenue, P&L, aging,
  destinations, top customers.
- Export CSV/PDF, print, save preset (Tier 2 for custom presets).

### 6.9 Complaints
- Grid: date, customer, category, priority, status, follow-up, description, tracking ID (`—` when none).
- Stats strip above the grid (Total / Open / Follow-up due / High priority / Logged this month); follow-up cells read `Today` / `Overdue Nd` while unresolved.
- Detail: description, follow-up, resolution, linked customer, tracking ID.
- Create/edit dialog (customer autocomplete; raise-from-bill prefill incl. tracking ID); resolve action; reminder participation.

### 6.10 Settings
- Categories: Appearance, Business profile, Cloud sync, Data & backup,
  Notifications, App lock, Diagnostics, About.
- "Open data folder", "Reset window/layout", "Copy diagnostics".
- Sync interval and auto-backup schedule live here.

### 6.11 Onboarding
- Same three steps, wider layout, keyboard focus order, live commission example.
- No desktop-only business questions.

### 6.12 Remittance and Invoices (Phase 3 destinations)
- **Remittance**: Today / This week / This month / Custom period preview (gross, commission, payable, amount-pending excluded and counted) → frozen statement → grid + detail with print/delete. Statements snapshot figures at creation (`BUSINESS_RULES.md`, ADR-036).
- **Invoices**: customer menu (billable customers only) + period presets → priced-bill preview → auto-numbered issue (`INV-<year>-<seq>`, lines frozen) → grid + line detail with A5 print.
- Mobile mirrors both: Money gains a Remit segment; Bills gains an Invoices segment (picker sheet, preview, issue, detail with print/share/delete).

## 7. Command palette

- Trigger: `Ctrl+K` / `Cmd+K` (macOS future), or click the top-bar search.
- Width 640 px, centred, dismiss with `Esc`.
- Groups: Bills, Customers, Complaints, Expenses, Go to, Actions, Recent.
- Ranking: exact bill no/tracking/AWB/phone first, then prefix, then fuzzy.
- Actions include: new bill, new bulk bill, new customer, sync now, print dues,
  open reports, toggle theme, open data folder, lock app.
- Keyboard: up/down, Enter, Tab group jump, `Esc`.
- States: idle (recent), searching, empty, error.
- No network calls; index built from local providers and refreshed on writes.
- Pure matcher is unit-tested; UI is widget-tested.

## 8. Keyboard and pointer

### 8.1 Shortcuts

| Shortcut | Action |
|---|---|
| `Ctrl+K` | Command palette |
| `Ctrl+N` | New bill |
| `Ctrl+Shift+N` | New bulk bill |
| `Ctrl+F` | Focus list search |
| `Ctrl+E` | Edit selected bill |
| `Ctrl+P` | Print selected |
| `Ctrl+S` | Save composer |
| `Ctrl+Shift+Enter` | Save & new |
| `Ctrl+1..9`, `Ctrl+0` | Jump to destination (rail order) |
| `Ctrl+R` | Sync now |
| `Ctrl+,` | Settings |
| `Ctrl+/` | Shortcut help |
| `Esc` | Close sheet/palette/detail |
| `Enter` | Open selected |
| `Space` | Toggle selection |
| `Shift+↑/↓` | Extend selection |
| `Delete` | Delete selected (confirm) |

Implemented in D1.7 (the registry in `lib/app/shell/desktop/shortcuts.dart` is
the source of truth; destination digits are generated from the ten-entry rail): `Ctrl+1..9`, `Ctrl+0`, `Ctrl K`, `Ctrl /`, `Ctrl N`, `Ctrl Shift N`,
`Ctrl P`, `Ctrl E`, `Delete` and `Ctrl R`. The composer handles `Ctrl+Enter` /
`Ctrl+Shift+Enter` itself (D2.6, embedded mode), and the grid handles arrows,
`Home`/`End`, `Space` and `Enter` (D2.1). Still unwired: `Ctrl+F` (list search),
`Ctrl+,` (settings), `Shift+↑/↓` range selection, and `Esc` outside overlays.

Shortcuts must not fire while a text field owns the keystroke, except the
documented search/help/save/close combinations.

### 8.2 Pointer

- Hover reveals row actions without shifting layout.
- Right-click opens context menus for rows, charts and tabs.
- Double-click opens detail.
- Drag column borders to resize; drag splitter to resize panes.
- Drag a backup/CSV file onto the window to import (with preview).
- Scrollbars are always visible when content overflows.

## 9. Data grid

- Virtualised rows; sticky header; pinned first column where useful.
- Sortable columns with a clear indicator; stable sort ties.
- Column show/hide, resize, reorder; reset to defaults.
- Selection: click, `Ctrl`/`Cmd` toggle, `Shift` range, `Space`, select-all.
- Batch bar appears only with a selection and states the count.
- Row height compact (36 px) or comfortable (44 px).
- Money right-aligned with tabular numerals.
- Status uses text + icon + colour.
- Empty, loading skeleton (5–8 rows) and error states are part of the component.
- 10,000-row target: smooth scroll, no jank, bounded memory.

## 10. Density, theme and motion

- Reuse the seven palettes, light/dark/system, AMOLED, text scale and reduced
  motion from mobile.
- Desktop density follows the shared density setting (Appearance), whose
  shipped default is comfortable; compact is a user choice, not a forced
  desktop default (`withDesktopTheme` receives `settings.density`).
- Hover, focus, pressed, selected and disabled states are distinct and tested.
- Focus ring is visible on every interactive element; keyboard focus is never
  hidden.
- Motion: 120–180 ms; no page transitions inside panes; respect reduced motion.
- Money uses tabular figures everywhere.

## 11. Desktop-only enhancements (v2.0.0)

- Command palette and full shortcut map.
- Virtualised multi-column grids with saved views.
- Batch print, export, WhatsApp and copy for selected bills.
- Three-pane workspace with resizable panes.
- Dashboard comparison + drill-down reports.
- Auto-backup with retention (restore via file picker; drag-and-drop restore is blocked by a dependency conflict — `desktop_drop` needs dbus 0.7 or Flutter ≥ 3.47.7 — see D4.3).
- In-app notification centre.
- App lock with PIN and optional Windows Hello.
- Diagnostics panel and data-folder access.

Tier 2 (after v2.0.0): tray icon, multi-window, kanban, duplicate bill, bulk
shipment status, dashboard drag-reorder, report builder, XLSX, auto-update,
file associations, Tamil UI.

## 12. Platform services and limitations

| Capability | Linux | Windows | Rule |
|---|---|---|---|
| Window management | `window_manager` 0.5.2 (pinned; 0.6+ moved to the `nativeapi` FFI layer) | `window_manager` 0.5.2 | Native frame, remembered bounds |
| Print / PDF | `printing` + CUPS | `printing` | A5 default; system dialog |
| Share files | Save / reveal fallback | Native share where supported | Never fail silently |
| File dialogs | `file_picker` | `file_picker` | Save/restore, CSV |
| Notifications | In-app scheduler + `show()` while running | Native scheduling | No background claim on Linux |
| Secure storage | libsecret/keyring; session fallback | DPAPI | Say when tokens are not persisted |
| App lock | PIN | PIN + Windows Hello | Idle auto-lock |
| Backup | Local files + auto-backup while running | Same | Plain JSON, no encryption |
| Sync | Same engine as mobile | Same engine | Same push/pull machinery; Phase 3/4 added entities + server migrations 0003–0005, no wire-protocol redesign |
| Deep links | `wa.me` via browser/WhatsApp | Same | Only with a usable number |

Limitations are user-visible in Settings and release notes. Never hide them.

Verified against the resolved package sources (D1.1, 2026-12-13):
`share_plus` 13.3.1 throws `UnimplementedError` for file shares on Linux and
falls back to a `mailto:` compose for text; `flutter_local_notifications_linux`
9.0.0 implements only `initialize`/`show`/`cancel`/`cancelAll`, so reminders
must be fired by the app while it runs; `file_picker` 13.6.1 `saveFile` writes
the bytes and returns a `Uri?`; `flutter_secure_storage` has Linux and Windows
implementations but still needs a running keyring, hence the runtime probe.
Window management (D1.2): `window_manager` is pinned to 0.5.2 — 0.6.0
replaced the MethodChannel API with the `nativeapi` FFI layer and 0.7.x needs
Flutter ≥ 3.50, so 0.5.2 is the only version that builds on Flutter 3.47.
Geometry hints (minimum 900×600) must be applied **after** the window is
shown: GDK drops `setMinimumSize` calls made before the GtkWindow is
realised (proved with `xprop`).

## 13. Responsive and QA matrix

| Window | Scale | Must verify |
|---|---|---|
| 900×600 | 1.0 / 1.3 / 2.0 | compact rail, single pane, no overflow |
| 1024×700 | 1.0 / 1.3 / 2.0 | list/detail transitions |
| 1280×800 | 1.0 / 1.3 / 2.0 | standard desktop, goldens |
| 1440×900 | 1.0 / 1.3 / 2.0 | wide layout, splitter |
| 1920×1080 | 1.0 / 1.3 / 2.0 | ultra layout, table width |
| 2560×1440 | 1.0 | max content, no stretching |
| Phone 320×568 | 2.0 | existing mobile regression |

Themes: light, dark, AMOLED, at least three palettes. Density: compact and
comfortable. Motion: on and reduced.

## 14. Acceptance criteria

- **D0**: existing app builds and launches on Linux; docs/tooling/CI in place.
- **D1**: desktop shell at every breakpoint; palette and shortcuts; mobile
  regression green.
- **D2**: full bill lifecycle on desktop; ledger authority; 10k performance.
- **D3**: customers/complaints/money/reports/dashboard desktop; analytics match Insights.
- **D4**: sync round-trip desktop↔phone; backup/restore; lock; notifications.
- **D5**: installers on Linux and Windows; full QA matrix; v2.0.0 tagged.

## 15. Out of scope for v2.0.0

- Multi-window and system tray.
- Auto-update.
- Attachments/MinIO.
- Tamil UI.
- Multi-branch tenancy.
- macOS support.
- Cloud providers other than the owner's instabox backend.

Superseded during v2.0.0 (owner-approved, ADR-036 and Phase 4): database schema did change (Drift v7 remittances/invoices, v8 complaint tracking ID; backup v5; server migrations 0003–0005) while the sync wire machinery stayed the same, and staff roles with a Users & access UI shipped. Multi-branch remains out of scope.

## 16. Related documents

- [`DESKTOP_TASKS.md`](DESKTOP_TASKS.md) — executable task board
- [`DESIGN_SYSTEM_DESKTOP.md`](DESIGN_SYSTEM_DESKTOP.md) — component and token spec
- [`AGENT_PLAYBOOK.md`](AGENT_PLAYBOOK.md) — mandatory working method
- [`BUILD.md`](BUILD.md) — toolchains, builds, packaging
- [`UX_UI.md`](UX_UI.md) — shared design system
- [`ARCHITECTURE.md`](ARCHITECTURE.md) — layers and platform services
- [`REQUIREMENTS.md`](REQUIREMENTS.md) — FR-DESK requirements
- [`TESTING.md`](TESTING.md) — test matrix and evidence
- [`RELEASE.md`](RELEASE.md) — build and release runbook
- [`DECISIONS.md`](DECISIONS.md) — ADR-026…035
- [`SYNC.md`](SYNC.md) — cloud sync (same wire machinery; entities/migrations 0003–0005 added)
