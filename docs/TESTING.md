# Testing and QA

Last updated: 2026-12-15 IST (D5.5 QA matrix)

## Strategy

Test the money and the layout first. Business rules and overflow are the two highest-risk areas in this app. Prefer fast unit and DAO tests; use widget tests for behaviour, goldens for visual regressions, and a small number of end-to-end flows.

## Test pyramid

| Level | What it protects | Tools |
|---|---|---|
| Unit | Money maths, status, defaults, numbering, commission, aging, parsing, validation | `flutter_test`, `test` |
| DAO / database | Queries, transactions, migrations, aggregates, soft delete | `drift` testing, in-memory SQLite |
| Widget | Forms, autocomplete, theme switching, adaptive shell, empty/error states | `flutter_test` |
| Golden | Key screens in light/dark and at phone/tablet widths | `matchesGoldenFile` |
| Integration | Customer → bill → payment → report → backup/restore | `integration_test` |
| Manual device | Haptics, notifications, printing, sharing, keyboard, performance | Physical phone + Chrome |

## Required unit tests

- `Money` parsing, formatting, rounding, paise arithmetic.
- `PaymentStatus` for 0, partial, exact, excess, zero-actual.
- Balance/excess for positive/negative/zero.
- From city/pin auto-fill matrix (city empty/pin empty, city typed/pin empty, city empty/pin typed, both set).
- Bill number sequence, monthly reset, concurrency, immutability.
- Commission: percentage, fixed, rule priority, effective dates, missing rate.
- Couriers payable and settlement outstanding.
- Aging bucket boundaries (15/16, 30/31, 60/61).
- Period range and previous-period comparison.
- Phone/pincode/amount/weight validation.
- Duplicate warning predicate.
- Search normalisation (case, spaces, phone digits).

## DAO tests

- Create bill + initial payment in one transaction; rollback on failure.
- Partial payments update derived status.
- Soft-deleted bills and payments disappear from totals but remain restorable.
- Customer totals, period summary, source report, city report.
- Bill number allocation under concurrent transactions.
- Migration from previous schema version with seeded data.
- FTS search (when enabled) returns expected ranking.

## Widget tests

- Bill composer: required fields, inline errors, live balance, auto-fill, save enabled state.
- Customer autocomplete: debounce, keyboard selection, empty state, new customer path.
- Adaptive shell: bottom nav under 600 dp, rail above, no overflow at 320 px and text scale 2.0.
- Theme studio: switching mode/palette updates surfaces and persists.
- Empty/loading/error states for each list.
- Payment sheet: prefilled balance, partial payment, excess warning.
- Filter sheet: apply/clear, result counts.
- App lock: PIN entry, biometric fallback, auto-lock.
- Accessibility: semantics labels for icon buttons and money.

## Golden tests

Capture at 390×844 (phone) and 1024×1366 (tablet), light and dark:

- Home with data.
- Bills list with filters.
- Bill composer (empty and filled).
- Bill detail.
- Reports hub.
- Customers list.
- Appearance screen.
- Empty states.

Use stable fonts and seed data. Update goldens intentionally and review the diff.

## Responsive matrix

| Width × height | Device class | Must verify |
|---|---|---|
| 320×568 | small phone | no overflow, 2.0 text scale |
| 360×640 | common Android | primary flow |
| 390×844 | modern phone | goldens |
| 412×915 | large phone | one-hand reach |
| 600×960 | small tablet | rail breakpoint |
| 800×1280 | tablet portrait | two-pane |
| 1024×1366 | tablet landscape | master–detail |
| 1280×800 | desktop-like | max width, rail |

Run with text scale 1.0, 1.3 and 2.0. Record results in `STATE.md` for each milestone.

## Desktop matrix (v2.0.0)

Desktop UI is tested at these window sizes in both light and dark (AMOLED for
theme changes), with density compact and comfortable:

| Window | Scale | Must verify |
|---|---|---|
| 900×600 | 1.0 / 1.3 / 2.0 | icon rail, single pane, no overflow |
| 1024×700 | 1.0 / 1.3 / 2.0 | list/detail transition |
| 1280×800 | 1.0 / 1.3 / 2.0 | standard layout, goldens |
| 1440×900 | 1.0 / 1.3 / 2.0 | extended rail, splitter |
| 1920×1080 | 1.0 / 1.3 / 2.0 | three-pane, table width |
| 2560×1440 | 1.0 | max content width, no stretching |

Required desktop evidence per task (see `docs/evidence/TEMPLATE.md`):

- `tool/verify.sh` output (format, analyze, tests, docs).
- Desktop tasks: `tool/desktop_check.sh` output and a screenshot (state whether
  it came from a real display or Xvfb).
- Mobile regression: existing tests still green.
- Keyboard path and mouse path exercised.
- Empty, loading and error states seen, not assumed.
- Windows: **not verified** unless run on Windows; a CI compile is not QA.

Desktop-specific automated tests (D1/D2 implemented; each later task adds its own):

- Platform capability matrix for Android/iOS/Linux/Windows/macOS/web/unknown
  (unit, D1.1) — a dependency bump that changes a plugin's platform support
  fails the matrix instead of silently misleading the UI.
- Window geometry clamping, off-screen recovery and JSON tolerance (unit, D1.1).
- Remembered window bounds: preferences round-trip, corrupt/partial stored
  values, factory resolution (unit, D1.2).
- The desktop-only "Window and layout" reset hook (appears on Linux, absent on
  Android; resets the fake service and clears saved bounds on confirm) —
  widget, D1.2.
- Desktop shell: platform selection (Linux gets `DesktopShell`, Android keeps
  the bottom navigation), rail extended/compact rules, branch switching,
  breadcrumbs, theme menu, command palette keyboard paths, and the overflow
  matrix at 900/1024/1280/1440/1920 plus 900 px at text scale 2.0 (widget, D1.3).
- Desktop router: all ten destinations open their screen, the Shipments
  destination opens the Shipments segment, every pushed route resolves from a
  deep link without throwing, and `/bills/new?kind=bulk` keeps its kind
  (widget, D1.4).
- Master–detail: layout modes (side by side, compact, aside at ultra width),
  splitter drag and keyboard resize, clamping, persistence and restore, and
  focus returning to the list when the detail closes (widget, D1.5).
- Layout preferences: per-screen round-trip, corrupt values ignored,
  non-finite values never written, `clearAll` leaves business data alone
  (unit, D1.5).
- Palette matcher: ranking bands, case-insensitivity, subsequence fallback,
  keyword bonus, group order, recent de-duplication (unit, D1.6).
- Palette index: every destination and action present, exact bill number /
  tracking id / phone land on the record first, per-group cap, newest kept
  (unit, D1.6).
- Shortcut registry: unique ids, no activator conflicts, one digit per
  destination, core actions registered once, text-safe flags, bindings cover
  every activator, readable hints (unit, D1.7).
- Shortcut behaviour: `Ctrl+/` opens and Esc closes help, `Ctrl+digit` switches
  destination, `Ctrl+N` opens the composer, Delete without a selection only
  explains itself, and Delete is ignored while a text field has focus
  (widget, D1.7).
- Desktop contrast: WCAG AA for text (4.5:1) and UI (3:1) across every palette,
  light and dark, with and without AMOLED; plus the desktop extension wiring
  and the dense type scale (unit, D1.8).
- Shell goldens at 1024/1280/1440 with the real fonts and a static fixture
  (golden, D1.9). Regenerate only with `--update-goldens` after inspecting the
  images, and only on Linux (the CI platform).
- Saved views: full round-trip, defaults for missing values, invalid entries rejected, save/rename/delete persisted, replace-by-name, corrupt stored data, and a view restoring its filters across a remount (unit + widget, D2.3).
- Batch actions: the bar appears for a multi-selection and clears, copy ids, CSV export of exactly the selection through a fake save service, the WhatsApp summary before sending, and batch delete confirming and removing only the selected bills (widget, D2.4).
- Detail pane: selecting a bill opens the tabbed pane with its sticky actions, and the tabs switch to the payments and activity sections (widget, D2.5).
- Performance: the pure Bills filter over 10 000 bills stays under the 100 ms budget, the filter is exact, and the workspace mounts and scrolls 10 000 bills without materialising rows (unit + widget, D2.8).
- Composer sheet: opens at 45 % of the window, `Ctrl+Enter` validates an empty form and saves a filled one, the dirty-close confirmation keeps editing or discards, and a draft autosaves and restores (widget, D2.6).
- Sync activity panel: the signed-out state with empty conflicts/events and the "sign in first" response to Sync now, plus 900 px at text scale 2.0 (widget, D4.2).
- App lock: PIN hash determinism and sensitivity, constant-time equality, the backoff curve, set/lock/verify/unlock/clear, backoff persisted across a restart, the capability matrix, and biometrics refused on Linux (unit, D4.5); the gate hidden at launch, the right PIN unlocking, a wrong PIN explaining itself, and no lock showing the app (widget, D4.5).
- In-app reminders: due window, already-fired items, last-firing cutoff, future/stale items, and the planned-reminders provider following the bills (unit, D4.4).
- Auto-backup: due logic, a due backup written and pruned to retention with manual exports kept, nothing when disabled or not due, and a failing payload not throwing (unit, D4.3); the page's empty state, back-up-now, restore preview and apply, invalid file and persisted toggle (widget, D4.3).
- Settings shell: every category listed, reset layout/window clearing the right preferences and calling the window service, data-folder reveal through the platform port, diagnostics content and copy, and 900 px at text scale 2.0 (widget, D4.1).
- Dashboard: KPI totals from Insights, the attention list, section hiding persisted across a remount, and 900 px at text scale 2.0 (widget, D3.5).
- Reports workspace: period scoping of totals and table, period chips and the custom picker, a breakdown slice drilling the table, CSV export of the drilled rows, and 900 px at text scale 2.0 (widget, D3.4).
- Money workspace: dues from the derived status, payments join and method totals, expenses totals, settlement excluding amount-pending bills, and 900 px at text scale 2.0 (widget, D3.3).
- Complaints workspace: newest-first list and summary, status chips + search, detail content, resolving updates the provider and re-plans reminders, the create sheet opens, and 900 px at text scale 2.0 (widget, D3.2).
- Customers workspace: the list and dues summary, search across name/phone/city, combined account + dues filters, selection opening the detail, the compact-width detail push through a real router, and 900 px at text scale 2.0 (widget, D3.1).
- Shipments workspace: small bills only, stage filtering, search by AWB/tracking/customer, row selection, and a status update landing on the bill and in its activity trail (widget on an in-memory Drift database, D2.7).
- Data grid: rendering, 10 000-row virtualisation bounds, 900 px at text scale
  2.0, sort cycling and numeric sort, hide/reorder/resize persisted, stored and
  corrupt layouts, single/Ctrl selection, double-click activation, arrow+Enter
  navigation, hover actions, empty/error/loading states (widget + unit, D2.1).
- Port behaviour without plugins: file share on Linux, text share on web,
  notification scheduling on Linux, missing keyring, unsupported lock (unit, D1.1).

- Phase 2 analytics: Bills/Customers/Money/Reports/Shipments/Complaints/Dashboard strips and panels with search-independent scopes (widget + unit, per slice).
- Statements: remittance/invoice aggregation, pending exclusion, per-year numbering (unit, `statements_test`); remittance/invoice workspaces (widget, incl. 900@2.0).
- Complaint tracking: codec round-trip, v7→v8 migration, sheet field + desktop cell (unit + widget).
- Roles: session role persistence + admin pass-throughs (engine, fake API), business-profile staff lock, Users screen approval flow, forgot-password request/reset (widget, `settings/roles_test`).
- Mobile Phase 3: Remit create/freeze, Invoices pick/preview/issue, raise-from-bill prefill + autocomplete, 320@2.0 overflow for both new views (`mobile_phase3_test`).

Planned with their tasks (not implemented yet): auto-backup scheduling and
retention, PIN hashing/backoff, desktop reminder planning incl. quiet hours (D4).

At the D3 close the suite was 354 tests; later tasks add their own.

Goldens: the shell at 1024×700, 1280×800 and 1440×900 (D1.9), the Bills
workspace at 1440×900 (D2.8) and the Customers workspace at 1440×900 (D3.6).
Load fonts and pin the device pixel ratio; never regenerate a golden blindly.

## Commands

```sh
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage
flutter test test/core/money_test.dart
flutter test --update-goldens   # intentional visual change only
tool/docs_check.sh
```

Android smoke test:

```sh
flutter devices
flutter run -d <device-id>
flutter build apk --debug
```

## Manual QA checklist

- [x] Fresh install → onboarding → Home. (.deb/AppImage first-run screens, D5.3; phone P15-05)
- [x] Create a customer, then a bill using autocomplete; verify auto-fill and defaults. (composer suites; device P15-05)
- [x] Save a partial payment; verify status, balance and bill detail. (device P15-05; ledger suites)
- [x] Record a second payment; verify Paid and excess behaviour. (unit/widget suites)
- [x] Search by name, phone, bill number and AWB. (widget suites + device)
- [x] Update shipment status; verify timeline order and haptics. (shipments suite on real Drift; timeline widget suites)
- [x] Record a remittance; verify payable and cash book. (desktop + phone on-device, Phase 3)
- [x] Add an expense; verify net profit. (money suites; Insights unit)
- [x] Generate and share an invoice PDF; print preview. (PDF byte tests; phone share path in detail sheet; office-printer output still owner-waived)
- [x] Back up, change data, restore, verify counts. (device P15-05 reset/restore cycle; codec + auto-backup suites)
- [x] Toggle light/dark/system, all palettes, AMOLED, text scale, reduce motion. (contrast matrix + theme suites; reduced-motion wired in app.dart + D5.2)
- [ ] Rotate phone; open on tablet width; confirm no overflow. (WAIVED: no tablet hardware — 1024@1.3 widget matrix stands in)
- [ ] Enable app lock; background/foreground; biometric fallback. (suites pass; physical biometric pass waived to owner device time)
- [x] Trigger validation errors; confirm readable messages. (composer/sheet suites)
- [x] Kill and reopen; confirm data and theme persist. (upgrade installs over v1.2.0 + v2.0.0 with data retained, this milestone)
- [x] Run `flutter analyze` and `flutter test` clean. (459 tests at D5.5)

## Bug severity

| Severity | Definition | Response |
|---|---|---|
| Blocker | Data loss, wrong money, crash on core flow | Fix before any other work |
| Critical | Core flow unusable, security issue | Fix in the same milestone |
| Major | Wrong behaviour with a workaround | Fix next |
| Minor | Visual or copy issue | Batch into polish |

## Coverage

Target 80%+ for domain and data layers. Widget coverage is behaviour-based; do not chase a number. Every business-rule change needs a test in the same commit.

## Documentation gate

`tool/docs_check.sh` runs locally and in CI. A milestone is not done until the check passes and `STATE.md` records the verification results.


## Cloud sync tests (2026-12-13)

- Server smoke (local Postgres + compiled API): login, wrong-password
  401, push customer+bill+payment with deliberately wrong client
  `paidPaise` → pull returns ledger-derived total; mutation replay
  dedupes to identical seqs; stale-baseSeq push returns conflict with
  the server copy; correct-version update accepted; CASH amount-pending
  rejected; refresh rotation + old-token reuse revokes the device.
- Client engine (`test/core/sync_engine_test.dart`, fake SyncApi +
  in-memory Drift): outbox drains and stamps server versions; remote
  change pulls down; conflict recorded with server copy applied;
  Keep-mine re-queues against the server version.
- Migration: schema v3→v4 covered by the hand-built v1/v2 migration
  tests opening with the v4 database plus guarded column adds.
- Live device QA: airplane-mode creates sync after reconnect (manual
  checklist in RELEASE runbook).

## Server & sync testing (2026-12-13)

- API smoke: `node server/scripts/smoke.mjs` with BASE_URL/OWNER_EMAIL/
  OWNER_PASSWORD env (login, push, derived totals, replay, conflict,
  rejection, refresh rotation/reuse). Runs against local compose or the
  published instabox URL.
- Local server test without Docker: throwaway Postgres from
  `/usr/lib/postgresql/16/bin` in /tmp (initdb + pg_ctl on port 5433),
  `npm run build` in server/, run `node dist/server.js` with
  DATABASE_URL (unix-socket form) + JWT_SECRET env, seed, smoke.
- Client engine tests (`test/core/sync_engine_test.dart`) use a fake
  SyncApi + in-memory Drift: drain, pull apply, conflicts, sweep,
  wipe-guard, activity/complaint sync, delete tombstone.
- Live device checklist for sync changes: sign in/out, airplane-mode
  create → reconnect syncs, second-device pull, conflict creation,
  RESET epoch on device A then sync on device B.
