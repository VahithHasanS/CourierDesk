# Project Memory

Last updated: 2026-12-15 IST (v2.0.0 / D5.7 audit)

Durable facts about the business, the user and the environment. Keep this file short and true. Do not put transient task status here; that belongs in `STATE.md`.

## Business

- Courier branch **PC-4**, Namakkal, Tamil Nadu, India.
- The user's father runs the branch largely alone. Peak-time pressure leaves no time for analysis or paperwork.
- The main source data is the saved courier bill.
- The branch **collects the full amount from the customer**, keeps a **percentage commission**, and **remits the courier company's share weekly**.
- Commission is a **percentage of the actual amount**. The owner-confirmed rate is **25% (2500 bp, ADR-014)**, editable in Settings and snapshotted per bill; never invent a different rate.
- No commission payouts to Route, CCC or other booking sources in v1.
- No COD, service charge, GST or other charges in v1. Only actual amount, paid amount and the specified fields.
- Shipment tracking is **manual** in v1 (status timeline and notes). Courier API integration is future.
- Existing data: start fresh. Import tooling comes later.
- Currency INR, timezone Asia/Kolkata, date format `dd MMM yyyy`, Indian digit grouping.
- The branch name suggests the booked-by options: Branch, Route, CCC, PC-4, Other. These are editable data, not enums in code.
- Booking account: CASH or CREDIT, default CASH.
- Payment method: Wallet, UPI, Bank Transfer, Cheque, Other; default Wallet.
- From city defaults to NAMAKKAL when empty. From pin defaults to 637001 only when it is empty and the city was empty/auto-filled. To city is mandatory.
- Balance/excess = paid − actual. Negative = due, positive = excess, zero = settled.
- Payment status is derived: 0 paid = Unpaid; partial = Pending; paid ≥ actual = Paid.

## User preferences

- Premium, neat, clean interface. Not a template. Not silly or basic.
- Excellent UX, not only visuals. Fast entry, smart defaults, clear feedback.
- Animations, graphics, effects, vibrations, haptics.
- Customisable UI: light/dark/system theme, multiple colour palettes, AMOLED, text scale, density, dashboard cards.
- Responsive for phone and tablet. No overflow, no clipped forms, no leaks.
- Feature-rich but coherent.
- Well-structured and future-proof. Windows and Linux desktop are active targets (v2.0.0); phone and tablet stay first-class.
- Use every available skill and create new ones when needed.
- Documentation and memory must be automatic; the user should never have to ask.
- The user wants to be guided with strong recommendations, not passive questions only.

## Environment

- Flutter 3.47.5 stable, Dart 3.13.4, at `/home/vahith-hasan/flutter`.
- Android SDK 36.0.0 at `/home/vahith-hasan/Android/Sdk`; platforms 31–37; build-tools 28–36.
- JDK 21 (OpenJDK 21.0.13.1). Android licenses accepted.
- Linux desktop toolchain is installed and healthy (GTK 3 dev libraries included; see "Desktop toolchain" below); web, Android and Linux desktop all build.
- No Android emulator or AVD installed. No physical device connected at seed time.
- Chrome available at version 158.x.
- 16 logical CPUs, 14 GB RAM, ~34 GB free disk at seed time.
- Project path: `/home/vahith-hasan/Drives/D Drive/Projects/PC-4`.
- Git repository initialised during Phase 0. Branch `feat/desktop` carries the v2.0.0 desktop work; `v1.2.0` (ee43473) is the fallback.
- GNOME **Wayland** session. `grim` fails (no `wlr-screencopy`), and the GNOME Shell screenshot D-Bus method is denied. Reliable UI evidence: run the app under `Xvfb :99` with `GDK_BACKEND=x11 LIBGL_ALWAYS_SOFTWARE=1` and capture with ImageMagick `import -window root`. State that a screenshot came from Xvfb.
- `flutter config --list` is the way to read enabled platforms (plain `flutter config` prints help, not values).

## Hard-won lessons

- Store money as integer paise; never use floating point.
- Payment status must be derived from the payment ledger, not separately editable.
- A bill snapshots customer and commission data so historical bills do not mutate when a profile or rate changes.
- Duplicate detection is a warning, never a hard block.
- Test at 320 px width and text scale 2.0; fixed heights are the usual source of overflow.
- Do not promise background agent runs when OpenCode is closed. Automatic updates happen inside sessions; CI enforces docs freshness.

## Never forget

- Never invent a commission rate: the confirmed rate is 25% (ADR-014), snapshotted per bill.
- A real redacted sample bill is still needed.
- A business logo image for PDFs is still needed (Q-04). Branch name/address/phone/GSTIN are editable in Settings and printed on PDFs; bill numbers use the `CD-YYMM-####` default (Q-05).
- The physical Android phone (SM A146B, serial RZCW72092ND) is available for real-device testing; there is no emulator.

## Cloud pilot (instabox, 2026-12-13)

- Box `box-663e0b` (agent-browser, 4 vCPU / 8 GB, 20 GiB persistent `/data`), free plan: idle auto-pause ~30 min, runtime cap 120→480 min with cooldowns. A published-port request wakes an idle-paused box.
- CourierDesk stack lives at `/data/home/courierdesk/` (`server/`, `infra/`, `data/`, `backups/`); Docker Compose restart policies + systemd units from `infra/box-setup.sh` (boot, 25-min keepalive, nightly backup).
- Published API URL: `https://8080-agrgw5jsxyxdhp4yni7tgzk2ku.instabox.tech` (port 8080 → Caddy). The owner login was rotated on 2026-12-15; the current credentials exist only in `/data/home/courierdesk/OWNER_LOGIN.txt` on the box (chmod 600) — never in git or memory docs. The old `owner@pc4.courierdesk` account is disabled.
- External watchdog: owner-PC cron every 25 min (`infra/keepalive/keepalive.sh`); optional GitHub Actions schedule needs the `HEALTH_URL` secret.
- Free-plan limits mean the server can be paused/cooldown-delayed; the app is offline-first so sync simply waits. Revisit a paid always-on plan after the pilot.
- A cooldown answers every route (even `/healthz`) with HTTP 409
  `machine_cooldown` + `retryAfterSeconds`. The client classifies it
  (`lib/core/sync/sync_errors.dart`): message names the resume time, automatic
  sync waits out the window, manual Sync now still runs. Never map it to
  "check the server address".

## Development environment hard-won lessons (2026-12-13)

- Local Docker CLI exists but the socket is permission-denied for this
  user. For server tests use the installed PostgreSQL 16 binaries
  (`/usr/lib/postgresql/16/bin/initdb` into /tmp, port 5433) + compiled
  `node dist/server.js`, or test inside the instabox (Docker works there).
- `tool/docs_check.sh` scans markdown under `server/node_modules` (pino
  README links fail). Fixed 2026-12-13: the link checker now skips
  `node_modules`, `dist`, `vendor`, `.history` and `coverage`, so a server
  build no longer breaks the docs gate.
- `instabox push` of a *directory* from a git repo sends tracked files
  only — commit new server/infra files first, or push single files.
  The box has no `cron` package: use systemd timers (`infra/box-setup.sh`).
- Release AndroidManifest must declare INTERNET explicitly (offline-first
  scaffold omitted it; Flutter only auto-adds it in debug). Missing it =
  every sync call fails with permission denied while the browser works.
- Dart `DateTime.toIso8601String()` omits the timezone for local times —
  naive timestamps break strict validators and mislead other devices.
  Sync payloads convert to UTC (`lib/core/sync/outbox.dart`); the server
  also accepts naive ISO as UTC.
- In tests, `flutter_secure_storage` and connectivity have no plugin
  implementations: the sync coordinator treats missing plugins as
  signed-out (`_safeRead`, guarded connectivity listen) by design.
- Project path contains a space (`D Drive`): quote paths in shell commands.
- Phone serial: RZCW72092ND (SM A146B). `adb` at `~/Android/Sdk/platform-tools/adb`.

## Desktop toolchain (2026-12-13)

- Linux desktop is enabled and healthy on this machine: `libgtk-3-dev`,
  `libsecret-1-dev`, `libjsoncpp-dev`, `libnotify-dev`, `libcups2-dev`
  (+ `libgnutls28-dev`, `libavahi-client-dev` for CUPS pkg-config),
  `libsqlite3-dev`, `liblzma-dev`, `libstdc++-12-dev`, `libglu1-mesa`,
  `xvfb`, `imagemagick`, `grim`, `gnome-screenshot`.
- `flutter build linux --debug` works; the Android app launches on Linux
  unchanged under Xvfb (Impeller OpenGLES on Mesa llvmpipe).
- Windows desktop is enabled in Flutter config but **cannot be built here**:
  Flutter does not cross-compile. Use the owner's Windows PC (VS 2022,
  Desktop C++ workload) or the `windows-build` CI job.
- Verification is one command: `tool/verify.sh` (format, analyze, tests,
  docs) and `tool/desktop_check.sh` (adds the Linux build + headless smoke).
- `pubspec.lock` is committed on purpose; do not re-add it to `.gitignore`.
- Desktop handover docs: `docs/DESKTOP.md`, `docs/DESKTOP_TASKS.md`,
  `docs/AGENT_PLAYBOOK.md`, `docs/BUILD.md`,
  `docs/DESIGN_SYSTEM_DESKTOP.md`, `docs/evidence/`.
- CI (`.github/workflows/ci.yml`) runs gate, Linux release build, Windows
  compile + packaging (zip + Inno installer) and Android debug build. Repo
  pushed 2026-12-13; CI was green on `feat/desktop` including the Windows
  compile. The first Windows *packaging* run at tag `v2.0.0` was still in
  progress at the D5.7 audit (GitHub API) — do not claim it green until seen.
- CI runner rules learned the hard way: never point `PUB_CACHE` inside the
  workspace (the docs link scan then reads pub package sources), and
  `windows-latest` has no `unzip`, which `subosito/flutter-action` needs.
- Desktop plugin facts (verified in the cache, 2026-12-13):
  `share_plus` 13.3.1 cannot share **files** on Linux (throws
  `UnimplementedError`, text falls back to `mailto:`);
  `flutter_local_notifications_linux` 9.0.0 has no scheduling API at all, so
  Linux reminders need an in-app scheduler; `file_picker` 13.x uses static
  calls (`FilePicker.pickFiles`, `FilePicker.saveFile`) and `saveFile` takes
  bytes; `window_manager` is pinned to 0.5.2 (0.6+ moved to the `nativeapi`
  FFI layer, 0.7 needs Flutter >= 3.50).
- Window geometry facts (verified 2026-12-13): `setMinimumSize` must run
  after the window is shown on Linux (GDK drops pre-realise geometry hints);
  restored bounds are clamped into the visible monitor, keeping at least
  120 px reachable. Runtime evidence is Xvfb (no WM); min-size enforcement
  needs a real window manager.
- Desktop shell facts (D1.3): `DesktopShell` lives in
  `lib/app/shell/desktop/` and is selected in `router.dart` by
  `appPlatformProvider`; Android keeps `AdaptiveShell`. flutter_test reports
  `TargetPlatform.android` by default, so mobile widget tests stay on the
  mobile shell and desktop tests must override `appPlatformProvider`.
  Xvfb has no window manager, so rail/menu clicks need a real pointer tool
  (no `xdotool` installed; a small XTest helper works).
- Desktop routing (D1.4; ten branches since Phase 3): `lib/app/router_desktop.dart` holds the ten-branch
  desktop router; `routerProvider` in `router.dart` selects it by
  `appPlatformProvider`, and the mobile router is `buildMobileRouter` with
  unchanged routes. The shell maps a location that names a destination to its
  branch and pushes everything deeper.
- Desktop layout (D1.5): `MasterDetailScaffold` is the shared list/detail
  layout for Bills and Customers (one pane below 1000 px, splitter persisted in
  `UiPreferences` under `desktop.split.<screen>`). The "wide" decision must use
  the pane width, not the window width, because the shell rail takes 72–236 px.
- Command palette (D1.6): `CommandIndex` builds from existing providers only
  (bills, customers, complaints, expenses, destinations, actions) and ranks via
  `matcher.dart`; hidden `keywords` carry phone/tracking/AWB so an identifier
  finds its record. Recents live in `UiPreferences` (`desktop.palette.recent`).
- Data grid (D2.1): `DesktopDataGrid` (`lib/core/widgets/desktop/data_grid/`)
  is the one desktop table on `two_dimensional_scrollables`; layout/sort persist
  in `UiPreferences` under `desktop.grid.<key>`. Selection is caller-owned.
  Never register `onDoubleTap` next to `onTap` on a row: it delays every click
  by the double-tap timeout (detect double clicks by timing instead).
- The composer has an `embedded` mode for the desktop sheet; never change the
  mobile full-screen presentation to match it (the sheet is opt-in).
- Backups live in `<documents>/backups` as plain JSON. Automatic files carry
  `_auto_` in the name and are the only ones retention may delete. Auto-backup
  runs only while the app is open (24 h interval). `desktop_drop` is blocked
  until the Flutter upgrade (dbus conflict with connectivity_plus).
- All desktop layout memory lives in `UiPreferences` (splitter/grid widths,
  saved views, dashboard sections, composer drafts, window bounds); the
  Settings → Reset layout action clears all of it.
- Dashboard section visibility is a local preference (`desktop.dashboard.hidden`),
  never synced.
- Desktop workspaces below 1000 px have no detail pane: selection must push
  the detail route there (Bills, Customers, Shipments do).
- Batch actions (D2.4) never edit money: no bulk payment exists by design.
  Clipboard writes are fire-and-forget because the platform reply can hang in
  tests.
- Saved views (D2.3) are local-only (`UiPreferences`, `desktop.views.*`): the
  sync protocol carries business records, never layout or filter state.
- Shortcuts (D1.7): `lib/app/shell/desktop/shortcuts.dart` is the single registry
  feeding both the `Shortcuts` bindings and the `Ctrl+/` help sheet; never add a
  binding outside it (the conflict test only sees the registry). Delete yields to
  focused text fields through an Action whose `isEnabled` checks `EditableText`.
  Destination digits are generated from `kDesktopDestinations` (ten entries:
  `Ctrl+1..9`, `Ctrl+0`).

## Post-release follow-ups (2026-12-15)

- Sync now converges automatically: uploads are rebased on the last pulled
  version, conflicts auto-resolve (newer `updatedAt` wins; payments/activity
  keep the cloud copy; otherwise the local edit is re-pushed), and rejected
  ops are dropped + repaired from the current row. No protocol change.
  The manual conflict inbox remains only for rows created by older builds.
- AWB is hidden from every UI surface and PDF (data and backups keep it);
  the branch Tracking ID is the identifier shown.
- The bill detail order is small: summary → payments → details → tracking id →
  timeline → actions → activity; bulk: summary → documents → payments →
  details → actions → activity (mobile, and the desktop Overview tab).
- Desktop data grids are flat (no shadow), inset with padding.

## v2.0.0 release facts (2026-12-15)

- Tag `v2.0.0` at version 2.0.0+6 on `feat/desktop`; `v1.2.0` is the rollback point.
- Client schema **v8**, backup format **v5**; server migrations 0003
  (remittances/invoices), 0004 (complaint tracking_id), 0005 (reset requests)
  all deployed to box-663e0b. ADR-036/037/038.
- Roles: seeded owner = admin; staff locks and admin-approved reset codes
  shipped (Phase 4). Sign-in is unified — email + password, device name
  auto-derived ("This phone"/"This computer"); session role persists with
  `/me` backfill.
- New parcel icon (`assets/icons/icon-1024.png`) drives the Linux packages,
  Windows `.ico`/installer and the regenerated Android mipmaps.
- Waivers carried after release: Windows runtime QA (owner PC), office-printer
  A5 test, physical tablet pass, live screen-reader pass, Phase-4-on-phone
  install check (USB reconnect). See `docs/evidence/desktop/d5.5-qa-matrix.md`.
