# CourierDesk — Agent Contract

This file is loaded automatically by OpenCode. It is the contract for every human and AI agent working in this repository. Read it fully before acting.

## 1. Project snapshot

- **Product:** CourierDesk — an offline-first courier branch operations app.
- **Branch:** PC-4, Namakkal, Tamil Nadu, India.
- **Stack:** Flutter 3.47.5 · Dart 3.13.4 · Riverpod · go_router · Drift (SQLite) · Material 3.
- **Platforms:** Android phone and tablet (shipped, v1.2.0; rebuilt as 2.0.0+6); **Linux and Windows desktop (v2.0.0, shipped 2026-12-15, tag `v2.0.0`)** from the same codebase. Windows runtime QA on the owner's PC is still pending (see `docs/STATE.md`).
- **Release:** signed APK sideload for Android; `.deb` + AppImage for Linux and portable zip + Inno Setup installer for Windows. Play Store is a future option.
- **Language:** English now, Tamil-ready from day one.
- **Currency / timezone:** INR (stored as integer paise), Asia/Kolkata.
- **Current phase:** see `docs/STATE.md`.

## 2. Read in this order before doing anything

1. `docs/STATE.md` — current truth, task board, next tasks, blockers.
2. `docs/MEMORY.md` — durable business facts, user preferences, environment.
3. `docs/OPEN_QUESTIONS.md` — never invent an answer that is listed here.
4. For the task: `docs/REQUIREMENTS.md` and `docs/UX_UI.md`.
5. **Desktop work:** `docs/DESKTOP.md` (what and why), `docs/DESKTOP_TASKS.md` (the executable board), `docs/AGENT_PLAYBOOK.md` (mandatory working method), `docs/DESIGN_SYSTEM_DESKTOP.md` (tokens/components), `docs/BUILD.md` (toolchains).
6. Before code: `docs/ARCHITECTURE.md`, `docs/DATA_MODEL.md`, `docs/BUSINESS_RULES.md`; for sync/server work also `docs/SYNC.md` and the plan file referenced there.
7. Before proposing alternatives: `docs/DECISIONS.md`.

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
tool/check_env.sh                 # read-only toolchain report
tool/verify.sh                    # format + analyze + test + docs gate
tool/verify.sh --desktop          # gate + Linux desktop debug build
tool/desktop_check.sh             # gate + build + headless screenshot smoke
flutter run -d linux              # desktop (Linux)
flutter run -d windows            # desktop (Windows PC only)
```

Device testing: physical Android phone over USB debugging plus Chrome preview. There is no Android emulator installed. Never claim a UI was tested on Android unless it was. Windows builds cannot be produced on this Linux machine — that requires a Windows PC or CI, and runtime QA stays manual there. Linux desktop can be built and run on this machine (healthiest: Xvfb for screenshots, see `docs/BUILD.md`).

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
| Environment/tooling | `docs/MEMORY.md`, `docs/BUILD.md`, `docs/ARCHITECTURE.md`, `docs/STATE.md` |
| Desktop task start/finish | `docs/STATE.md`, `docs/DESKTOP_TASKS.md`, `docs/journal/YYYY-MM-DD.md`, `docs/evidence/desktop/<task>.md` |
| Desktop feature/UI | `docs/DESKTOP.md`, `docs/REQUIREMENTS.md`, `docs/UX_UI.md` or `docs/DESIGN_SYSTEM_DESKTOP.md`, `CHANGELOG.md` |
| Desktop dependency | `docs/ARCHITECTURE.md`, `docs/DECISIONS.md`, `docs/BUILD.md` |

Before finishing:

- Run `tool/verify.sh` (desktop tasks: `tool/desktop_check.sh`).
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
- For desktop tasks: the evidence file in `docs/evidence/desktop/` is complete, and `tool/check_env.sh --desktop` passes.

## 7. Architecture quick map

```text
lib/
  app/          app, router, adaptive shell, theme
  app/shell/desktop/   desktop shell (rail, top bar, shortcuts, palette host)  [D1+]
  core/         database, errors, extensions, services, shared widgets, utils
  core/platform/       platform capability ports (window, share, notifications, lock)  [D1+]
  core/widgets/desktop/ master–detail splitter + desktop data grid           [D1+/D2]
  features/     dashboard, bills, customers, tracking, money, reports, complaints, settings, desktop/ (desktop workspaces)
  l10n/         localisation
  core/sync/    offline-first sync engine (outbox, coordinator, API client)
server/         Fastify+PostgreSQL backend (deployed on instabox, see docs/SYNC.md)
infra/          Docker Compose, Caddyfile, keepalive + backup scripts, box systemd setup
assets/         fonts, images, illustrations
test/           unit, widget, golden, integration, responsive
tool/           developer scripts (docs_check, check_env, verify, desktop_check)
docs/           durable project memory (incl. DESKTOP.md, DESKTOP_TASKS.md, AGENT_PLAYBOOK.md)
.github/        CI: gate, Linux build, Windows packaging (zip + Inno installer), Android debug
```

Dependency rule: `features` may depend on `core` and their own layers; `core` never depends on a feature. Domain logic never imports Flutter widgets. Platform-specific code sits behind interfaces.

## 8. Never do

- Never commit secrets, keystores, `key.properties`, `.env` files or personal customer data.
- Never delete or rewrite audit history, payments or settlement records.
- Never make a destructive migration without a backup and a documented plan.
- Never introduce a package that breaks offline-first or ships telemetry by default.
- Never leave `docs/STATE.md` describing an older reality than the code.
- Never use emoji as UI icons or rely on colour alone to convey meaning.
- Never weaken or delete an existing test to make a desktop change pass.
- Never add a desktop-only import (`dart:io`, `window_manager`, `local_auth`) to shared domain code — use the platform ports.
- Never claim Windows runtime QA from a CI compile; never claim Android QA from a Chrome preview.

## 9. Current pointer

**Read `docs/STATE.md` now.** It contains the active task board, blockers and the next three jobs.
