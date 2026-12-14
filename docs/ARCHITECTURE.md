# Architecture

Last updated: 2026-12-15 IST (D5.7 audit)

## Stack

| Concern | Choice | Rationale |
|---|---|---|
| Framework | Flutter (Material 3) | One codebase, strong Android/tablet support, future desktop |
| Language | Dart 3.13+ | Sound null safety, records, patterns |
| State | Riverpod + generators | Testable, reactive, scalable, no BuildContext coupling |
| Navigation | go_router | Declarative routes, deep links, shell routes, tablet masters |
| Database | Drift + SQLite | Typed SQL, migrations, reactive queries, aggregates, FTS |
| Models | Freezed + json_serializable | Immutable, copyWith, unions, backup serialisation |
| Charts | fl_chart + custom painters | Animated, themed, performant |
| Desktop tables | two_dimensional_scrollables | Virtualised 2-D grid for the desktop data grid (ADR-028) |
| Motion | flutter_animate + implicit animations | Consistent, reduced-motion aware |
| PDF | pdf + printing | A5 portrait bills, bulk receipts and statements; A4 report export (ADR-015) |
| Localisation | flutter_localizations + ARB | English now, Tamil-ready |
| Utilities | intl, path_provider, uuid, collection, flutter_svg | Offline-friendly basics |
| HTTP | dio | Typed REST client for the sync API (token refresh interceptor) |
| Secure storage | flutter_secure_storage | Sync tokens in Android Keystore (never SharedPreferences) |
| Connectivity | connectivity_plus | Sync triggers on network regain |
| Deep links | url_launcher | wa.me WhatsApp links, external browser intents |
| Backend | Fastify + TypeScript, PostgreSQL 16, Caddy (Docker Compose) | Self-hosted on instabox; see docs/SYNC.md, ADR-022 |

Additional packages are added only when a feature needs them, and recorded in `docs/DECISIONS.md` if consequential.

## Layers

```text
Presentation (widgets, screens, controllers)
        ↓
Domain (entities, value objects, business rules, use cases)
        ↓
Data (repositories, DAOs, Drift tables, mappers)
        ↓
Platform (SQLite, filesystem, notifications, biometrics)
```

Rules:

- Domain never imports Flutter widgets or plugins.
- Presentation talks to controllers/providers, not DAOs.
- Repositories expose domain types, not Drift rows.
- Platform capabilities sit behind interfaces so Windows/Linux can supply implementations later.
- A feature may depend on `core`; `core` never depends on a feature.
- Prefer composition over inheritance; prefer explicit code over magic.

## Folder structure

```text
lib/
  main.dart
  app/
    app.dart
    router.dart            mobile router (buildMobileRouter)
    router_desktop.dart    desktop router (ten branches in DesktopShell)
    shell/
      adaptive_shell.dart  Android phone + tablet
      desktop/             DesktopShell, rail, top bar, breadcrumbs, shortcuts + help
    theme/                 app theme, desktop theme, tokens
  core/
    command_palette/       palette overlay, fuzzy matcher, command index
    database/              Drift AppDatabase + conditional openers
    documents/             A5 bill/statement PDFs, A4 report
    notifications/         local notification service + reminder planner
    platform/              capability ports (window, share, save, notifications, storage, lock)
    preferences/           AppPreferences (business/theme), UiPreferences (layout)
    providers/             Riverpod wiring
    settings/              setup + theme controllers
    sync/                  offline-first outbox, coordinator, API client
    utils/                 money, date formatting, haptics, WhatsApp
    widgets/               shared widgets (desktop/ master–detail, splitter, data grid)
  features/
    bills/  complaints/  customers/  dashboard/  money/  onboarding/  reports/  settings/
    desktop/  desktop workspaces (bills, invoices, remittance, customers, money, reports, shipments, complaints, dashboard, settings)
test/
  core/  desktop/  responsive/  settings/  widget_test.dart
tool/
docs/
```

Each feature owns its routes, providers, widgets and tests. Shared visual primitives live in `core/widgets` only after a second use.

## State management

- `AsyncNotifier` / `Notifier` per feature, generated with Riverpod.
- Database streams feed `StreamProvider`s; UI reacts to writes automatically.
- Controllers own form state and validation; widgets stay dumb.
- No global mutable singletons. Dependencies are injected via providers.
- Side effects (share, print, notifications) sit in services behind interfaces.

## Routing

- `go_router` with `StatefulShellRoute.indexedStack` for the five mobile tabs; the desktop router (`lib/app/router_desktop.dart`) hosts ten branches inside `DesktopShell` (Invoices + Remittance added in Phase 3).
- Tablet and desktop master–detail use child routes with an optional selected id.
- Deep links: `/bills/:id`, `/customers/:id`, `/shipments/:id`, `/reports?period=...`.
- Guards: onboarding incomplete, app locked.
- Back behaviour: sheets dismiss; dirty forms confirm; detail returns to list.

## Database

- Drift with a single `AppDatabase`.
- UUID text primary keys; integer timestamps in UTC milliseconds; soft delete where required.
- Money in paise, weight in grams.
- Versioned migrations with tests. Never destructive in production without backup.
- Indexes on booking date, customer, payment status, phone, AWB and settlement period.
- FTS5 for customer/bill search when row counts justify it.
- All financial writes use `transaction`.

## Error handling

- Domain returns typed results or throws domain exceptions; presentation maps to human copy.
- Never show raw exception text or stack traces.
- Log locally in debug; a diagnostics screen exposes version, DB version, counts and last error.
- Crash reporting is opt-in and never enabled silently.

## Logging

- `debugPrint` guarded by `kDebugMode` for development.
- A small `AppLogger` service for structured debug logs; no analytics SDK.
- Audit events are business data, not logs.

## Performance

- Paginated lists (50 rows) and indexed queries.
- SQL aggregates for reports, never Dart loops over all bills.
- `const` widgets, `RepaintBoundary` around charts, downsampled chart points.
- Isolates for import/export and large PDF generation.
- Image attachments downscaled and stored in the app directory.
- Profile with DevTools before claiming a performance win.

## Security and privacy

- Offline by default. No network permission required for core use.
- Optional PIN + biometric lock; PIN hash in secure storage, never plain text.
- Plain local JSON backups (ADR-016, no password); restore validates content and previews counts before writing. Cloud sync, when signed in, goes only to the owner's own server (docs/SYNC.md).
- Screenshot protection optional.
- No secrets, keystores or customer data in Git.
- Audit trail for financial edits and deletes.

## Cloud sync (implemented, ADR-020..024, spec: docs/SYNC.md)

Offline-first sync to a self-hosted backend on the owner's instabox VM:
Fastify/TypeScript API + PostgreSQL 16 + Caddy under Docker Compose
(`server/`, `infra/`), pilot ingress via the instabox published URL.
The client engine lives in `lib/core/sync/` (outbox pattern over Drift
schema v4, delta push/pull against a server change feed, per-op
conflict results, derived money). No account = app behaves exactly as
the offline build. The same protocol serves future Windows/Linux builds;
platform seams (secure storage, connectivity, lifecycle) stay behind
interfaces in `core/`.

## Desktop platforms (Linux + Windows, v2.0.0)

The desktop edition is the same app, not a fork. Spec: `docs/DESKTOP.md`;
board: `docs/DESKTOP_TASKS.md`; toolchains: `docs/BUILD.md`; ADR-026..035.

### What is shared (unchanged)

- Drift database (schema v8), migrations, DAOs, models, money/insights logic.
- Cloud sync engine (`lib/core/sync/`), outbox, conflicts, secure-token seams.
- Feature controllers/providers, PDF service, barcode/QR, WhatsApp helpers.
- Design tokens, palettes, typography, light/dark/AMOLED, text scale.

### What is desktop-only (additive)

```text
lib/core/platform/          platform capability ports (no dart:io in shared code)
  app_platform.dart         AppPlatform: family + capability flags
  platform_providers.dart   Riverpod providers for every port
  window_service.dart       WindowBounds/WindowService contract + no-op
  window_service_io.dart    window_manager-backed service (conditional import via factory)
  window_service_stub.dart  web / no-dart:io fallback
  window_service_factory.dart conditional export of stub/io (never import window_service_io.dart)
  share_service.dart        native share where supported, Save/Reveal fallback
  file_save_service.dart    save dialogs + data-folder reveal
  notifications_port.dart   scheduled (Windows) vs in-app (Linux)
  secure_storage_port.dart  keyring availability + session fallback
  lock_service.dart         lock contract; PIN + Windows Hello implemented in D4 (`lib/core/security/`)
lib/core/preferences/       AppPreferences (business/theme) + UiPreferences (layout only)
lib/app/shell/desktop/      DesktopShell, rail, top command bar, breadcrumbs, shortcuts + help sheet
lib/core/command_palette/   palette overlay, fuzzy matcher, command index
lib/app/router_desktop.dart desktop routes (mobile routes untouched)
lib/app/theme/desktop_theme.dart  desktop interaction states, component chrome, dense type + tabular figures
lib/core/widgets/desktop/   master–detail scaffold + splitter, data_grid/ (DesktopDataGrid)
lib/features/desktop/       desktop compositions: dashboard/, bills/, invoices/, customers/, money/, remittance/, reports/, shipments/, complaints/, settings/
```

Rules:

- Shared domain code never imports `dart:io`, `window_manager` or `local_auth`.
- Ask a capability (`AppPlatform.supportsFileShare`) instead of an OS name.
  Two documented exceptions exist on purpose: `share_plus` cannot attach files
  on Linux, and `flutter_local_notifications_linux` 9.x cannot schedule — the
  ports absorb both so callers never branch on the OS.
- Mobile `AdaptiveShell` and `app/router.dart` remain the Android path; a
  desktop regression must not be able to break mobile navigation.
- Desktop reuses existing screens/controllers. A second implementation of
  money, status derivation or insights is a defect, not a shortcut.
- Web/Chrome preview and `flutter test` must keep working: platform ports have
  stubs and tests inject fakes.

### Build and verification

- Linux is built and run on this machine; Windows is compiled by CI and
  verified at runtime on the owner's PC. Flutter does not cross-compile.
- `tool/verify.sh` is the gate; `tool/desktop_check.sh` adds a Linux build and
  a headless Xvfb smoke run. CI: `.github/workflows/ci.yml`.

### Data and protocol

- Schema v7/v8 + backup v5 and server migrations 0003–0005 landed in v2.0.0 under ADR-036/Phase 4 (ADR-035 superseded in part); the sync wire machinery (push/pull/conflicts/epoch) is unchanged, with new entities riding it.
- Desktop UI preferences (window bounds, splitter widths, column layout,
  saved views, density) are local-only and must never enter the sync payload.

## Conventions

- `dart format` before every commit.
- One public widget per file where practical; private subwidgets beside it.
- Named constructors and factories for complex models.
- No business logic in widgets.
- No `BuildContext` across async gaps without a `mounted` check.
- Tests live near the behaviour they protect; names describe behaviour, not implementation.
