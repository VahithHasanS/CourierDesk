# CourierDesk — Agent Contract

This file is loaded automatically by OpenCode. It is the contract for every human and AI agent working in this repository. Read it fully before acting.

## 1. Project snapshot

- **Product:** CourierDesk — an offline-first courier branch operations app.
- **Branch:** PC-4, Namakkal, Tamil Nadu, India.
- **Stack:** Flutter 3.47.5 · Dart 3.13.4 · Riverpod · go_router · Drift (SQLite) · Material 3.
- **Platform now:** Android phone and tablet. **Future:** Windows and Linux without a rewrite.
- **Release:** signed APK sideload. Play Store is a future option.
- **Language:** English now, Tamil-ready from day one.
- **Currency / timezone:** INR (stored as integer paise), Asia/Kolkata.
- **Current phase:** see `docs/STATE.md`.

## 2. Read in this order before doing anything

1. `docs/STATE.md` — current truth, task board, next tasks, blockers.
2. `docs/MEMORY.md` — durable business facts, user preferences, environment.
3. `docs/OPEN_QUESTIONS.md` — never invent an answer that is listed here.
4. For the task: `docs/REQUIREMENTS.md` and `docs/UX_UI.md`.
5. Before code: `docs/ARCHITECTURE.md`, `docs/DATA_MODEL.md`, `docs/BUSINESS_RULES.md`; for sync/server work also `docs/SYNC.md` and the plan file referenced there.
6. Before proposing alternatives: `docs/DECISIONS.md`.

Do not start coding from chat memory alone. The repository is the source of truth.

## 3. Non-negotiables

1. Premium, calm, clean UI. No template look, no clutter.
2. Excellent UX: fast bill entry, sensible defaults, no dead ends, designed empty/loading/error/success states.
3. Animations, haptics, light/dark/system theme, multiple colour palettes, AMOLED option, text scale, density, reduced-motion support.
4. Responsive phone and tablet. Zero overflow at 320 px width and text scale 2.0. No fixed-height forms. Test both orientations.
5. Feature-rich but coherent. Never silly or basic.
6. Well-structured, future-proof architecture. Feature-first, typed, tested.
7. Be the senior designer, senior Flutter developer, tester, and the customer simultaneously.
8. Money is stored as integer paise. Weight as integer grams. Never use double for money.
9. Payment status is derived, never silently overwritten. Financial edits are auditable.
10. Offline-first and privacy-first. No cloud, analytics or tracking SDK without explicit approval.
11. Never fabricate the branch commission rate or any business figure. If it is unknown, show a setup prompt.
12. Documentation is part of the definition of done. Update it without being asked.

## 4. Commands

```sh
flutter pub get
dart format .
flutter analyze
flutter test
flutter test test/path/to_test.dart
flutter build apk --debug
flutter build apk --release
tool/docs_check.sh
```

Device testing: physical Android phone over USB debugging plus Chrome preview. There is no Android emulator installed. Never claim a UI was tested on Android unless it was.

## 5. Documentation contract (automatic, every task)

Before starting a task:

- Mark it `IN PROGRESS` in `docs/STATE.md`.
- Add a journal entry for the session if one does not exist.

After every meaningful change, update the mapped docs:

| Change | Must update |
|---|---|
| Task start/finish | `docs/STATE.md`, `docs/journal/YYYY-MM-DD.md` |
| Feature added/changed | `docs/REQUIREMENTS.md`, `docs/UX_UI.md` if UI, `CHANGELOG.md`, `docs/STATE.md` |
| Schema or migration | `docs/DATA_MODEL.md`, `docs/BUSINESS_RULES.md` if rules, `docs/STATE.md` |
| Theme, component, motion | `docs/UX_UI.md`, `CHANGELOG.md` |
| Dependency added/removed | `docs/ARCHITECTURE.md`, `docs/DECISIONS.md` if consequential |
| Business rule change | `docs/BUSINESS_RULES.md`, `docs/REQUIREMENTS.md`, `docs/TESTING.md`, `docs/DECISIONS.md` |
| New decision | `docs/DECISIONS.md`, `docs/MEMORY.md` if durable, `docs/STATE.md` |
| Bug fix | `CHANGELOG.md`, regression test, `docs/STATE.md` |
| Release | `docs/RELEASE.md`, `CHANGELOG.md`, `README.md`, `docs/STATE.md` |
| Open question resolved | `docs/OPEN_QUESTIONS.md`, `docs/MEMORY.md`, `docs/DECISIONS.md` if behaviour changed |
| Environment/tooling | `docs/MEMORY.md`, `docs/ARCHITECTURE.md`, `docs/STATE.md` |

Before finishing:

- Run `tool/docs_check.sh`.
- Run `dart format .`, `flutter analyze`, and the relevant tests.
- Update `docs/STATE.md` with what works, what is broken, and the next three tasks.
- Append the session outcome to the journal.
- Commit code and docs together.

At every milestone boundary, invoke the `docs-sync` subagent for a full audit. The user must never have to ask for a docs update.

## 6. Definition of done

A task is done only when:

- The behaviour works on the target form factor.
- No analyzer warnings or errors.
- Relevant unit/widget/golden tests exist and pass.
- Responsive and text-scale checks are recorded.
- Every affected doc is current.
- `CHANGELOG.md` and `docs/STATE.md` are updated.
- The change is committed with a clear message.

## 7. Architecture quick map

```text
lib/
  app/          app, router, adaptive shell, theme
  core/         database, errors, extensions, services, shared widgets, utils
  features/     dashboard, bills, customers, tracking, money, reports, complaints, settings
  l10n/         localisation
  core/sync/    offline-first sync engine (outbox, coordinator, API client)
server/         Fastify+PostgreSQL backend (deployed on instabox, see docs/SYNC.md)
infra/          Docker Compose, Caddyfile, keepalive + backup scripts, box systemd setup
assets/         fonts, images, illustrations
test/           unit, widget, golden, integration
tool/           developer scripts
docs/           durable project memory
```

Dependency rule: `features` may depend on `core` and their own layers; `core` never depends on a feature. Domain logic never imports Flutter widgets. Platform-specific code sits behind interfaces.

## 8. Never do

- Never commit secrets, keystores, `key.properties`, `.env` files or personal customer data.
- Never delete or rewrite audit history, payments or settlement records.
- Never make a destructive migration without a backup and a documented plan.
- Never introduce a package that breaks offline-first or ships telemetry by default.
- Never leave `docs/STATE.md` describing an older reality than the code.
- Never use emoji as UI icons or rely on colour alone to convey meaning.

## 9. Current pointer

**Read `docs/STATE.md` now.** It contains the active task board, blockers and the next three jobs.
