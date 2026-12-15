# UX, UI and Design System

Last updated: 2026-12-15 IST (D5.7 audit)

## Design intent

A premium Indian fintech/operations tool: calm, confident, fast. Dense information with generous breathing room. Rounded surfaces, subtle depth, a gradient hero card, tabular numerals for money, and motion that explains rather than decorates.

Not a template. Not a dashboard of random cards. Every screen answers one question and offers one obvious next action.

## Responsive model

Desktop (≥900 px logical) uses a different shell — custom rail + top command
bar + master–detail — specified in [`DESKTOP.md`](DESKTOP.md) and
[`DESIGN_SYSTEM_DESKTOP.md`](DESIGN_SYSTEM_DESKTOP.md). The table below is the
Android/mobile model and stays the source of truth below 900 px.

| Breakpoint | Width | Layout |
|---|---|---|
| Compact | < 600 dp | Bottom navigation, centred FAB, single column, sheets for actions |
| Medium | 600–1024 dp | Navigation rail, wider cards, two-column forms where safe |
| Expanded | > 1024 dp | Navigation rail + list/detail two-pane, max content width 1200 dp |
| Landscape phone | height < 500 dp | Scrollable content, compact app bars, no fixed-height assumptions |

Rules:

- Use `LayoutBuilder`, `MediaQuery.sizeOf`, `SafeArea` and `Flexible`/`Expanded`.
- Never set a fixed height on a form or a text-containing row.
- Every page is scrollable when content can exceed the viewport.
- Test at 320×568, 360×640, 390×844, 412×915, 600×960, 800×1280, 1024×1366 and 1280×800.
- Test text scale 1.0, 1.3 and 2.0.
- Tablet lists use a master–detail pane; the detail pane shows a designed placeholder when nothing is selected.
- Desktop widths are tested separately: 900×600, 1024×700, 1280×800, 1440×900, 1920×1080, 2560×1440 at text scale 1.0/1.3/2.0. Desktop must not use the bottom navigation bar.
- Window chrome (D1.2) is outside the in-window UI; the desktop-only reset hook on the More screen must not appear on phones (widget-tested).
- Desktop pages share one chrome (D5.2a): a large title, one muted summary line, right-aligned actions and the page toolbar inside a single header with a bottom hairline. Search, filter chips, cards and the table header use the same tokens everywhere, so switching destinations never changes the type scale or spacing. Mobile presentation is unchanged.

## Navigation

Phone bottom tabs:

1. **Home** — dashboard and attention items.
2. **Bills** — segmented Bookings / Shipments; search and filters.
3. **Customers** — list, dues, history.
4. **Money** — Dues, Payments, Cash book, Expenses, Remit (Phase 3 segment: period preview → create statement → print/delete).
5. **More** — Complaints, Reports, Settings, business profile, data, help.

Centre FAB: **New Bill**. Long-press or expand shows New Customer, Record Payment, Update Tracking.

Tablet rail uses the same five destinations as the phone (Home, Bills, Customers, Money, More). Bills and Customers open a list/detail split. The ten-destination rail is desktop-only (`DesktopShell`, see [`DESKTOP.md`](DESKTOP.md)).

## Screen catalogue

| Screen | Purpose | Signature interaction |
|---|---|---|
| Splash | Brand moment and routing | Animated mark, no artificial delay |
| Onboarding | Explain value, collect business, commission, theme, optional demo/lock | Page transitions, live theme preview |
| App lock | Protect data | PIN pad + biometric, auto-lock |
| Home | Today's truth and next actions | Animated counters, attention carousel, quick actions |
| Bills | Find and act on bookings | Segmented control, filter sheet, swipe actions, bulk select |
| Bill composer | Fast, accurate entry | Customer autocomplete, live balance, sticky save, draft autosave |
| Bill detail | Understand and act on one bill | Route connector, payment timeline, tracking timeline, share |
| Invoice | Branded document | A5 portrait PDF, print/share (ADR-015) |
| Customers | Manage relationships | Search, dues badges, merge, call/WhatsApp |
| Customer detail | Full history | Tabs: Overview, Bills, Payments, Complaints, Notes |
| Shipments | Move parcels through statuses | List/board toggle, aging badges, update sheet |
| Money → Dues | Collect outstanding money | Aging buckets, prefilled payment sheet, reminder |
| Money → Payments | Audit collections | Filters, receipt detail, share |
| Money → Cash book | Daily cash truth | Method split, opening/closing |
| Money → Expenses | Track costs | Categories, recurring, receipt photo |
| Reports | Business intelligence | Period selector, compare, chart cards, export |
| Complaints | Resolve issues | Priority, SLA, follow-ups, board/list |
| Search | Find anything | Grouped results, recent searches |
| Notifications | Reminders and summary | Grouped by type, mark read |
| Settings | Control the app | Grouped sections, search |
| Appearance | Make it yours | Live preview, palette swatches, text scale |
| Backup & import | Protect and migrate | Dry-run, validation report, restore preview |

## Key flows

### New bill (target: under 60 seconds for a repeat customer)

1. FAB → composer focused on From customer.
2. Type 2–3 letters → customer suggestions with avatar, phone, city, account chip.
3. Select → From fields and booking account fill.
4. To customer and city; city is required.
5. Amount → live balance card appears.
6. Optional: paid amount, method, weight, remarks.
7. Save → success sheet with Share, Print, Add another.

Defaults: booking date today, submitted automatic, account CASH, method Wallet, From city NAMAKKAL, From pin 637001 under the documented rule.

### Collect a payment

Home attention → overdue bill → payment sheet with balance prefilled → method/date → save → status updates → receipt available.

### Update tracking

Shipments → search AWB → update sheet → status chips → location/note → save → timeline entry + haptic.

### Month-end review

Home hero → Reports → month → compare previous → revenue/profit cards → export PDF/CSV.

## States

Every data screen must design:

- **Loading:** skeleton matched to the final layout, not a spinner.
- **Empty:** illustration, one-line explanation, primary action.
- **Error:** plain-language message, retry, and a path to diagnostics.
- **Offline:** harmless banner when relevant; core actions still work.
- **Success:** inline confirmation or sheet, never a blocking dialog for routine work.
- **Permission denied:** explain why and how to fix it.

## Design tokens

### Spacing

4, 8, 12, 16, 20, 24, 32, 40, 48, 64. Base unit 4. Page padding 16 compact / 24 medium / 32 expanded.

### Radii

8 small, 12 controls, 16 cards, 20 sheets, 24 hero, 999 pills. Consistent across themes.

### Elevation

Mostly borders and tonal surfaces. Shadows only for floating elements and the hero card. Dark mode uses borders instead of heavy shadows.

### Typography

- Headings: **Plus Jakarta Sans** (bundled).
- Body and numerals: **Inter** (bundled), `fontFeatures: [FontFeature.tabularFigures()]` for money.
- Scale: display 32/38, headline 24/30, title 18/24, body 15/22, label 13/18, caption 11/16.
- Use `MediaQuery.textScaler`; never hard-code text heights.

### Palettes

Seed colours; generate tonal schemes with Material 3. All must pass contrast in light and dark.

| Name | Seed |
|---|---|
| Indigo Ink | `#4F46E5` |
| Teal Tidal | `#0F766E` |
| Royal Violet | `#7C3AED` |
| Emerald | `#059669` |
| Ocean | `#0284C7` |
| Sunset Amber | `#EA580C` |
| Rose | `#E11D48` |

Semantic colours: success `#059669`, warning `#D97706`, danger `#DC2626`, info `#0284C7`. Never rely on colour alone; pair with icon/text.

Surfaces: light warm off-white `#F7F8FA`, cards `#FFFFFF`; dark navy `#0B1120`, cards `#111827`; AMOLED true black `#000000`, cards `#0A0A0A`.

### Motion

- Fast: 120–160 ms for taps and chips.
- Standard: 200–260 ms for sheets, cards and page transitions.
- Slow: 300–400 ms for chart draw and hero entrance.
- Curves: `easeOutCubic` for entrances, `easeInOutCubic` for transitions, spring for sheets.
- Respect `MediaQuery.disableAnimations` and the in-app Reduce Motion setting.
- Never animate layout in a way that blocks input.

### Haptics

- Selection: chips, tabs, toggles.
- Light: navigation, swipe actions.
- Medium: save success, payment recorded.
- Warning: validation failure.
- Optional off switch in Settings.

### Iconography and illustration

Rounded 2 px stroke icons. Custom SVG empty states: no parcels, all dues cleared, no complaints, no reports yet. No stock cartoons. The app mark is a receipt/parcel hybrid with a forward notch.

## Component inventory

App bar, section header, hero card, KPI card, money text, status pill, customer avatar, autocomplete field, amount field, date field, segmented control, filter chip, bottom sheet, confirm sheet, empty state, skeleton, error state, timeline, route connector, payment row, list tile, swipe action, FAB menu, navigation rail, bottom nav, toast/snackbar, search field, period selector, chart card, export button.

## Accessibility

- 48 dp minimum touch targets.
- Semantics labels for icon-only buttons and money values.
- Focus order follows reading order.
- Contrast AA in every palette and theme.
- Text scaling up to 2.0 without clipping.
- Reduced motion supported.
- No information conveyed by colour alone.

## Copy tone

Short, human, specific. "Record payment", not "Submit". "No dues — everything is settled", not "Empty". Errors say what happened and what to do next. No jargon like "entity" or "transaction failed with code 500".


## Cloud sync screens (2026-12-13)

- **Settings → Cloud sync** (`/more/cloud-sync`): intro hero card, then
  either the sign-in form (email, password, server URL prefilled with the
  instabox published URL; the device name is auto-derived — "This phone" /
  "This computer" — there is no separate sync identity) or the signed-in view:
  account card, status card (phase, last synced, pending uploads,
  conflicts; Sync now button), conflicts list with side-by-side local vs
  cloud summaries and **Keep mine / Use cloud** actions, and Security
  (change password, sign out with a warning that un-uploaded changes
  stay only on this device). Failed syncs show a calm inline banner —
  never a blocking dialog.
- **Home header** cloud icon reflects sync state (off / syncing / done /
  attention) and opens the sync screen. The More tile subtitle mirrors
  the same state.
- Everything remains fully usable signed out; no screen requires cloud.
- **Sync indicators**: Home header cloud icon reflects phase (off /
  syncing / done) with an amber dot for pending uploads and a red dot
  for conflicts/failures. Bills and Customers show a slim status strip
  under their headers when signed in ("Synced · …", "N waiting to
  upload — tap to sync now", "N conflicts — tap to review"); hidden
  while signed out so offline screens stay clean.
- **Sync analysis** (signed-in Cloud sync screen): last sync result
  (uploaded/downloaded counts + duration), pending uploads grouped by
  entity as chips, and the recent activity history with per-event
  outcome icons.

## WhatsApp actions (2026-12-13)

- Small bill detail Actions gain a full-width **Send via WhatsApp**
  button (chat icon). Enabled only when the consignee number normalises
  to a usable wa.me number; otherwise disabled with a caption guiding
  the user to add the mobile number. Tapping opens WhatsApp (or the
  browser fallback) with the acknowledgement pre-filled — booking
  confirmation + current tracking status, or the delivery
  acknowledgment once delivered.
- Bulk bill documents show a chat icon button on the row (only when the
  document has a usable number) messaging that consignee about their
  own document, tracking ID and status.

## Bill edit/delete + activity (2026-12-13)

- Small and bulk detail Actions gain **Edit bill** and **Delete bill**
  (danger) buttons. Delete asks for confirmation naming the bill (and
  completed-document count for bulk) before removing it everywhere.
- Edit opens the composer prefilled with a mode banner title; bulk
  quantity shows the completed-documents floor in its validator, and
  Paid-now becomes a read-only "Paid so far" box pointing at Record
  payment.
- **Activity** card (both details, after Payments): icon timeline —
  created, edited (with diff summary), amount set, payments, tracking
  and document events — newest first, with a synthetic created row for
  bills predating activity recording.

## Desktop toolbar and grid polish (2026-12-14)

- **One control family in every toolbar.** Filter chips (Customers account
  chips, Complaints status, Reports period, Shipments stage) use the shared
  `DesktopFilterChip`: it is exactly as tall as the search field and buttons
  (36 px) and exactly as wide as its label. Chips never expand to full-width
  bars and never truncate their label; they stay on one row and wrap only when
  the window genuinely runs out of room.
- **The search field matches its neighbours.** Its painted box is the full
  36 px on Bills, Customers, Money, Reports, Shipments and Complaints, so a
  toolbar reads as one aligned row instead of a small strip beside taller
  controls.
- **The grid is a panel with fitted columns.** Tables sit on a bordered,
  rounded, softly shadowed panel. Columns size themselves from header and
  content floors: they grow to fill the pane when the floors fit, otherwise
  the table scrolls horizontally with a real scrollbar. A header or a cell is
  never ellipsised to force a fit — Bills (13 columns) scrolls by design,
  while Customers, Complaints and Shipments show every column in full at
  1440×900 and 1600×1000.
- **No decorative scrollbar.** The horizontal scrollbar appears only when the
  table can actually pan.
- **Empty cells say so.** A missing customer name renders `—`, matching the
  rest of the app, instead of a blank gap.
- Selection is never signalled by colour alone (weight + border), chips are
  reachable with Tab/Enter/Space, and semantics announce a chip's label once.

## Phase 3 mobile + Phase 4 roles (2026-12-14/15)

- **Money → Remit segment** (phone): period preview, create frozen statement,
  print, delete — same flows as the desktop Remittance destination.
- **Bills → Invoices segment** (phone): customer picker sheet, period
  presets, priced-bill preview, issue, detail sheet with Print/Share PDF/Delete.
  The Bills pane scrolls as one surface (header slivers + bill slivers) so the
  list gets the full screen height.
- **Complaint sheet upgrades**: customer-name autocomplete from the customer
  book (name/phone match, avatar rows), an optional Tracking ID field, and
  raise-from-bill prefill (customer, bill no, route/account/tracking seed)
  from mobile bill details (small + bulk) and the desktop detail pane.
- **Bill detail layout (mobile + desktop Overview)**: the customer is named
  at the top of the mobile detail; the sections follow summary → payments →
  details → tracking id → tracking timeline → actions → activity for small
  bills, and summary → documents → payments → details → actions → activity for
  bulk bills. The details card adds the booking date (and, for bulk, the type
  and CASH/CREDIT account).
- **AWB hidden**: the courier AWB number is no longer shown anywhere in the UI
  or on the PDFs (it remains in the data model and backups); the branch
  Tracking ID is the identifier on screen and in print.
- **Flat data tables (desktop)**: grids are hairline panels with no shadow,
  inset from the pane edges.

- **Roles & login (Phase 4)**: the owner (admin) gets **Users & access**
  (mobile Cloud sync; desktop Settings category) to create/disable staff
  accounts, reset passwords directly and approve forgot-password codes
  (6 digits, shown once). Staff cannot open user management and see Business
  profile + commission read-only. Sign-in is unified: email + password only,
  device name auto-derived, session role persisted (`/me` backfills legacy
  sessions).
