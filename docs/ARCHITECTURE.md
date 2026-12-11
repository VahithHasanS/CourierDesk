# Architecture

Last updated: 2026-12-11 14:06 IST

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
| Motion | flutter_animate + implicit animations | Consistent, reduced-motion aware |
| PDF | pdf + printing | Invoice A4 and 80 mm thermal |
| Localisation | flutter_localizations + ARB | English now, Tamil-ready |
| Utilities | intl, path_provider, uuid, collection, flutter_svg | Offline-friendly basics |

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
    router.dart
    shell/
    theme/
  core/
    database/
      app_database.dart
      tables/
      daos/
      migrations/
    errors/
    extensions/
    services/
    utils/
    widgets/
  features/
    dashboard/
      data/
      domain/
      presentation/
    bills/
    customers/
    tracking/
    money/
    reports/
    complaints/
    settings/
  l10n/
test/
  unit/
  widget/
  golden/
  integration/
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

- `go_router` with `StatefulShellRoute.indexedStack` for the five tabs.
- Tablet master–detail uses child routes with an optional selected id.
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
- Encrypted backups with a user password; restore validates before writing.
- Screenshot protection optional.
- No secrets, keystores or customer data in Git.
- Audit trail for financial edits and deletes.

## Future cloud sync

Schema is sync-ready: UUID keys, `created_at`, `updated_at`, `deleted_at`, `branch_id`. Sync is absent in v1. When added, it will be an explicit, opt-in repository layer with conflict resolution; the UI and domain rules must not change.

## Future Windows/Linux

- Keep domain and data layers free of Android imports.
- Put haptics, notifications, biometrics, sharing and file pickers behind interfaces.
- Use responsive layouts and keyboard/mouse affordances.
- SQLite and Drift support desktop; the main work is platform services and packaging.

## Conventions

- `dart format` before every commit.
- One public widget per file where practical; private subwidgets beside it.
- Named constructors and factories for complex models.
- No business logic in widgets.
- No `BuildContext` across async gaps without a `mounted` check.
- Tests live near the behaviour they protect; names describe behaviour, not implementation.
