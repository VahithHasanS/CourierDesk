# Desktop Design System

Last updated: 2026-12-26 IST (UI upgrade Phases 1–4)
Applies to: Linux and Windows desktop, v2.0.0
Companion: [`UX_UI.md`](UX_UI.md), [`DESKTOP.md`](DESKTOP.md)

The desktop edition reuses the CourierDesk palettes, typography and semantic
colours. This document defines what is **new or different** on desktop. It is
not a second brand.

## 1. Direction

**Quiet precision.** A calm, premium operations surface with accounting-grade
density. Information is the visual interest; chrome stays quiet. No glass, no
heavy gradients, no decorative illustrations in work screens. One gradient is
allowed: the Home hero, as on mobile.

Reference blend: Linear/Notion polish for flow and keyboard use; Tally/Zoho Books
discipline for tables, money and totals.

## 2. Density

| Mode | Row height | Base body | Label | Control |
|---|---|---|---|---|
| Compact | 36 px | 13 px | 11 px | 32 px |
| Comfortable (shipped default) | 44 px | 14 px | 12 px | 36 px |

- Desktop follows the shared density setting (Appearance); the shipped
  default is comfortable on every platform. Compact is a user choice — no
  desktop-forced default was made in D4 (`withDesktopTheme` receives
  `settings.density`, see §14).
- Mobile densities are unchanged.
- Text scale multiplies these values; layouts must reflow, not clip.

## 3. Spacing and sizing

Reuse `Space` tokens. Add desktop-only constants in `app_tokens.dart`:

| Token | Value | Use |
|---|---|---|
| `desktopTopBar` | 56 | Top command bar height |
| `desktopRailCompact` | 72 | Icon rail width |
| `desktopRailExtended` | 236 | Extended rail width |
| `desktopListMin` | 380 | List pane minimum |
| `desktopListMax` | 520 | List pane maximum |
| `desktopListDefault` | 440 | First-run list width |
| `desktopAside` | 320 | Detail aside at ultra width |
| `desktopRowCompact` | 36 | Grid row |
| `desktopRowComfortable` | 44 | Grid row |
| `desktopContentMax` | 1400 | Reading/form max width |
| `desktopPaletteWidth` | 640 | Command palette |

Radii stay `Radii.sm/md/lg/xl`. Desktop cards use `md` (12) and `lg` (16).

## 4. Colour and surfaces

Reuse `ColorScheme` + `AppPaletteColors`:

- Window background: `surface`.
- Rail/top bar: `surfaceContainerLow` with a 1 px `outlineVariant` divider.
- List pane: `surface`.
- Detail pane: `surfaceContainerLowest` (light) / `surfaceContainerLowest`
  equivalent in dark; use the theme, never hard-code.
- Sunken areas (table header, filter bar): `sunkenSurface`.
- Selected row: `primaryContainer` at 55–70 % opacity with a 2 px leading
  `primary` bar; text stays `onSurface`.
- Hover row: `surfaceContainerHigh` (subtle, no border).
- Focus: 2 px `primary` ring with 2 px offset; never remove the ring.
- Success/warning/danger/info: existing semantic colours + icon + text, never
  colour alone.

AMOLED: pure black window and rail; cards use `surfaceContainer` so edges remain
visible. Test contrast.

## 5. Typography

- Display/headings: PlusJakartaSans; body: Inter.
- Desktop scale: 28/22/18/15/13/11 (display/title/large/body/labelSmall).
- Money: tabular figures (`FontFeature.tabularFigures()`), right aligned.
- Grid headers: 11 px, 600 weight, letter-spacing 0.3, `onSurfaceVariant`.
- No all-caps body text; small caps only for table headers and section labels.

## 6. Elevation and borders

- Prefer 1 px hairline dividers over shadows.
- Popovers/dialogs: elevation 3 with `surfaceContainerHigh`.
- Sticky headers: 1 px bottom border + a subtle scroll shadow only when content
  is scrolled.
- No nested card-in-card unless it expresses real grouping.

## 7. Components

### 7.1 Desktop shell
- Top bar 56 px, rail 72/236 px, content fills the rest. Implemented as
  `DesktopShell`/`DesktopRail`/`DesktopTopBar` (D1.3); the rail extends only
  when the window is ≥ 1400 px **and** text scale ≤ 1.3.
- Shell chrome sits on an elevated surface with a panel hairline; the content
  area is plain surface, so the page header owns the only divider.
- Breadcrumbs truncate from the left, never wrap; the current page is a quiet
  pill so the trail reads at a glance.
- Global search looks like a field but opens the palette ("Search bills,
  customers, actions…"); `Ctrl+K` hint on the right.
- Sync chip: icon + short state; amber pending, red attention, green synced.
- Account menu: name, role, settings, lock, sign out; avatar keeps the palette
  gradient so it is recognisable across themes.

### 7.2 Left rail
- Group labels (Workspace, Finance, Operations, System) in extended mode.
- Icon + label; selected item has a calm filled pill and a leading 3 px accent
  (no saturated block).
- The rail is always dark (UI upgrade, 2026-12-26): `DesktopTheme.railSurface`
  is a deep shade derived from the active palette's primary (lightness
  0.16 light / 0.09 dark / 0.03 AMOLED), with a brighter selected pill
  (`railSelectedSurface`, white text at WCAG AA in every palette) and
  white/72%-white foregrounds. Content surfaces keep following the palette
  and brightness normally; only the rail is pinned dark. Selected state is
  carried by the filled pill + bold white text + icon change.
- Badge support for attention counts (complaints, conflicts).
- Icon-only mode uses tooltips; selected state remains obvious.
- Brand mark at top; sync state and profile at the bottom.

### 7.3 Command palette
- 640 px, top-aligned at ~12 % viewport height.
- Search field with a leading search icon and a trailing `Esc` hint.
- Group headers: Recent, Bills, Customers, Complaints, Expenses, Go to, Actions.
- Result row: icon, primary text, secondary context, shortcut hint.
- Selected row: `primaryContainer`; keyboard selection is always visible.
- Empty state: "No matches" + suggested actions.
- Loading: 3 skeleton rows (only if indexing ever becomes async).
- Footer: `↑↓ navigate · ↵ open · esc close`.

### 7.4 Data grid
- The grid is a flat panel: `surface` fill, `Radii.md`, `panelBorder`
  hairline, clipped content, inset from the pane edges with padding and no
  shadow (elevation on a dense table reads as noise). Empty/error states share
  the panel surface.
- Header: `desktop.tableHeader` surface, 1 px panel hairline, caps-style
  label with the sort chevron; resize handle on hover.
- First column pinned (bill no / name); horizontal scroll for the rest.
- **Column fitting:** every column declares a header floor
  (`label.length × 7 + 36`, clamped to min/max) and a content floor
  (`minWidth` set per workspace to the widest real value). When the floors fit
  the pane the widths scale to fill it exactly (no scrollbar); when they do
  not, the user's widths are kept and the table scrolls. Headers are never
  ellipsised — prefer dropping or narrowing a low-value column over clipping a
  label.
- The horizontal scrollbar renders only when the table can actually pan; a fit
  that fills the viewport must not show a bar with nothing to scroll.
- Row: hover background; selected background + a 3 px leading accent bar;
  the keyboard-focused row adds a 7 % primary tint; focus ring on the cell.
- Row dividers use `rowDivider` at 65 % so 10 000 rows stay calm.
- Cell padding 12 px horizontal; money right aligned; status as pill.
- Empty text cells render `—`, never a blank gap.
- Row actions appear on hover/focus in a fixed trailing cell; they must not
  shift columns.
- Empty: boxed icon, one-line title, one-line explanation, primary action.
- Loading: 6 skeleton rows with the same column widths.
- Error: inline message + retry, never a blank grid.
- Batch bar floats above the grid, shows count, actions and clear.

### 7.5 Filter bar
- Search field, date button, booked-by button, payment chips, saved view, columns.
- One aligned row at wide widths; wraps to two rows below 1200 px.
- Every chip is the shared `DesktopFilterChip`: shrink-wraps to its label
  (a `Container(alignment:)` in a `Wrap` expands to the run width and stacks
  the row into full-width bars), 36 px tall (`controlHeight`), Tab/Enter/Space
  to activate, selection carried by weight + border as well as colour, and the
  visible label excluded from semantics so it is announced once.
- Active filters are visible; "Clear all" appears only when something is active.
- Filter buttons open anchored popovers, not full-screen sheets.
- Search is the shared `DesktopSearchField`: 260 px (32/36 px by density) on a
  sunken surface with a leading search glyph and a clear button that only
  exists while there is text. Its vertical `contentPadding` must be derived
  from `controlHeight`: `isDense` + zero padding makes the decorator paint
  ~17 px inside the 36 px box, which reads as a strip next to its neighbours.

### 7.6 Master–detail
- Splitter: 8 px hit area, 1 px visual line, hover/drag accent, keyboard arrows.
- Detail placeholder: brand mark, "Select a bill/customer", shortcut hint.
- Detail header: title, status, secondary line, actions; sticky.
- Tabs: underline style, keyboard arrow navigation, counts where useful.
- Aside (ultra): summary, quick actions, health; collapses first.

### 7.7 Composer sheet
- Right sheet, 560–760 px, full height, radius on the leading edge only.
- Section headers sticky within the form where useful.
- Footer: totals summary (amount, commission, due, status) + Save/Save & new.
- Validation: inline, field-level, summary at the footer; never a raw exception.
- Dirty close: confirm dialog with Save / Discard / Cancel.
- Focus starts at the first field; `Esc` respects dirty state.

### 7.8 Dialogs and popovers
- Dialogs: max 520 px, title, body, actions right aligned; destructive action
  uses danger colour and a clear verb.
- Popovers: 8 px radius, elevation 3, no more than 8 items before scrolling.
- Menus: icon + label + shortcut, disabled items explain why on hover.

### 7.9 Charts
- Reuse fl_chart; increase height (240–320) and show axes/grid on desktop.
- Hover tooltips on line/bar/pie; crosshair for trends.
- Legend interactive (toggle series) where it helps.
- `RepaintBoundary`; no animation longer than 240 ms.
- Empty state: "No data for this period" + date hint.

### 7.10 KPI cards
- Icon chip, label, value (tabular figures), delta with arrow + sign, caption.
- Delta colour + icon + text; never colour alone.
- One hero card allowed on Home; the rest are calm surfaces. The hero may use
  the single approved gradient; every other card is a low-contrast panel with
  the panel hairline and no shadow.

### 7.11 Notification centre
- Bell opens a 360 px popover: planned reminders, recent sync events, backup
  health.
- Each row: icon, title, time, action.
- Empty: "You're all caught up."
- Linux: include "Reminders fire while CourierDesk is open" note.

### 7.12 Toasts/snackbars
- Bottom-left, above the status area, 4 s, one action max.
- Destructive actions never rely on undo alone.

### 7.13 Stats strip
- A quiet divided panel above a grid (same surface/border family as the grid
  and the batch bar): value over a muted label per cell, tabular figures,
  dividers between cells, cells scale down instead of overflowing.
- Figures follow the screen's business scope exactly (Bills strip: kind +
  date + source; search/payment filters never move it) and reuse the mobile
  aggregation rules, so phone and desktop always agree.
- One `Semantics` summary for the whole strip; the visible cells are
  excluded from semantics so a screen reader hears the figures once.
- Danger colour is only an accent on a non-zero Due / Amt-pending cell —
  the label and value carry the meaning.
- Scopes: Bills = kind + date + source; Customers = account + only-dues +
  booked-in date range. Search text never moves a strip on any screen.

### 7.14 Workspace header
- One shared header on every desktop destination (`DesktopWorkspaceHeader`):
  large title (`headlineMedium`, w800), one muted summary line, page actions
  on the right and an optional toolbar row underneath.
- The header paints its own bottom hairline; pages must not add a second
  divider between the header and the content.
- The summary line never wraps: counts and money ellipsise instead.
- Page actions are right-aligned and ordered secondary → primary.
- Below 1000 px the same header is used; toolbars wrap and the title stays one
  line, so nothing clips at 900 px or text scale 2.0.

### 7.15 UI-upgrade components (2026-12-26)

Concept-image restyle, desktop only, display-only (no data/schema/sync):

- `DesktopStatsStrip.cardStyle`: individual KPI cards instead of the
  divided panel (Customers, all Money tabs). Divided style stays for
  Bills/Shipments/Remittance/Invoices.
- `DesktopStatCellData.highlight`: soft danger tint behind one cell
  (Complaints "Open" when > 0); label/value still carry the meaning.
- `DesktopTrackingStepper`: stage stepper at the top of the desktop bill
  Overview (small bills), from `ShipmentStatus` only; RTO/Cancelled show
  a terminal label. Selected-row mint tint follows the palette.
- Customer detail pane opens with a deep-gradient hero header (initials,
  name, city/account/bills, Due/Settled pill) above the shared detail.
- Complaint detail shows a details card and a timeline card derived from
  the complaint's own dates/status.
- Dashboard hero gains New bill / New bulk bill actions beside Customise.
- Explicitly not adopted from the concepts: pagination (virtualised grid
  stays), bank/payout panels, assign-agent, payment links, tax/fee rows
  and QR codes — the app has no such data or actions.

### 7.16 Ledger book redesign (2026-12-26, complete Phases 0-6)

Desktop is being separated from mobile presentation: mobile stays the
pocket companion (cards/sheets); desktop becomes a printed ledger book
on a desk surface. `DesktopTheme` carries `deskSurface`, `sheetSurface`
and `ruleColor`; `headlineMedium`/`displaySmall` use the bundled
LedgerSerif (Liberation Serif, OFL - see `assets/fonts/OFL-LedgerSerif.txt`).
`LedgerSheet`, `LedgerSectionHeading` and `LedgerTotalsRow`
(`lib/core/widgets/desktop/ledger_page.dart`) are the page furniture.
Dashboard is the pilot page (masthead + sheet). Phase 2: the data grid,
stats strips and master–detail panes adopt sheet/rule/desk tokens.
Phase 3: bill, customer and complaint details sit in folio sheets.
Phase 4 presents the composer panel and settings pages as ledger sheets
over the existing validated forms/controllers (no entry-logic fork);
Phase 5 aligns Money/Reports/Invoices/Remittance; Phase 6 closes out
responsive/a11y/docs. Evidence: `docs/evidence/desktop/ledger-2026/`. Shared logic (providers,
sync, PDF) is never forked.

## 8. Interaction states

Every interactive element defines:

- default
- hover
- focus (visible ring)
- pressed
- selected
- disabled (with reason in tooltip where relevant)

No state may rely on colour alone. Disabled controls remain readable.

## 9. Keyboard and focus

- Tab order follows visual order.
- Focus ring: 2 px primary, 2 px offset, radius follows the control.
- `Esc` closes the topmost overlay and returns focus to the trigger.
- Arrow keys move within grids, tabs, menus and the palette.
- `Enter` activates; `Space` selects in grids.
- No keyboard trap. Text fields keep their own undo/redo.
- The shortcut help (`Ctrl+/`) is the canonical list.

## 10. Motion

- 120 ms for hover/pressed; 180 ms for overlays; 240 ms for chart reveal.
- Slide-in sheet from the right (16 px + fade), palette fade/scale 0.98→1.
- No page transition inside panes.
- Reduced motion: instant state changes, no slides, no chart animation.

## 11. Accessibility

- WCAG AA contrast for text and essential icons.
- Every icon-only button has a tooltip and a semantic label.
- Grids expose row/column semantics; selected state is announced.
- Text scale 2.0 at 900 px must not clip; test both orientations of the window.
- Charts have a table alternative or a textual summary.
- Keyboard-only paths exist for every action.

## 12. Copy tone

Short, specific, human. Verbs first. No exclamation marks. No jargon.
Examples:

- "Select a bill to see its details."
- "No bills match these filters."
- "Saved 3 bills as PDF."
- "Sync will retry when you're back online."

## 13. Do / don't

| Do | Don't |
|---|---|
| Dense tables with clear hierarchy | Card everything |
| One accent for selection/focus | Rainbow status colours |
| Hairlines and spacing | Heavy shadows |
| Keyboard hints beside actions | Hidden shortcuts |
| Honest limitations | Implied background work |
| Reuse tokens | Hard-coded values |

## 14. Implementation notes

- `DesktopTheme` (`lib/app/theme/desktop_theme.dart`) carries this document's
  interaction states, row/control heights, type scale and tabular figures; it
  is a `ThemeExtension` layered over the shared palette, never a fork of it.
- Contrast is enforced by `test/desktop/desktop_contrast_test.dart` for every
  palette in light, dark and AMOLED (WCAG AA: 4.5:1 text, 3:1 UI).
- Density follows the Appearance setting on desktop too (`settings.density`,
  shipped default comfortable); compact was not made a desktop-forced default.
- `DesktopDataGrid` (`lib/core/widgets/desktop/data_grid/`) implements §7.4/§9
  (D2.1): sticky header, pinned first column, resize, menu-based reorder/hide,
  caller-owned selection and keyboard navigation. Column layout and sort persist
  per grid in `UiPreferences` (`desktop.grid.<key>`).
- The composer sheet (§7.7) is `showBillComposerSheet` (D2.6): 45 % of the
  window clamped to 560–760 px, full height. Mobile keeps its full-screen
  composer; the sheet is opt-in.
- Saved views and composer drafts are local-only (`desktop.views.*`,
  `desktop.draft.*`) and never enter the sync payload.
- The shared page chrome (§7.14/§7.5) is
  `lib/core/widgets/desktop/desktop_workspace_header.dart` and
  `desktop_search_field.dart`; its contract is tested in
  `test/desktop/workspace_chrome_test.dart` and every workspace composes it.
- `withDesktopTheme()` also styles the card/dialog/menu/tooltip/snackbar and
  tab surfaces, so restyling happens once in `desktop_theme.dart`.
- Goldens at 1024×700, 1280×800 and 1440×900 are the visual regression net;
  regenerate only deliberately with `flutter test --update-goldens`.

## 15. Related documents

- [`DESKTOP.md`](DESKTOP.md)
- [`UX_UI.md`](UX_UI.md)
- [`DESKTOP_TASKS.md`](DESKTOP_TASKS.md)
- [`TESTING.md`](TESTING.md)
