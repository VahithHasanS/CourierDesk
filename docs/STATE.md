# Project State

Last updated: 2026-12-26 IST (ledger redesign complete)
Session: client-batch-2026-12-26
Phase: **2.0 — Desktop edition (Linux + Windows) shipped** on branch `feat/desktop` (tag `v2.0.0`, version 2.0.0+6, includes the Android build at the same version); Android v1.2.0 remains the rollback point and is protected by regression tests. D5.7 final docs audit complete.
Overall status: IN PROGRESS

## Current milestone

### Active: Desktop edition v2.0.0 (owner-approved 2026-12-13)

Spec [`DESKTOP.md`](DESKTOP.md) · executable board [`DESKTOP_TASKS.md`](DESKTOP_TASKS.md) · method [`AGENT_PLAYBOOK.md`](AGENT_PLAYBOOK.md).

Owner decisions: Windows PC **+** GitHub Actions verification · version **2.0.0+6** · **Tier 1 core** scope · hybrid design (Linear polish + Tally density) · native title bar, min 900×600 · Linux `.deb` + AppImage, Windows portable zip + Inno Setup · 10 desktop destinations (8 originally; Invoices + Remittance added in Phase 3) · PIN lock everywhere + Windows Hello on Windows.

Exit criteria:

- Desktop shell (custom rail, command bar, three-pane master–detail, remembered window) with command palette and full shortcut map.
- Virtualised bills/customers/shipments/money grids with saved views, multi-select and batch print/export/WhatsApp.
- Bill detail tabs and composer sheet on the same ledger; mobile behaviour unchanged (desktop changes additive).
- Desktop dashboard, reports with drill-down, settings, sync panel, auto-backup, notification centre, app lock.
- Linux and Windows builds + installers, CI green, full QA matrix, tag `v2.0.0`. (CI configured; the first Windows packaging run at the tag was still in progress at the D5.7 audit — see Verification.)
- No sync-protocol (wire machinery) change; schema moved v6→v8 and backup to v5 under ADR-036/Phase 4 (ADR-035 superseded in part); Android regression suite green.

### Prior milestone: Release-first v1.0 hardening (Phase 1.5), owner-approved 2026-12-11

Exit criteria:

- Payments ledger table (schema v2): every payment an auditable row; bill status derived from ledger sums; migration tested.
- Commission 25% (2500 bp) stored in settings, editable anytime, snapshotted per bill; settlements use the snapshot.
- A5 portrait PDF bill/invoice with amount in words, plus A5 statements; print/share from bill detail.
- Plain local-file backup (no password encryption): export file, restore-picker with preview, typed RESET.
- Notification engine: due-after-7-days, complaint follow-ups, backup nudge, weekly summary; quiet hours honoured.
- Signed release APK (v1.0.0) installs over previous version with data retained; manual QA checklist passed on the branch phone.
- `flutter analyze` clean; `flutter test` all pass; docs current; committed.

## v1.1 — Small/Bulk enhancements (Phase 1.1 tasks)

- Bills screen top tabs: "Small Bills" (existing list/entry) and "Bulk Bills" (with own filters).
- Small bill: optional string "Tracking ID" (e.g. `NKL637001`); render Code128 barcode on screen and in PDF.
- Bulk bill: same From segment; no To fields; same Parcel/money + Payment segments; add "No of documents" (1–5000, each = one booking); no tracking on creation; complete each document later.
- Customers: create with account type CASH/CREDIT; per-customer analytics (booking count, date-range search, complaints, tracking-stage counts booked/picked up/in transit/out for delivery/delivered).
- Reports: Booked by stats, Account Type stats, Payment Method stats, booking counts — clean graphs.
- CREDIT customers only: actual amount optional (may be set later); applies to Small and Bulk bills.
- Schema v3: `bills_table` + `kind` (default 'small'), `quantity` (default 1), `tracking_id` (nullable), `actual_known` (default 1); `actual_paise` stays non-nullable (0 while pending).
- New `bulk_documents_table`: id, bill_id, to_name, to_city, to_phone, to_pincode, to_address, tracking_id?, status (ShipmentStatus, default booked), created_at, updated_at.
- BackupCodec → v3 (new bill fields + `bulkDocuments`); v1/v2 still restore.
- Target version **1.1.0+4**, signed with existing keystore.
- Scope: Shipments stays small-bills only this release; bulk output is one bulk receipt PDF (not per-document invoices).
- Prior shipped decisions remain: money integer paise; status derived from ledger; per-bill commission snapshot (2500 bp); plain local JSON backup; A5 portrait PDFs; offline-first/no telemetry.

## Task board

| ID | Task | Status | Acceptance | Owner |
|---|---|---|---|---|
| P0-00 | Seed documentation from approved blueprint | DONE | All required docs exist, linked, seeded | build |
| P0-01 | OpenCode agents, commands, docs check | DONE | `/resume`, `/sync-docs`, docs-sync agent, check script work | build |
| P0-02 | Flutter scaffold, app id, dependencies, lint | DONE | `flutter analyze` clean, Android debug build succeeds | build |
| P0-03 | Design system: tokens, palettes, typography, themes | DONE | Light/dark/system + palettes + AMOLED preview | build |
| P0-04 | Adaptive shell and navigation | DONE | Bottom nav + FAB on phone, rail + two-pane on tablet, no overflow | build |
| P0-05 | First UI preview: onboarding, Home, Bill composer | DONE | Demo data screens run on Chrome and Android | build |
| P0-06 | Git initialisation and first commit | DONE | Clean commit of docs + scaffold + Phase 0 UI | build |
| P1-01 | Drift database, migrations, and seed data | COMPLETE | AppDatabase with 4 tables; codegen run; controllers persist every mutation; startup hydrates from SQLite; proven by test/core/database_test.dart | build |
| P1-02 | Customers CRUD and autocomplete | COMPLETE | Create/edit/search-select customer connected to Drift | build |
| P1-03 | Bill composer wired to database | COMPLETE | Save bill, validate, derive status with Booking ID field | build |
| P1-04 | Payments ledger and bill detail | COMPLETE | Partial payments, balance, status derived from ledger | build |
| P2-01 | Tracking timeline | COMPLETE | Manual statuses and shipment list with ShipmentStatus enum | build |
| P2-02 | Settlements and commission engine | COMPLETE | Weekly settlement, payable, commission rules (configurable rate) | build |
| P2-03 | Reports and exports | COMPLETE | Revenue, P&L, dues, customers, export with charts | build |
| P2-04 | Complaints and expenses | COMPLETE | CRUD, reminders, attachments | build |
| P3-01 | Backup, restore, import | COMPLETE (in-memory) | Export writes JSON backup to app documents; restore replaces records from it; CSV paste-import with preview; typed RESET clears all lists. File-picker restore + payments included in P15-03 | build |
| P3-02 | Security and app lock | COMPLETE | PIN + biometric, auto-lock timer | build |
| P3-03 | Notification reminders | COMPLETE | Due, follow-ups, backup | build |
| P3-04 | Polish, accessibility, golden tests | COMPLETE | Full QA matrix | build |
| P15-00 | Phase 0 checkpoint: verified baseline, docs reconciled, committed | COMPLETE | analyze clean, 75/75 tests, docs_check 0 warnings, baseline committed | build |
| P15-01 | Payments ledger (schema v2) + commission 25% editable + bill snapshot | COMPLETE | `bill_payments_table` ledger; paid totals derived from ledger sums; commission snapshot column + 2500bp backfill; v1→v2 migration test (test/core/migration_test.dart); 25% default editable in Settings/onboarding | build |
| P15-02 | A5 portrait PDF bill/invoice + statements (amount in words) | COMPLETE | `BillPdf` A5 portrait service (pdf+printing): bill with parties/shipment/amounts/status stamp/words/payments/signatures; dues + weekly settlement statements from Money; sample PDFs rendered to PNG and visually verified | build |
| P15-03 | Local-file backup v2: file-picker restore, payments + commission in backup | COMPLETE | Dated plain JSON exports (v2: payments ledger + snapshots via BackupCodec); restore via native file picker (latest-export fallback), validates content, previews counts including payments, then replaces bills+payments+customers+expenses+complaints; CSV file chooser added; v1 files still restore | build |
| P15-04 | Notification engine (dues, follow-ups, backup, weekly summary) | COMPLETE | flutter_local_notifications + pure ReminderPlanner (unit-tested rules incl. quiet hours); prefs persisted; permission requested on first enable; manifest receivers declared; re-planned on every startup; on-device delivery to verify in P15-05 QA | build |
| P15-05 | Signed v1.0.0 release | COMPLETE (build) | Keystore at ~/.courierdesk/keystore.jks (outside Git), release signing wired via git-ignored android/key.properties; app-release.apk v1.0.0+1 verified with apksigner (SHA-256 cb35b93b…); AGP 9.1.1 + compileSdk 37 + desugaring. On-device install + live QA PASSED 2026-12-11 (see Done) | build |
| P11-01 | Small/Bulk bill tabs on Bills screen | COMPLETE | Top segmented tabs Small/Bulk; each has own search, filters, FAB; no overflow at 320 px / 200% text | build |
| P11-02 | Tracking ID + Code128 barcode on small bills | COMPLETE | Optional Tracking ID field; Code128 on-screen and in A5 PDF; AWB stays the courier number | build |
| P11-03 | Bulk bills with No of documents | COMPLETE | "No of documents" 1–5000; From segment only; no To fields on creation; complete each document later | build |
| P11-04 | Customer account types + analytics | COMPLETE | CASH/CREDIT account type; per-customer booking count, date-range search, complaints, tracking-stage counts | build |
| P11-05 | Reports: source/account/payment-method breakdowns | COMPLETE | Donut cards from Insights slices; booking counts; pending exclusion from gross/commission | build |
| P11-06 | CREDIT actual amount optional / amount pending | COMPLETE | When actualKnown=false → status "Amount pending"; excluded from gross/commission until priced; "Set amount" action | build |
| P11-07 | Schema v3 + migration + bulk-doc DAO | COMPLETE | `kind`, `quantity`, `trackingId`, `actualKnown` columns; bulk_documents_table; v2→v3 migration tested | build |
| P11-08 | BackupCodec v3 round-trip | COMPLETE | v3 fields (kind/quantity/trackingId/actualKnown) round-trip; v1/v2 still restore | build |
| P11-09 | Responsive overflow @ 320 px / 200% | COMPLETE | All screens clean at 320 px width and 200% text scale, both orientations | build |
| C0 | Server skeleton on instabox (Compose Caddy+API+Postgres, published URL, systemd timers, keepalive) | COMPLETE | Stack healthy on box-663e0b; /healthz via published URL; timers enabled | build |
| C1 | Auth (closed signup, scrypt, JWT + rotating device refresh tokens, seed CLI) | COMPLETE | Login/refresh/reuse-revocation verified locally + through published URL | build |
| C2 | Sync protocol server (push/pull change feed, idempotency, conflicts, tombstones, epoch reset) | COMPLETE | Smoke: derived paid totals, replay dedupe, conflict w/ server copy, CASH-pending rejection | build |
| C3 | Client engine (schema v4 outbox/meta/conflicts, SyncCoordinator, dio client, secure storage) | COMPLETE | Fake-server tests: drain+versions, pull apply, conflict record, keep-mine | build |
| C4 | Cloud sync UI (login/status/conflicts screens, Home header state, More tile) | COMPLETE | Signed-out local behaviour unchanged; screens render in overflow matrix | build |
| C5 | Hardening + docs + signed APK | COMPLETE | Docs done (SYNC.md + mapped docs); 1.2.0+5 installed on SM A146B; live sign-in, first-sync sweep, payment round-trip verified. Incident (2026-12-13): first-sync pull wiped never-synced local test bills (CD-0002/CD-0003 + payments) — hardening shipped + regression test; owner to re-enter those two test bills | build |
| C6 | Sync analysis, indicators, periodic auto-sync | COMPLETE | Schema v5 sync_events; analysis section (pending by type + history); status strips on Bills/Customers; Home badge colours; 2-min periodic sync. Live-verified on SM A146B | build |
| D0 | Desktop foundation: branch, baseline, Linux toolchain, scripts, CI, handover docs | COMPLETE | `feat/desktop`; 134 tests green; Linux app builds + runs headless; `tool/check_env.sh --desktop` and `tool/verify.sh` pass; docs set written; CI workflow added | build |
| D1 | Desktop shell, platform ports, router, palette, shortcuts, theme | COMPLETE (D1.1–D1.10) | See [`DESKTOP_TASKS.md`](DESKTOP_TASKS.md) | build |
| D2 | Bills grids, saved views, batch actions, detail tabs, composer sheet, shipments | COMPLETE (D2.1–D2.9) | Ditto | build |
| D3 | Customers, complaints, money, reports, dashboard | COMPLETE (D3.1–D3.6) | Ditto | build |
| D4 | Settings, sync panel, auto-backup, notifications, app lock | COMPLETE (D4.1–D4.6) | Ditto | build |
| D5.2a | Desktop premium UI/UX pass: one page chrome, table style and card language | COMPLETE | Shared `DesktopWorkspaceHeader`/`DesktopSearchField` on all six workspaces; grid/settings/composer/detail polish; 392 tests + regenerated goldens; mobile unchanged | build |
| P3-UI-MOB | Phase 3 mobile UI + complaint upgrades | COMPLETE | Money Remit segment + RemittanceView; Bills Invoices segment + InvoicesMobileView (picker/preview/issue/detail print+share); complaint sheet customer autocomplete + raise-from-bill (mobile detail ×2 + desktop pane) | build |
| P3-UI-DESK | Phase 3 desktop UI: Remittance + Invoices destinations | COMPLETE | 10 rail destinations (Ctrl+1..9,0), two branches; period preview + create/print/delete; customer picker + invoice preview/issue/print; statements service + A5 PDFs unit-tested; live screenshots verified | build |
| P3-FOUND | Phase 3 foundations: schema v7, backup v5, sync + server entities | COMPLETE | remittances/invoices tables+DAO+controllers, BackupCodec v5, client sync cases, server migration 0003 + schemas; local PG smoke + production box deploy verified; UI next | build |
| P5-REL | D5.6 v2.0.0 release (tag, artifacts, checksums) | COMPLETE | 2.0.0+6 APK/.deb/AppImage built+checksummed, Windows via CI (first packaging run at tag in progress at D5.7 audit — not yet verified green); RELEASE.md record; tag v2.0.0 | build |
| P5-QA | D5.5 QA matrix (459 tests + device/packaging evidence) | COMPLETE* | matrix sheet with pass/waived rows; *windows runtime, printer, tablet-device, AT and Phase-4-on-phone rows waived/pending with reasons | build |
| P5-WIN | D5.4 Windows packaging (portable zip + Inno installer) | COMPLETE* | script + .iss + parcel .ico + CI packaging/upload; *installer compile lands on CI, runtime QA on owner PC | build |
| P5-LINUX | D5.3 Linux packaging (.deb + AppImage) | COMPLETE | tool/build_linux_packages.sh; both artifacts verified by extract/install/run on Ubuntu; new parcel icon (Android mipmaps regenerated too) | build |
| P4-CLI | Phase 4 client: role state, Users screen, staff locks, forgot-password | COMPLETE | session role persisted + isAdmin; Users & access screen (mobile + desktop category, admin-only); business profile read-only for staff; forgot flow (request → admin code → reset) | build |
| P4-SRV | Phase 4 server: roles, admin users, reset codes (migrations 0004+0005) | COMPLETE | requireAdmin guard, user CRUD + direct reset, admin-approved 6-digit codes (15m single-use), refresh returns role; local + production smoke verified | build |
| P3-SCROLL | Mobile Bills full-screen scroll | COMPLETE | _ListPane is one CustomScrollView (header sliver + lazy bill slivers); header scrolls away, list gets full height; verified on SM A146B (small + grid; bulk shares the pane) | build |
| P3-TRACK | Complaint tracking ID (manual + raise-from-bill) | COMPLETE | model + Drift v8 column, codec, sheet field + prefill, desktop Tracking column + detail line, mobile tile subtitle; server field + migration 0004 | build |
| P2-DASH | Phase 2: Dashboard banner, KPI deltas, activity feed | COMPLETE | Commission banner (mobile parity, pushes /more/business), deltas on all flow KPIs, real merged activity feed as hideable section | build |
| P2-COMPL | Phase 2: Complaints strip + richer rows | COMPLETE | Total/Open/Follow-up due/High priority/Logged this month strip; Overdue/Today follow-up cells; Description column; pane widened | build |
| P2-SHIP | Phase 2: Shipments funnel + SLA strip + Age column | COMPLETE | Moving/Out/Delivered/Oldest/Stuck strip, By-stage funnel panel (yields on short/high-scale windows), Age grid column with 7d danger tone | build |
| P2-REPORTS | Phase 2: Reports visuals parity (trend, aging, shares, top owing) | COMPLETE | Daily bookings bar chart, Dues aging breakdown panel, slice share bars + booking counts, Top owing customers card; responsive 4/2/1 card grid; drill-down unchanged | build |
| P2-MONEY | Phase 2: Money analytics parity (all four tabs) | COMPLETE | Dues aging-bucket strip, Payments collection-rate strip + method breakdown bars, Expenses strip + category bars, Settlement week strip (payable/commission/booked/pending); same metrics providers as mobile | build |
| P2-CUST | Phase 2: Customers booked-in date filter + stats strip | COMPLETE | All/This month/Last 30/Custom range by booking date; Customers/With dues/Credit/Bookings/Outstanding/Avg due strip (account+dues+date scope); shared DesktopStatsStrip + DesktopFilterMenuButton extracted, Bills rewired | build |
| P2-BILLS | Phase 2: Bills stats strip parity with mobile (small + bulk) | COMPLETE | Bills/Bookings/Gross/Collected/Due strip, kind+date+source scope, bulk documents-done cell; unit + widget tests; golden + live screenshot inspected | build |
| D5.2b | Desktop toolbar + grid polish: one-row filter chips, 36 px search field, grid panel + column fit | COMPLETE | Chips shrink-wrap/keyboard/semantics; search decorator paints full 36 px; grid panel with borders/scrollbars, columns fit or scroll (never ellipsise headers); pane/floor tuning on 5 workspaces; 407 tests + goldens with icons; screenshots inspected | build |
| D5 | Performance, accessibility, packaging, QA matrix, v2.0.0 | COMPLETE (D5.7 audit done; windows CI first packaging run pending result) | Ditto | build |
| CB-01 | Client batch: WhatsApp/SMS templates, capitals, phone redirect, Daily/Custom invoices, customer edit/delete, Reports custom range | COMPLETE | 476 tests pass; `tool/verify.sh` + `tool/desktop_check.sh` green; stored live-client data untouched (display-only capitals, opt-in edits) | build |

## Done this session

- Flutter project scaffolded (`courierdesk`, Android).
- Documentation system seeded.
- Business model, rules, screens and decisions captured.
- All 110 Flutter tests pass (core units + DAO persistence + widget tests + responsive overflow).
- `flutter build apk --debug` succeeds.
- Chrome web preview works with CourierDesk branding.
- Documentation validation script (`tool/docs_check.sh`) passes with 0 warnings.
- Git initialised and first commit created with docs + scaffold + Phase 0 UI.
- Drift database schema defined in `lib/core/database/app_database.dart` with 4 tables: Bills, Customers, Expenses, Complaints using `@DriftDatabase` annotation.
- Riverpod providers updated with database-backed controllers (BillsController, CustomersController, ExpensesController, ComplaintsController).
- All 110 Flutter tests pass; Drift codegen (`app_database.g.dart`) is generated and committed; analyze is clean.
- `tool/docs_check.sh` passes with 0 warnings.
- Physical device (SM A146B, Android 15): app launches successfully with Impeller backend and dynamic colour.
- Navigation bars properly detected at bottom of screen.
- Flutter Format and analysis run on all modified files.
- Customers CRUD operations implemented connected to Drift database.
- Search and filter functionality for customers working.
- **Booking ID field added to Bills table** (optional string) - added to database schema, Bill model, and demo data.
- All 10 demo bills updated with `bookingId: null` field.
- **Bill composer screen updated** with Booking ID field - TextEditingController and UI.
- `register()` method in `BillsController` updated to accept and preserve `bookingId`.
- `_save()` method in `BillComposerScreen` updated to pass `bookingId` to database.
- **Payments ledger and bill detail** - Payment recording and status derivation working.
- Payment status derived from ledger: 0 = Unpaid, partial = Pending, ≥actual = Paid.
- "Record payment" CTA on bill detail screen triggers payment sheet.
- **Tracking timeline** - ShipmentStatus enum implemented with 7 statuses.
- Manual status updates from bill detail screen working.
- "Update tracking" CTA triggers status sheet with all shipment statuses.
- **Settlements and commission engine** - Weekly settlement logic implemented.
- Commission rate configurable via SetupController (nullable `commissionRateBp`).
- Settlement calculation: commission = actualPaise × commissionRateBp / 10000.
- Remittance = actualPaise - commission.
- **Reports and exports** - Revenue, P&L, dues, customers reports with fl_chart visualizations.
- Period selector for report time ranges.
- Aging bucket analysis (how long bills have been outstanding).
- Top customers and sources breakdown.
- Export functionality for bills, customers, complaints, expenses.
- **Complaints and expenses** - CRUD operations connected to Drift database.
- Category enums for complaints (category) and expenses (rent, salary, fuel, packaging, internet, other).
- Priority levels for complaints (low, medium, high).
- Complaint status tracking (open, resolved).
- Follow-up dates for complaints.
- Expense tracking with amount, method, and notes.
- **Backup, restore, import** - Working on in-memory records: Export writes `courierdesk_backup.json` (bills/customers/expenses/complaints) to the app documents directory and shows the path; Restore reads it back with a confirm dialog; Import CSV pastes rows (preview → import, rupees→paise); Reset needs a typed `RESET` and clears all four lists plus selections.
- **Seed data wiped** - Providers start empty (`build() => const []`); Home activity/search no longer read `DemoData`. Empty states fixed to be scroll-safe at 320 px / 200% text (`EmptyState` wraps in a bounded scroll view; Money hero pill shortened to "Settled").
- **Notifications** - `POST_NOTIFICATIONS` declared in the manifest (it was missing, which blocks the Android 13+ toggle); Reminders screen now opens Android's per-app notification settings via a platform channel (`courierdesk/notifications`), since only the system can re-enable a blocked app.
- AppPreferences updated with backup-related constants and methods.
- **Security and app lock** - PIN code setup with biometric authentication.
- PIN code stored securely (hashed), with failed attempt counter and auto-lock timer.
- Biometric authentication using local_auth package (local only, no cloud).
- SecurityController added to Riverpod providers.
- Security state (locked/unlocked) observable via `securityProvider`.
- All 110 Flutter tests pass; `flutter analyze` reports no issues.
- **Live device QA passed on SM A146B (2026-12-11):** signed v1.0.0 installed (one-time uninstall of old debug build per owner choice); onboarding shows prefilled 25% with live example; created bill CD-2612-0001 (₹1,850/₹1,000) → Print bill rendered our A5 PDF in Android print preview → recorded ₹850 UPI → Paid/settled derived from ledger; force-stop relaunch retained data (commission ₹463 = 25%); Export wrote dated backup (1 bill, 2 payments) → file-picker restore preview → Reset (typed RESET) zeroed all counts → Restore brought the bill back → final reset left phone clean; Reminders toggled permission via real Android dialog → pill On + Monday 09:00 alarm visible in dumpsys. Findings fixed same-day (build +3, upgrade-installed + re-verified live): stale "never guesses rate"/"Encrypted backup" copy, home "Not set" commission zero-state, and Share backup file (share_plus clears cache/share_plus before copying — our copy now written to cache root; system share sheet verified with the JSON attached).
- **Signed v1.0.0 release build (P15-05):** keystore generated outside the repo (~/.courierdesk/keystore.jks, RSA-4096, 10000 days); passwords live only in git-ignored android/key.properties (WARNING: back up both — losing them means no updates). Gradle release signing reads key.properties with debug fallback only when absent. Bump: AGP 9.1.0→9.1.1, compileSdk 37 (flutter_local_notifications 23 + androidx.core require it; targetSdk unchanged), core-library desugaring 2.1.4. Version 1.0.0+1. `apksigner verify` passes (CN=PC-4 Courier Desk, SHA-256 cb35b93beebb…e8dc — full digest in RELEASE.md). Debug APK also builds.
- **Notification engine (P15-04):** `ReminderPlanner` (pure, unit-tested) plans dues (7 days after booking, tomorrow 09:00 if overdue), complaint follow-ups, next-Monday weekly summary and Sunday backup nudge, with 21:00–08:00 quiet-hours shifting; `NotificationService` (flutter_local_notifications v23, inexact alarms, Asia/Kolkata) schedules them and is re-planned on every startup; Reminders toggles now persist (`AppPreferences`), request the Android 13+ permission on first enable, show real On/Off state, and Save actually reschedules. Manifest gained boot-completed permission + scheduled-notification receivers per plugin docs.
- **Local backup v2 (P15-03):** serialization extracted to `BackupCodec` (unit-tested, incl. v1 files without snapshots); exports are dated plain JSON files (`courierdesk_backup_<stamp>.json`, version 2 with payments ledger) in app documents; restore opens the native file picker (latest-export fallback), validates content, previews counts including payments, then replaces bills+payments+customers+expenses+complaints; CSV import gained a file chooser alongside paste. Copy updated everywhere: no "encrypted" wording (ADR-016).
- **A5 PDF documents (P15-02):** `lib/core/documents/bill_pdf.dart` builds A5 portrait bills (header, From/To, shipment strip, charges/paid/balance, PARTLY PAID stamp, amount in words via Indian-system `Money.amountInWords`, payment history, signatures) and multi-page A5 statements. Bill detail gains Print/Share PDF (AppBar share now real); Money gains dues + weekly settlement statement printing. Sample bill/statement rendered to PNG and inspected — clean one-page layouts.
- **Payments ledger + commission snapshot (P15-01):** schema v2 adds `bill_payments_table` and `bills.commission_rate_bp`; migration backfills 2500 bp and one opening payment per paid bill; register/recordPayment write ledger rows and derive paid totals from their sums; Insights prefers the per-bill snapshot over the current setting; default rate is the owner-confirmed 25% (2500 bp), editable in onboarding/Settings.
- **Release-first plan approved by owner (2026-12-11):** commission 25% editable anytime (snapshotted per bill), A5 portrait PDF bills/statements with amount in words, plain local backup file (no password encryption), phone now / tablet future. See DECISIONS ADR-013..016.
- **v1.1 Small/Bulk implementation:** Bills screen top tabs Small/Bulk; Tracking ID + Code128 barcode on small bills; Bulk bills with No of documents; Customer account types + analytics; Reports breakdown cards; CREDIT actual amount optional/amount pending; Schema v3 + migration + bulk-doc DAO; BackupCodec v3 round-trip; All 110 tests pass; `flutter analyze` clean; docs updated; committed.
- **Tests updated:** migration_test.dart (v2→v3 + bulk-doc persist), bill_test.dart (kind/quantity/trackingId/actualKnown), insights_test.dart (bulk docs count as bookings, pending amounts excluded), backup_codec_test.dart (v3 bulk bill + tracking + pending round-trip), bill_pdf_test.dart (small bill with trackingId, bulk receipt with documents), widget_test.dart (bills screen tab switch), overflow_test.dart (bulk bills tab clean at 320/200%).

- **Cloud sync C0–C4 (2026-12-13):** backend deployed on instabox box-663e0b (Caddy+Fastify+Postgres via Compose, published URL, systemd boot/keepalive/backup timers, PC-cron watchdog every 25 min). Owner seeded (login file on box only). Client: schema v4 outbox, SyncCoordinator (push/pull/conflicts/refresh), secure token storage, Settings → Cloud sync UI with conflict resolution, Home header sync state. Server smoke + client fake-server tests green; live device sync QA in C5.

## Desktop done this session

### D0 foundation

- Branch `feat/desktop` created from `main` at `f5882f3`; `v1.2.0` tag kept as the known-good fallback.
- Baseline gate recorded: format 0 changed · analyze clean · 134/134 tests · docs 0 warnings.
- Linux desktop toolchain installed (GTK3, libsecret, libjsoncpp, libnotify, CUPS + gnutls/avahi, SQLite, GLU, Xvfb, ImageMagick, grim, gnome-screenshot); `flutter doctor` Linux toolchain ✓.
- Existing Android app builds and launches on Linux unchanged (`flutter build linux --debug`); headless run under Xvfb rendered the real UI. Evidence: [`evidence/desktop/d0-foundation.md`](evidence/desktop/d0-foundation.md) (screenshot `d0-baseline-xvfb-1440x900.png`).
- `pubspec.lock` committed (reproducible builds); `.gitignore` updated.
- `tool/versions.env`, `tool/check_env.sh`, `tool/verify.sh`, `tool/desktop_check.sh` added and passing.
- `tool/docs_check.sh` extended: desktop docs required, `node_modules`/`dist` excluded from link scanning (fixes the long-standing pino-README false failure).
- CI added (`.github/workflows/ci.yml`): gate, Linux release build + tarball, Windows release compile, Android debug build.
- Handover docs written: `DESKTOP.md`, `DESKTOP_TASKS.md`, `AGENT_PLAYBOOK.md`, `BUILD.md`, `DESIGN_SYSTEM_DESKTOP.md`, evidence template + index, `desktop-builder` agent, `/desktop` command.
- **CI is live and green.** First run failed on two runner issues, fixed in `bdd13d6`: `PUB_CACHE` was inside the workspace (the docs link scan then walked pub packages) and the Windows runner had no `unzip` for `subosito/flutter-action`. Second run: gate, Linux release build, **Windows desktop compile** and Android debug all pass.

### D1.1 platform ports

- `lib/core/platform/` added: `AppPlatform` capability flags (Android/iOS/Linux/Windows/macOS/web/unknown), `WindowBounds` + `WindowService` contract, `ShareService`, `FileSaveService`, `NotificationsPort`, `SecureStoragePort`, `LockService`, and Riverpod providers. No screen, controller, DAO or router changed; no `dart:io` in shared domain code.
- Capabilities were checked against resolved package sources: `share_plus` 13.3.1 cannot attach files on Linux; `flutter_local_notifications_linux` 9.0.0 has no scheduling API (so Linux needs the in-app scheduler); `file_picker` 13.6.1 `saveFile` takes bytes and returns a `Uri?`; `flutter_secure_storage` 11.2.0 has Linux/Windows implementations but still needs a running keyring.
- Tests 134 → **175** (41 new platform tests). Web release build still compiles. Evidence: [`evidence/desktop/d1.1-platform-ports.md`](evidence/desktop/d1.1-platform-ports.md).

### D1.2 window management

- `window_manager` 0.5.2 + `screen_retriever` added (pinned: 0.6+ moved to the `nativeapi` FFI layer and 0.7 needs Flutter ≥ 3.50).
- `lib/core/platform/window_service_io.dart` (real service), `window_service_stub.dart` (web) and `window_service_factory.dart` (conditional export) so the `dart:io` import chain never reaches a browser build. `WindowService.restore` gained an optional `screen` and a new `observeGeometry`, so geometry is saved when the user moves/resizes instead of being polled.
- `main.dart` restores saved geometry before the first frame (default 1280×800 centred, floor 900×600), persists geometry changes and overrides `windowServiceProvider`. A desktop-only "Window and layout" reset hook was added to the More screen (absent on phones).
- Min-size hint is applied after `show()` because GDK drops pre-realise geometry hints (proved with `xprop`).
- Measured on Xvfb (no WM): first run `1280x800+160+100`; user move to `1100x700+120+90` saved and restored on relaunch; oversized saved bounds (3000×2000 at 5000,5000) clamped to `1600x1000+1480+880`; reset returns to centred `1280x800`. Evidence: [`evidence/desktop/d1.2-window-management.md`](evidence/desktop/d1.2-window-management.md).
- Tests 175 → **186**. Windows runtime still not verified (compile only).

### D1.3 desktop shell

- `lib/app/shell/desktop/`: `DesktopShell` (rail + top command bar + content), `DesktopRail` (grouped, extended at ≥1400 px and text scale ≤1.3, icon-only otherwise, badges, sync footer), `DesktopTopBar` (breadcrumbs, search trigger, sync chip, notifications, theme, account), `DesktopBreadcrumbs` and the `DesktopDestination` model with the eight desktop destinations.
- `DesktopSizes` tokens added to `app_tokens.dart` (mobile `Sizes` untouched). A minimal command palette (`lib/core/command_palette/`) makes the search trigger and `Ctrl+K` real; D1.6 replaces its filter with the fuzzy matcher and indexes records.
- `router.dart` selects `DesktopShell` on desktop platforms and keeps `AdaptiveShell` for Android. A documented D1.3 bridge maps the existing five branches onto the rail; D1.4 replaces it with the desktop router.
- Tests 186 → **209** (5-size overflow matrix, 900 px at text scale 2.0, rail modes, palette keyboard paths, breadcrumbs, theme menu, Android shell regression). Screenshots light/dark at 900/1280/1920 from Xvfb. Evidence: [`evidence/desktop/d1.3-desktop-shell.md`](evidence/desktop/d1.3-desktop-shell.md).

### D1.4 desktop router

- `lib/app/router_desktop.dart` (ADR-026): onboarding, an eight-branch `StatefulShellRoute` inside `DesktopShell` (home, bills, customers, money, reports, shipments, complaints, settings) and every pushed route the app uses (`/bills/new`, `/bills/:billId`, `/customers/:customerId`, `/more/*`).
- `routerProvider` selects by `appPlatformProvider`; the mobile router was moved into `buildMobileRouter` with its routes unchanged.
- `BillsScreen` gained an additive `initialView` so the Shipments destination opens the Shipments segment (mobile keeps the default).
- One navigation entry point in the shell: a location naming a destination switches branch, anything deeper is pushed.
- Tests 209 → **213**: all eight destinations open their screen, deep links resolve, bulk composer kind. Evidence: [`evidence/desktop/d1.4-desktop-router.md`](evidence/desktop/d1.4-desktop-router.md).

### D1.5 master–detail scaffold

- `MasterDetailScaffold` (`lib/core/widgets/desktop/`): one pane below 1000 px (the caller pushes the detail, as mobile does), list + detail above it, optional third aside column at ≥1800 px.
- Splitter with an 8 px hit area: mouse drag, arrow keys (16 px, 48 px with Shift/Ctrl), Home/End limits, double-click reset; width persisted per screen in `UiPreferences` (`desktop.split.<screen>`). Clamped so the detail keeps ≥420 px and the list stays 360–560.
- Closing the detail returns focus to the list.
- Bills and Customers now share it instead of hard-coded widths; `wide` is computed from the pane width (shell rail excluded) so selection and visible panes agree.
- Tests 213 → **232** (layout modes, drag/keyboard/persistence/clamping, focus, plus an integration check that both screens render it). Evidence: [`evidence/desktop/d1.5-master-detail.md`](evidence/desktop/d1.5-master-detail.md) with measured divider positions before/after drag and after relaunch.

### D1.6 command palette

- `matcher.dart`: fuzzy ranking (exact > prefix > word boundary > substring > subsequence) across label, subtitle and hidden keywords (phone, tracking id, AWB), with group order preserved.
- `index.dart`: `CommandIndex`/`buildCommandItems` index the eight destinations, bills, customers, complaints and expenses (newest first, capped per group) plus actions. It reads the existing providers only — no network, no second copy of the data.
- Recent commands are stored in `UiPreferences` (`desktop.palette.recent`) and shown first on an empty query; running a command records it.
- Tests 232 → **250** (matcher ranking bands, keyword hits, group order, recents; index coverage with real Bill/Customer objects, exact bill no/tracking/phone ranking first, caps). Evidence: [`evidence/desktop/d1.6-command-palette.md`](evidence/desktop/d1.6-command-palette.md).

### D1.7 shortcuts and help

- `shortcuts.dart`: typed intents plus one registry (`kDesktopShortcuts`) that drives both the `Shortcuts` map and the help sheet, so help can never advertise an unwired key. `shortcutConflicts()` is asserted empty by tests.
- Bindings: `Ctrl 1–8` destinations, `Ctrl K` search, `Ctrl /` help, `Ctrl N` new bill, `Ctrl ⇧ N` bulk, `Ctrl P` print selected bill, `Ctrl E` edit selected, `Delete` delete selected (confirmation), `Ctrl R` sync now.
- Text safety: the Delete action is disabled while an `EditableText` has focus, so it keeps deleting characters; `Ctrl K`/`Ctrl /` stay available while typing.
- `shortcut_help_sheet.dart`: grouped `Ctrl+/` dialog generated from the registry.
- `confirmDeleteBill` gained `popOnSuccess` so the shell reuses it without popping the shell.
- Tests 250 → **264** (registry conflicts, ids, coverage, hints; help open/close, destination digits, composer, Delete without selection, Delete ignored while typing). Evidence: [`evidence/desktop/d1.7-shortcuts-help.md`](evidence/desktop/d1.7-shortcuts-help.md).

### D1.8 theme and density

- `lib/app/theme/desktop_theme.dart`: a `DesktopTheme` extension (hover/pressed/selected surfaces, focus ring, table header, row divider, 36/44 px rows, 32/36 px controls, dense type scale 28/22/18/15/13/11, tabular figures) and `withDesktopTheme()` which layers scrollbar, tooltip, menu, dialog, data-table, divider, selection and list-tile themes on the shared palette.
- Applied in `app.dart` only on desktop platforms; the mobile theme is unchanged.
- Density uses the existing compact/comfortable setting for both Material density and the desktop metrics.
- Tests 264 → **267**: WCAG contrast for all 21 palette × light/dark × AMOLED combinations (worst text 6.43:1, worst UI 4.23:1), extension wiring and the dense type scale. Screenshots: light/Indigo, dark/Emerald, AMOLED/Ocean (+ palette open). Evidence: [`evidence/desktop/d1.8-theme-density.md`](evidence/desktop/d1.8-theme-density.md).

### D1.9 tests and mobile regression

- Shell goldens at 1024×700, 1280×800 and 1440×900 (`test/desktop/desktop_golden_test.dart`) with the real fonts loaded and a deterministic content fixture; regenerate only deliberately with `--update-goldens`.
- Full suite **270/270** (58 in `test/desktop`), including the unchanged mobile widget/overflow/DAO/sync suites.
- `flutter build apk --debug` succeeds locally (189 s), and the mobile shell files (`adaptive_shell.dart`, `brand_mark.dart`) are byte-identical to `main`; the changed mobile files are additive and listed in the evidence.
- Evidence: [`evidence/desktop/d1.9-tests-regression.md`](evidence/desktop/d1.9-tests-regression.md).

### D1.10 D1 milestone close

- All D1 tasks (D1.1–D1.9) are DONE with evidence linked from [`DESKTOP_TASKS.md`](DESKTOP_TASKS.md).
- Final gates: `tool/verify.sh` PASSED (270/270 tests, docs 0 warnings) and `tool/desktop_check.sh` PASSED (Linux debug build + headless smoke, clean startup log).
- D1 delivered: platform capability ports, remembered window, the eight-destination desktop shell, the desktop router, master–detail with a persisted splitter, the command palette, the shortcut registry + help, the desktop theme layer, and shell goldens.

## Desktop done this session

### D2.1 desktop data grid

- `DesktopDataGrid` (`lib/core/widgets/desktop/data_grid/`) on `two_dimensional_scrollables` (ADR-028): virtualised rows and columns, sticky header, pinned first column, sort, resize, menu-based reorder/hide, caller-owned selection, keyboard navigation, hover actions + context menu, skeleton/empty/error states.
- Column layout and sort persist per grid in `UiPreferences` (`desktop.grid.<key>`); corrupt values fall back to defaults.
- Single-click selection is immediate (double click is detected by click timing, not `onDoubleTap`, which would delay every click).
- Tests 270 → **290**. Measured virtualisation: 186 cells built on the first frame of 10 000 rows × 6 columns (0.3 %), 420 after an 8 000 px scroll. Evidence: [`evidence/desktop/d2.1-data-grid.md`](evidence/desktop/d2.1-data-grid.md).

### D2.2 Bills grid

- `BillsDesktopWorkspace` (`lib/features/desktop/bills/`): Small/Bulk tabs, search, date/source/payment/bulk filters, live summary, and the `DesktopDataGrid` with bill no, date, customer, route, account, documents (bulk progress), amount, paid, due, status, tracking, AWB and source.
- Row actions (print, WhatsApp when eligible, edit, delete with confirmation) on hover and in the context menu; the existing `BillDetailView`/`BulkBillDetailView` in the master–detail pane.
- Amount-pending bills are excluded from the totals and counted separately.
- The Bills branch of the desktop router now hosts this workspace; mobile `BillsScreen` is untouched.
- Tests 290 → **298**. Screenshot with seeded demo data: [`evidence/desktop/d2.2-bills-grid.md`](evidence/desktop/d2.2-bills-grid.md).

### D2.3 saved views

- `BillsSavedView` + `BillsSavedViewsController` (`lib/features/desktop/bills/bills_saved_views.dart`): a view stores search, date preset (with a custom range), source, payment/bulk filter, the Small/Bulk tab and a snapshot of the grid layout (order, widths, hidden columns, sort).
- Applying a view restores all of it (filters, tab, grid remount); saving with an existing name replaces it; rename/delete live in "Manage views".
- Persisted locally in `UiPreferences` (`desktop.views.views.bills`); **not synced** (the sync protocol only carries business records).
- Tests 298 → **306**. Evidence: [`evidence/desktop/d2.3-saved-views.md`](evidence/desktop/d2.3-saved-views.md).

### D2.4 batch action bar

- `BillsBatchBar` above the master–detail when more than one bill is selected: count, Print (one A5 statement for the selection), Export CSV (native save dialog via `FileSaveService`), WhatsApp (eligible only, with a summary before opening), Copy IDs, Clear and Delete (count confirmation, existing cascade delete).
- No bulk money edits; the bar never touches payments.
- Tests 306 → **311**. Evidence: [`evidence/desktop/d2.4-batch-actions.md`](evidence/desktop/d2.4-batch-actions.md).

### D2.5 bill detail pane

- The detail sections are now public reusable widgets (`BillMoneySection`, `BillPaymentsSection`, `BillActivitySection`, …) composed identically by the mobile detail; a fix reaches both platforms.
- `BillDetailPane`: sticky header (bill no, status, actions for payment/print/share/WhatsApp/edit/delete) and Overview / Payments / Documents / Activity tabs, hosted in the Bills workspace detail pane.
- Tests 311 → **312**. Screenshot of the real app: [`evidence/desktop/d2.5-bill-detail-pane.md`](evidence/desktop/d2.5-bill-detail-pane.md).

### D2.6 composer sheet

- `showBillComposerSheet` (`lib/features/desktop/bills/bill_composer_sheet.dart`): right-side sheet 560–760 px wide, full height, radius on the leading edge, slide + fade.
- The composer gained an `embedded` mode: compact header with close, `Ctrl+Enter` save, `Ctrl+Shift+Enter` save & new, dirty-close confirmation (Keep editing / Discard) and per-kind draft autosave with a restore banner (`UiPreferences`, `desktop.draft.*`). Mobile keeps the full-screen composer presentation unchanged (the sheet mode is opt-in).
- New bill and Edit in the Bills workspace use the sheet.
- Tests 312 → **317**. Screenshot: [`evidence/desktop/d2.6-composer-sheet.md`](evidence/desktop/d2.6-composer-sheet.md).

### D2.7 shipments grid

- `ShipmentsDesktopWorkspace` (`lib/features/desktop/shipments/`): small bills only, stage chips with counts, search (AWB, tracking, customer, phone), the tracking grid (AWB, tracking id, status pill) with update/edit actions, and the bill detail pane beside it.
- Status updates go through the existing tracking sheet → `updateTracking`, which also records activity; the router's Shipments branch hosts the workspace (mobile keeps its Bills segment).
- Tests 317 → **323** on a real in-memory Drift database (activity is persisted). Evidence: [`evidence/desktop/d2.7-shipments-grid.md`](evidence/desktop/d2.7-shipments-grid.md).

### D2.8 tests, goldens and performance

- The Bills filter was extracted into a pure `filterDesktopBills(...)` so the NFR budget is measured on the filter, not on debug-mode framework overhead.
- Measured: **8.09 ms** median for 10 000 bills (budget 100 ms), ~20 ms mount, ~40 ms scroll, and the grid builds 186 cells on the first frame of 10k rows.
- Bills workspace golden at 1440×900 with the real fonts, plus 3 performance tests. Tests 323 → **327**. Evidence: [`evidence/desktop/d2.8-tests-goldens-performance.md`](evidence/desktop/d2.8-tests-goldens-performance.md).

### D2.9 D2 milestone close

- All D2 tasks (D2.1–D2.8) are DONE with evidence linked from [`DESKTOP_TASKS.md`](DESKTOP_TASKS.md).
- Final gates: `tool/verify.sh` PASSED (327/327 tests, docs 0 warnings) and `tool/desktop_check.sh` PASSED (Linux debug build + headless smoke, clean startup log).
- D2 delivered: the desktop data grid, the Bills workspace, saved views, batch actions, the tabbed bill detail, the composer sheet and the shipments workspace.

### D3.1 customers desktop

- `CustomersDesktopWorkspace` (`lib/features/desktop/customers/`): summary (customers, with dues, outstanding), search, account chips, "Only dues", New customer, the customers grid (name, phone, city, account, bookings, outstanding, last booking) with WhatsApp/copy actions, and `CustomerDetailView` (analytics, date range, stages) beside it.
- Compact widths (< 1000 px) now open the detail page on selection in the Bills, Customers and Shipments workspaces (previously nothing happened).
- Tests 327 → **333**. Evidence: [`evidence/desktop/d3.1-customers-desktop.md`](evidence/desktop/d3.1-customers-desktop.md).

### D3.2 complaints desktop

- `ComplaintsDesktopWorkspace` (`lib/features/desktop/complaints/`): summary, search, status chips with counts, the complaint grid (date, customer, category, priority, status, follow-up, bill), and the detail with the mobile transitions (start follow-up, reopen, resolve). Below 1000 px the detail opens in a dialog.
- `rescheduleReminders` extracted from `main.dart` and called after every complaint change, so follow-up dates feed the reminder plan.
- Fixed a real lifecycle bug in the mobile complaint sheet: its controllers were disposed while the exit animation was still rebuilding (they now dispose with the sheet's widget).
- Tests 333 → **339**. Evidence: [`evidence/desktop/d3.2-complaints-desktop.md`](evidence/desktop/d3.2-complaints-desktop.md).

### D3.3 money desktop

- `MoneyDesktopWorkspace` (`lib/features/desktop/money/`) with four tabs: Dues (grid, aging, total, A5 statement, record payment), Payments (ledger joined to bills, method split, CSV export), Expenses (totals by category, mobile sheet), Settlement (7-day and all-time booked/commission/remittance with amount-pending and missing-rate notes).
- Commission uses each bill's snapshot, falling back to the current rate; amount-pending bills never inflate a total.
- Tests 339 → **344**. Evidence: [`evidence/desktop/d3.3-money-desktop.md`](evidence/desktop/d3.3-money-desktop.md).

### D3.4 reports desktop

- `ReportsDesktopWorkspace` (`lib/features/desktop/reports/`): period chips incl. a custom range, six KPI cards from `BusinessMetrics`, tappable breakdowns (booked by, account, payment method) that drill the bill table down, and CSV (exact table rows) / A4 PDF report export.
- Numbers come from the same `Insights` helpers as the mobile reports, so they cannot diverge.
- Tests 344 → **349**. Evidence: [`evidence/desktop/d3.4-reports-desktop.md`](evidence/desktop/d3.4-reports-desktop.md) with a real CSV export.

### D3.5 desktop dashboard

- `DashboardDesktopWorkspace` (`lib/features/desktop/dashboard/`): KPI strip from `BusinessMetrics` with the month-over-month delta, a 14-day booked-value bar chart, Needs attention (dues, complaints, amount-pending), Health (sync state + offline-first note) and quick actions.
- Every section can be hidden from Customise; the choice persists in `UiPreferences` (`desktop.dashboard.hidden`) and is never synced.
- Tests 349 → **353**. Evidence: [`evidence/desktop/d3.5-dashboard-desktop.md`](evidence/desktop/d3.5-dashboard-desktop.md) with a real-app screenshot.

### D3.6 D3 tests and close

- Customers workspace golden at 1440×900 added to the golden set.
- Final gates: `tool/verify.sh` PASSED (354/354 tests, docs 0 warnings) and `tool/desktop_check.sh` PASSED (Linux debug build + headless smoke, clean startup log).
- D3 delivered: Customers, Complaints, Money, Reports and Dashboard desktop workspaces, each hosted by the desktop router while mobile keeps its own screens. The only mobile-side changes were the complaint sheet's controller lifecycle fix and the shared `StatusPill` constructors (D3.2); mobile screens keep their existing presentation.

### D4.1 settings desktop

- `SettingsDesktopWorkspace` (`lib/features/desktop/settings/`): an eight-category shell (Appearance, Business profile, Cloud sync, Backup & import, Reminders, Window & layout, Diagnostics, About). The first six host the existing settings screens unchanged, so every setting stays reachable.
- Window & layout: remembered geometry, Reset window, Reset layout (clears every desktop layout memory after a confirmation) and Open data folder through the platform port.
- Diagnostics: platform, paths, counts and sync state with a Copy button (no customer data).
- Tests 354 → **360**. Evidence: [`evidence/desktop/d4.1-settings-desktop.md`](evidence/desktop/d4.1-settings-desktop.md).

### D4.2 sync panel

- `SyncActivityPage` (`lib/features/desktop/settings/`): current sync state, pending uploads by entity, the conflict inbox with Keep mine / Use cloud, recent sync events and Sync now. Added as a Settings category beside Cloud sync (sign-in/password stay there).
- Reads the existing engine only: no protocol, server or sign-in change.
- Tests 360 → **362**. The live desktop↔phone round-trip remains an owner QA step (needs the phone and the pilot account). Evidence: [`evidence/desktop/d4.2-sync-panel.md`](evidence/desktop/d4.2-sync-panel.md).

### D4.3 auto-backup

- `BackupService` (`lib/core/backup/backup_service.dart`) extracted from the data screen: payload building, file writing, listing, retention pruning, tolerant parse and apply. The mobile data screen now delegates to it.
- `AutoBackupHost`: at startup and every 30 minutes while the app is open (desktop), writes an automatic backup when the last one is 24 h old, prunes to the retention count (never touching manual exports) and records the time. Backups cannot run while the app is closed; the UI says so.
- Settings → Auto-backup: toggle, retention (5/10/20/50), Back up now, Restore from file, the file list with per-file restore and a preview before replacing anything.
- Drag-and-drop restore is **blocked**: `desktop_drop` 0.8 needs `dbus ^0.7` (connectivity_plus needs ^0.8) and 0.9 needs Flutter ≥ 3.47.7. The file picker covers restore until the Flutter upgrade.
- Tests 362 → **371**. Evidence: [`evidence/desktop/d4.3-auto-backup.md`](evidence/desktop/d4.3-auto-backup.md).

### D4.4 notifications

- `InAppReminderHost` (`lib/core/notifications/in_app_scheduler.dart`): on platforms without OS scheduling (Linux) it re-plans every 30 s while the app is open and shows items that became due in the last 5 minutes, never repeating one this session or one older than the last recorded firing. Windows and Android keep native scheduling.
- `NotificationService.showNow` for immediate notifications (Linux included); quiet hours are honoured by the planner that sets the times.
- The notification centre (bell) now lists the planned reminders with their times, above the Reminders entry.
- Tests 371 → **376**. Evidence: [`evidence/desktop/d4.4-notifications.md`](evidence/desktop/d4.4-notifications.md).

### D4.5 app lock

- `PinLockService` (`lib/core/security/`): PBKDF2-HMAC-SHA256 PIN hash with a random salt and 120k iterations, constant-time compare, persisted attempts with a capped exponential backoff, and biometric unlock only where the platform has it.
- `AppLockGate` locks on the very first frame at launch (mirror flag; the hash stays authoritative) and after the idle timeout; touch/key input resets the timer. `AppLockPage` (Settings → App lock) sets/changes/removes the PIN, offers biometrics on Windows, and chooses the idle timeout.
- Linux is PIN only (no biometric implementation); Windows adds Windows Hello through `local_auth_windows`.
- Docs that claimed a shipped mobile app lock are corrected: it is a UI gate, and the database file itself is not encrypted.
- Tests 376 → **389** (9 unit + 4 widget). Evidence: [`evidence/desktop/d4.5-app-lock.md`](evidence/desktop/d4.5-app-lock.md).

### D5.2a premium UI/UX pass

- New shared page chrome in `lib/core/widgets/desktop/`: `DesktopWorkspaceHeader` (large title, one muted summary line, right actions, optional toolbar, bottom hairline) and `DesktopSearchField` (sunken, leading glyph, clear only with text, theme focus ring). Bills, Customers, Complaints, Shipments, Reports and Money compose both; their old per-screen headers and extra dividers are gone.
- `desktop_theme.dart` refined: panel surface/border/shadow tokens, calmer dense type, table header/row dividers, dialog/menu/tooltip/snackbar/card/tab styling. The grid adds a 3 px selected accent, a primary tint on the focused row and a boxed empty state; the master–detail splitter uses the panel hairline.
- Shell: gradient rail with hairline border and a calmer selected pill, elevated top bar, current-page breadcrumb pill; dashboard keeps the single gradient hero with icon-chip KPI tiles; Reports/Dashboard share the card language; Settings has a restyled rail; the command palette, composer sheet and bill-detail tabs share the same elevation/metrics.
- Structural tests: `test/desktop/workspace_chrome_test.dart` (3) plus a Bills-workspace assertion that the shared chrome is composed. Goldens at 1024×700/1280×800/1440×900 + Bills/Customers 1440×900 regenerated deliberately; copied into [`evidence/desktop/d5.2a-ui-ux-pass.md`](evidence/desktop/d5.2a-ui-ux-pass.md).
- Gates: `tool/verify.sh` PASSED (392/392 tests, docs 0 warnings); `flutter analyze` clean. Mobile presentation is untouched.
- Honest limit: no hand-inspected screenshots this session (model cannot read images; X11 capture of the GL window returned mostly white). Owner screenshots remain the visual authority.

### D5.2b toolbar and grid polish

- **Filter chips** — new shared `DesktopFilterChip` (`lib/core/widgets/desktop/desktop_filter_chip.dart`) replaces the per-screen `_Chip`/`_StageChip` widgets on Customers, Complaints, Reports and Shipments. Root cause of the stacked full-width filter bars: `Container(alignment:)` inside a `Wrap` expands to the run width; the new chip shrink-wraps with `Align(widthFactor: 1)` and uses `DesktopTheme.controlHeight` (36 px) so chips, search and buttons read as one control family. Selection is signalled by weight + border width as well as colour; Tab/Enter/Space activate it; the visible label is `ExcludeSemantics` so screen readers hear it once (was "Credit\nCredit").
- **Search field** — `DesktopSearchField` decorator painted ~17 px inside its 36 px box (`isDense` + zero vertical `contentPadding` trap, proved with a colour probe). Vertical padding is now derived from `controlHeight`; measured 36 px in screenshots, matching neighbouring chips/buttons on all six workspaces.
- **Grid panel + column fit** — the grid now sits in a real panel (`surface`, `Radii.md`, `panelBorder`, soft shadow, clip) with overlay scrollbars. Column auto-fit: header floor `label.length * 7 + 36` (clamped) + per-column content floors (`minWidth` in each workspace); widths scale to fill the pane when the floors fit, otherwise the user's widths are kept and the table scrolls — headers are never ellipsised. The horizontal scrollbar only renders when the fit refused (fit mode fills the viewport exactly, so a permanent bar had nothing to scroll).
- **Pane/floor tuning** — Customers `580/860/820` (+ phone floor 96), Complaints `560/820/760`, Bills `560/780/680`, Shipments `560/1100/1000` with `detailMin 310`. Shipments now shows bill no, date, customer, route, AWB, tracking and status with zero truncation at 1600×1000; Customers shows all seven columns and full phone numbers at 1440×900 with no scrollbar bar; Bills (13 columns) scrolls by design.
- **Empty cells** — Money/Reports/Shipments customer cells show `—` when empty, matching Bills.
- **Golden fonts** — `test/desktop/golden_fonts.dart` loads MaterialIcons from the Flutter SDK cache (`FLUTTER_ROOT`-derived) alongside Inter/PlusJakartaSans, so goldens render real icons instead of tofu boxes; all five goldens regenerated deliberately.
- Tests 392 → **407** (`desktop_filter_chip_test` 4, grid `column fitting` 3, plus updated suites). `tool/verify.sh` and `tool/desktop_check.sh` PASSED. Screenshots captured under Xvfb `:98` and visually inspected this session (the earlier "model cannot read images" limit no longer applies).

### Phase 2 — Bills stats strip (desktop/mobile parity)

- New `BillsStatsStrip` above the desktop Bills grid: Bills, Bookings, Gross, Collected, Due (+ Documents done on the bulk tab, + Amt pending when > 0). Aggregation mirrors mobile exactly (bookings = documents; collected = all paid; gross/due priced-only). Scope = kind + date + source — search/payment chips never move the strip (tested).
- One semantics summary for the whole strip; tabular figures; cells scale down so 900 px / text scale 2.0 stays clean. Golden regenerated and inspected ([evidence](evidence/desktop/p2-bills-stats-strip.md)).

### Phase 2 — Customers date filter + stats strip

- Booked-in range filter (All / This month / Last 30 days / Custom picker) matching ≥1 booking in window; stats strip (Customers, With dues, Credit a/c, Bookings, Outstanding, Avg due) scoped to account+dues+date, search-independent. Header subtitle stays whole-book.
- Shared `DesktopStatsStrip` + `DesktopFilterMenuButton` extracted to `lib/core/widgets/desktop/`; Bills rewired (golden diff = filter-button surface token only, inspected). Evidence: [p2-customers-stats-strip.md](evidence/desktop/p2-customers-stats-strip.md).

### Phase 2 — Money analytics parity

- Dues: aging-bucket strip (mobile bucket labels via `Insights.aging`). Payments: collected/this-month/collection-rate strip + `MoneyBreakdownPanel` share bars by method. Expenses: strip + category bars. Settlement: week strip (payable/commission/booked/pending) over the existing cards; `—` when no rate is set.
- Old ellipsised one-line toolbar joins are gone. Evidence: [p2-money-analytics.md](evidence/desktop/p2-money-analytics.md) (live screenshots of three tabs + expenses verified).

### Phase 2 — Reports visuals parity

- Daily bookings chart (mobile day-count mapping), Dues aging panel, breakdown slice share bars with booking counts, Top owing customers card; layout is a responsive card grid instead of the old horizontal scroll strip. `DesktopBreakdownPanel` promoted to core (Money rewired). Evidence: [p2-reports-visuals.md](evidence/desktop/p2-reports-visuals.md).

### Phase 2 — Shipments funnel + SLA

- Movement strip (Moving/Out for delivery/Delivered/Oldest waiting/Stuck 7d+), By-stage funnel panel with count formatter (hidden below 760 px height or text scale > 1.5), Age column in the grid. Evidence: [p2-shipments-funnel.md](evidence/desktop/p2-shipments-funnel.md).

### Phase 2 — Complaints strip + richer rows

- Stats strip (Total/Open/Follow-up due/High priority/Logged this month), Today/Overdue-Nd follow-up cells with danger tone, Description column. Evidence: [p2-complaints-stats.md](evidence/desktop/p2-complaints-stats.md).

### Phase 2 — Dashboard upgrade (Phase 2 complete)

- Commission banner when no rate is set, month-over-month deltas on Collected/Commission KPIs, and a real recent-activity feed (mobile's is an empty stub) as a hideable section. Evidence: [p2-dashboard-upgrade.md](evidence/desktop/p2-dashboard-upgrade.md).
- **Phase 2 is COMPLETE** (Bills, Customers, Money, Reports, Shipments, Complaints, Dashboard — all screenshot-verified).

### Phase 3 — foundations (schema v7 data layer)

- Remittances + invoices end-to-end below the UI: Drift v7 tables/DAO/controllers, BackupCodec v5, client sync drafts/apply/delete, server migration 0003 + entity schemas. Local PostgreSQL smoke: push/pull/delete round-trip accepted. ADR-036 recorded. Evidence: [p3-foundations.md](evidence/desktop/p3-foundations.md). Server migration 0003 DEPLOYED + verified 2026-12-14; desktop UI followed.

### Phase 3 — desktop UI (Remittance + Invoices destinations)

- Rail/router grow 8 → 10 destinations (Invoices after Bills, Remittance after Money; Ctrl+9/Ctrl+0). Remittance: Today/This week/This month/Custom preview strip → frozen statement → grid + detail with print/delete. Invoices: customer menu (billable customers only) + period presets → preview strip → auto-numbered issue → grid + line detail with print. Pure builders in `Statements` + A5 PDFs (`buildRemittanceStatement`, `buildInvoice`) unit-tested. Shell goldens regenerated (rail-only diff). Evidence: [p3-desktop-ui.md](evidence/desktop/p3-desktop-ui.md). Mobile tabs + complaint upgrades remain.

### Phase 3 — mobile UI + complaint upgrades (Phase 3 COMPLETE)

- Money gains a Remit segment (period preview, create, print/share-equivalent print, delete) and Bills an Invoices segment (customer picker sheet, period presets, preview, issue, detail sheet with Print/Share PDF/Delete). Complaint sheet: customer-name autocomplete from the customer book (name/phone match, avatar rows) and raise-from-bill prefill (customer, bill no, route/account/tracking/AWB seed) from mobile bill details (small + bulk) and the desktop detail pane. Evidence: [p3-mobile-ui.md](evidence/desktop/p3-mobile-ui.md).

## Post-v2.0.0 follow-ups (2026-12-15)

- Bill detail reordered on mobile (small and bulk) and in the desktop Overview tab; the mobile detail names the customer at the top; the details card shows the booking date (plus bulk type and CASH/CREDIT account).
- Desktop data grids are flat panels now: no shadow, inset with padding.
- AWB is hidden across the UI and PDFs; the field stays in the data model and backups.
- Sync self-heals: queued uploads rebase on the pulled version, conflicts auto-resolve, and a rejected op is repaired from local data (or dropped) instead of blocking the queue. The stuck `(id: Required; periodStart: Required; periodEnd: Required)` upload is fixed by this path; remittances and invoices also join the initial upload sweep.
- 462 tests green; goldens regenerated for the flat grid. ADR-039 records
  automatic conflict/rejection resolution; docs/SYNC.md documents it.
- Signed release APK built at this state (79.0 MB, SHA-256
  ca8070ff22276b0027362aa11161fc508545c4a8ca9fbb0cc0ba75b2456ca7be) and
  Linux release bundle built (40 MB); phone installation pending USB reconnect.

### Completed (2026-12-26): Client batch — messaging, capitals, phone, invoices, customer edit/delete, reports

DONE. Seven owner requests shipped without altering existing client data:
WhatsApp template refresh + SMS option, uppercase entry and display,
phone dial redirects, Daily/Custom invoices for all customers incl. from
the customer profile, customer edit/delete with a bills option, and a
custom date range in Reports. See ADR-040 and `CHANGELOG.md`.

**What works:** `tool/verify.sh` (format, analyze, **476/476 tests**, docs 0 warnings)
and `tool/desktop_check.sh` (Linux debug build + headless smoke) pass. Five
goldens regenerated deliberately for uppercase display and the new grid
actions; `test/client_batch_regression_test.dart` (9 tests) and
`test/core/whatsapp_test.dart` (14 tests) cover the batch.

**What is broken / pending:** no new code defects found. Live verification of
this build on the owner's phone needs USB reconnect; Windows runtime QA,
office-printer A5 test and physical tablet pass remain waived/pending (see
`evidence/desktop/d5.5-qa-matrix.md`).

**Next three tasks:**
1. Install the new signed APK on SM A146B (USB reconnect) and live-check
   WhatsApp/SMS/phone, capitals, invoice issue and customer delete, plus the
   pending Phase-4-on-phone check. Owner decides on the 2 legacy conflicts and
   3 test invoices before anything is deleted.
2. Verify the Windows packaging CI result and schedule owner-PC runtime QA.
3. Decide the `feat/desktop` → `main` merge and next version tag.

### Completed (2026-12-26): Desktop-only UI upgrade (concept-image restyle)

COMPLETE. Phase 0 baseline (`e40b759`), Phase 1 dark rail (`eac32ad`),
Phases 2–4 shared components + per-screen rollout done: card-style KPI
strips, tracking stepper, customer hero, complaint timeline, Dashboard
actions. 479/479 tests, verify + desktop_check green. Desktop files only;
no schema/sync/data change; mobile untouched. Evidence:
[`evidence/desktop/ui-upgrade-2026/`](evidence/desktop/ui-upgrade-2026/).

### Completed (2026-12-26): Standalone desktop redesign — ledger book

COMPLETE (Phases 0-6). Phase 1 pilot approved by owner; Phase 2 registers
and Phase 3 folios done; Phase 4 composer sheet + settings pages presented
as ledger sheets over the same validated forms/controllers (mobile forms
untouched — forking entry logic on a live-client app was judged the wrong
risk); Phase 5 Money/Reports/Invoices/Remittance aligned (sheet KPI/stat
surfaces, invoice/remittance folio sheets); Phase 6 responsive/a11y/docs
close-out. 479/479 tests, verify + desktop_check green.
Phase 0 baselines in `docs/evidence/desktop/ledger-2026/`. Phase 1:
`DesktopTheme` ledger tokens (desk/sheet/rule) + bundled LedgerSerif
(Liberation Serif, OFL) for serif headings; new `LedgerSheet`/
`LedgerSectionHeading`/`LedgerTotalsRow`; Dashboard rebuilt as a ledger
sheet with printed masthead; rail restyled as a ruled book index.
Desktop-only files; no schema/sync/provider change; mobile untouched.

## Next up (ordered)

**Desktop (active build line, branch `feat/desktop`):**

1. **Phase 0 close-out** — DONE incl. device (2026-12-14 22:29 IST): phone signed in live (2 up / 7 down), 2.0.0+6 installed over 1.2.0 with data + v6→v7 migration verified, Remit/Invoices/raise-complaint exercised on-device. Owner flags: **2 sync conflicts** await a decision in Cloud sync; two test invoices (INV-2026-0001/0002, Zarira Dec) left in the book to delete.
2. **Phase 2 — per-screen analytics** — COMPLETE 2026-12-14 (all seven screens; see Done).
3. **Phase 3 — Remittance + Invoices + Complaints upgrades** — COMPLETE 2026-12-14 (foundations + desktop + mobile + server deploy + complaint Tracking ID; see Done).
4. **Phase 4 — Roles & login** — COMPLETE 2026-12-14 (server + client; seeded owner is the first admin). On-device re-check pending: phone dropped off USB before the Phase-4 build install — reconnect USB debugging and confirm 'Users & access' appears (legacy session learns its role via /me at startup).
5. **D5.2 Accessibility** — COMPLETE 2026-12-14 (see evidence/desktop/d5.2-accessibility.md).
6. **D5.3 Linux packaging** — COMPLETE 2026-12-15 (see evidence/desktop/d5.3-linux-packaging.md).
7. **D5.4 Windows packaging** — COMPLETE* 2026-12-15 (script + Inno Setup shipped; first CI packaging run at the tag in progress at D5.7 audit, not yet verified green; owner-PC runtime QA pending).
8. **D5.5 QA matrix** — COMPLETE 2026-12-15 (evidence/desktop/d5.5-qa-matrix.md; waivers recorded).
9. **D5.6 v2.0.0 release** — COMPLETE 2026-12-15 (tag `v2.0.0`, signs + checksums in RELEASE.md).
10. **D5.7 Final docs audit** — COMPLETE 2026-12-15 (20 files reconciled by docs-sync audit; parent ran docs_check green; CI windows packaging first run still pending result at close).

**Mobile / pilot (owner actions, unchanged):**

Owner device trial PASSED on SM A146B (2026-12-11). v1.2.0 cloud sync shipped 2026-12-13 (tag `v1.2.0`): instabox backend live, phone signed in and syncing, bills/customers/complaints/activity all round-trip. Next, in order:
1. ~~Rotate the pilot owner password~~ DONE 2026-12-15 02:40 IST: owner credentials rotated through the admin API (new owner login; old `owner@pc4.courierdesk` disabled and its devices revoked), and `/data/home/courierdesk/OWNER_LOGIN.txt` rewritten (600) on the box.
2. Re-enter the two test bills lost in the first-sync incident (CD-0002 bulk ₹4,570/82 docs, CD-0003) if still wanted.
3. Set the optional GitHub Actions `HEALTH_URL` secret for the redundant watchdog.
4. Print one bill on the office printer (A5 paper-size selection); confirm a due reminder fires for a real unpaid bill after 7 days.
5. Evaluate free-plan pause/cooldown impact over a week; decide paid always-on hosting if gaps hurt.
Then: attachments (MinIO), customer merge, tablet QA when hardware exists. (Shipment-event history, 10k-bill performance and desktop have since shipped — see the task board above.)

## Blocked / needs input

- **GitHub:** pushed on `feat/desktop`; tag `v2.0.0` at `2ddeeb5`. CI configured for gate + Linux build + Windows packaging + Android debug; the run at the tag (API run 49370598414) was still **in progress** when checked during the D5.7 audit, so “CI green” is not claimed for the packaging steps yet. `main` is behind; merging is a later decision.
- **Windows runtime QA:** requires the owner's Windows PC; CI only compiles/packages.

Signed v1.2.0 built, installed and live-verified. Known pilot limits: instabox free-plan pauses/cooldowns can delay sync (offline-first absorbs it); owner password rotated 2026-12-15 (old owner account disabled). Still useful to collect: business logo for PDFs (Q-04 remainder), partner names/tracking URLs (Q-08), a printer test for A5 output. Physical device (SM A146B) available for iteration via USB.

## Verification

- `flutter test`: **476 tests pass** on 2026-12-26 (client batch, incl. 9 new regression tests in `test/client_batch_regression_test.dart` and 14 in `test/core/whatsapp_test.dart`); previous baseline 459 at the D5.5 QA matrix (see [`evidence/desktop/d5.5-qa-matrix.md`](evidence/desktop/d5.5-qa-matrix.md)).
- `tool/verify.sh` + `tool/desktop_check.sh`: PASSED 2026-12-26 (format, analyze, 476 tests, docs 0 warnings, Linux debug build + headless smoke).
- Linux desktop: release `.deb` + AppImage built and verified by extract/install/run (D5.3); debug build launches under Xvfb.
- `tool/verify.sh` + `tool/desktop_check.sh`: green at D5.5 (459 tests). Re-run `tool/docs_check.sh` after the D5.7 audit edits before claiming the docs gate.
- Windows desktop: CI configured to compile and package (zip + Inno installer); the run at tag `v2.0.0` was in progress at the D5.7 audit (GitHub API), so installer compilation is **not yet verified**; runtime QA still needs the owner’s Windows PC (a compile is not a test).
- `flutter analyze`: no issues found.
- Android debug APK: built successfully (`flutter build apk --debug`).
- Chrome preview: works on http://localhost:8099 with CourierDesk branding.
- Physical device: app launches on SM A146B (Android 15, 1080×2408) with Impeller backend.
- `tool/docs_check.sh`: green at D5.5; the D5.7 audit edits must be re-checked with it before this is claimed again (the audit subagent had no shell access — parent to run).

## Handoff notes

- The user approved: offline-first, branch collects and remits weekly, branch keeps a percentage of actual, no source payouts, no COD/extra charges, manual tracking, start fresh, English now/Tamil-ready, physical phone + Chrome testing, signed APK sideload.
- The app name is CourierDesk. Header/business default is "The Professional Courier PC-4 Namakkal Trichy Road" (ADR-040); legacy `'PC-4 Courier Desk'` prefs upgrade to it automatically, and the business name is editable in Settings.
- The UI must feel premium: animations, haptics, multiple palettes, light/dark/system, AMOLED, responsive tablet layouts, zero overflow.
- Read `docs/BUSINESS_RULES.md` before touching money.
- Read `docs/UX_UI.md` before touching UI.