# Agent Playbook

Last updated: 2026-12-13 IST
Applies to: every human or AI agent working in this repository, on any model.

This file exists because chat history is not a reliable handover. Everything a
new agent needs must be in the repository. Read this file before touching code,
then follow the task board in [`DESKTOP_TASKS.md`](DESKTOP_TASKS.md).

If this file and another document disagree, this file wins for **working
method**; [`DESKTOP.md`](DESKTOP.md) wins for **desktop behaviour**;
[`BUSINESS_RULES.md`](BUSINESS_RULES.md) wins for **money**.

## 0. Non-negotiables

1. Never break Android. The mobile shell, routes and screens keep working.
2. Never change a business rule, the money model, the database schema or the
   sync protocol as part of desktop work.
3. Never claim a platform was tested without evidence.
4. Never invent a commission rate, a business fact, a test result or a version.
5. Never write a secret, keystore, password or `.env` file into the repository.
6. Never delete audit history, payments or activity rows.
7. Never leave `STATE.md` describing an older reality than the code.
8. One task per commit. Small, reversible steps.
9. If a task requires a schema/server/business change, stop and ask.
10. If you cannot verify something, say so and record it as blocked.

## 1. Start ritual (every session)

1. Read, in order:
   - `AGENTS.md`
   - `docs/STATE.md`
   - `docs/MEMORY.md`
   - `docs/OPEN_QUESTIONS.md`
   - `docs/DESKTOP.md` (desktop work)
   - `docs/DESKTOP_TASKS.md` (desktop work)
   - this file
   - the task-specific docs (`REQUIREMENTS`, `UX_UI`, `ARCHITECTURE`,
     `DATA_MODEL`, `BUSINESS_RULES`, `SYNC` as needed)
2. Run:
   ```sh
   git status
   git log --oneline -5
   tool/check_env.sh
   ```
3. Confirm the workspace is clean. If it is not, understand the changes before
   continuing; they may be someone else's work.
4. Confirm the current branch. Desktop work happens on `feat/desktop`.
5. Run the baseline gate (`tool/verify.sh`) before changing anything.
6. Mark the task `IN PROGRESS` in `STATE.md` and in `DESKTOP_TASKS.md`.
7. Append a journal entry for the session if one does not exist.

If the baseline gate fails, **fix or report that first**. Do not build on red.

## 2. Task loop

For one task at a time:

1. Read the task entry (goal, files, steps, acceptance, evidence).
2. Read the files you will touch. Understand the existing pattern before adding.
3. Implement the smallest coherent change.
4. Write tests with the behaviour (unit, widget, golden as appropriate).
5. Run the gates for the task.
6. Update the mapped documentation.
7. Record evidence.
8. Update `STATE.md` and `DESKTOP_TASKS.md` status.
9. Append to the journal.
10. Commit with the task ID.
11. Only then start the next task.

If a task grows beyond its stated size, stop, update the board, and split it.
Silent scope creep is how models break applications.

## 3. Verification gates

Every task:

```sh
dart format --set-exit-if-changed .
flutter analyze
flutter test
bash tool/docs_check.sh
```

Desktop tasks also:

```sh
tool/desktop_check.sh          # verify + Linux debug build
# when relevant: xvfb-run -a flutter test integration_test -d linux
```

Expected output:

- format: `0 changed` (or only intentional formatting)
- analyze: `No issues found!`
- tests: `All tests passed!` with the current count
- docs: `PASSED with 0 warning(s)`
- desktop build: `✓ Built build/linux/x64/debug/bundle/courierdesk`

If any gate fails, the task is not done. Do not commit red.

### Evidence required

Record in `docs/evidence/desktop/<task-id>.md`:

- Task ID, date, agent/model, branch, commit.
- Environment (OS, Flutter, device/window).
- Commands run and their result.
- Screenshots with paths.
- Test count, analyze result, build result, docs result.
- Mobile regression result.
- Known limitations or follow-ups.

Copy [`evidence/TEMPLATE.md`](evidence/TEMPLATE.md).

## 4. Commit rules

- One task per commit.
- Subject: `feat(desktop): Dx.y — short description`
- Body: what changed, how it was verified, test count, any limitation.
- Never commit generated build output, keystores, `key.properties`, secrets or
  personal customer data.
- Keep `pubspec.lock` committed.
- Tag releases only at the end of D5 (`v2.0.0`), never mid-phase.

## 5. Documentation update matrix

| Change | Must update |
|---|---|
| Task start/finish | `STATE.md`, `DESKTOP_TASKS.md`, journal |
| Desktop feature | `DESKTOP.md`, `REQUIREMENTS.md`, `UX_UI.md` if UI, `CHANGELOG.md` |
| New dependency | `ARCHITECTURE.md`, `DECISIONS.md` (ADR), `MEMORY.md` if environmental |
| Theme/component/motion | `DESIGN_SYSTEM_DESKTOP.md`, `UX_UI.md`, `CHANGELOG.md` |
| Schema or migration | `DATA_MODEL.md`, `BUSINESS_RULES.md` if rules, `STATE.md` |
| Server/sync change | `SYNC.md`, `ARCHITECTURE.md`, `TESTING.md`, `RELEASE.md` |
| Business rule change | `BUSINESS_RULES.md`, `REQUIREMENTS.md`, `TESTING.md`, `DECISIONS.md` |
| Bug fix | `CHANGELOG.md`, regression test, `STATE.md` |
| Release | `RELEASE.md`, `CHANGELOG.md`, `README.md`, `STATE.md` |
| Open question resolved | `OPEN_QUESTIONS.md`, `MEMORY.md`, `DECISIONS.md` if behaviour changed |
| Environment/tooling | `MEMORY.md`, `BUILD.md`, `STATE.md` |

Documentation is part of the definition of done, not a follow-up.

## 6. Stop-and-ask triggers

Stop and ask the owner (or record as `BLOCKED` if unavailable) when a task
would require:

- A database schema change or migration.
- A server API/protocol change.
- A change to money, commission, ledger, settlement or status derivation.
- A change to mobile navigation or mobile screen behaviour beyond a shared bug fix.
- A new dependency that is not already approved in `DECISIONS.md`.
- A claim about Windows/macOS/Android behaviour that cannot be verified.
- Destructive data operations (reset, delete-all, restore over existing data)
  without a confirmation design and a backup path.
- Adding telemetry, analytics, crash reporting or any cloud SDK.
- Storing secrets or personal data outside the established secure storage.

## 7. Common pitfalls (learned the hard way)

| Symptom | Cause | Fix |
|---|---|---|
| `GTK 3.0 development libraries are required` | `libgtk-3-dev` missing | Install the packages in `BUILD.md` |
| `cups` pkg-config missing | `libcups2-dev` needs gnutls/avahi dev | `libgnutls28-dev libavahi-client-dev` |
| `docs_check` fails on pino README links | It scans `server/node_modules` | Remove `server/node_modules` and `server/dist` first |
| `instabox push` omits new files | Directory push sends tracked files only | Commit first, or push single files |
| Sync calls fail with permission denied on release | `INTERNET` permission missing from release manifest | Declare it explicitly |
| Timestamps shifted or rejected | Dart local `toIso8601String()` has no timezone | Send UTC (`toUtc().toIso8601String()`) |
| Sync tests can't find secure storage/connectivity | Plugins absent in test VM | Treat missing plugins as signed-out; use injectable ports |
| Path commands fail | Project path contains `D Drive` | Quote every path |
| `docs_check` complains after a server build | `node_modules` present | Clean it; it is gitignored |
| Release build has no internet | Flutter only auto-adds INTERNET in debug | Keep the explicit manifest permission |
| Linux file share fails | `share_plus` does not share files on Linux | Use Save/Reveal fallback |
| Linux reminders never fire | Linux plugin has no scheduling | Use the in-app scheduler; document it |
| Secure storage fails on Linux | No keyring/libsecret | Session-only tokens + visible message |
| Window off-screen after monitor change | Restored bounds not clamped | Clamp with `window_manager` |
| Golden tests differ on desktop | Fonts/DPI/theme not pinned | Load fonts, fix size/devicePixelRatio, use the same theme |
| `flutter test` passes but app overflows | Test size not set | Set `tester.view.physicalSize` and text scale |

## 8. Code conventions

- Design tokens only: no hard-coded colours, radii or spacing that belong in the
  theme.
- Mobile behaviour is the default. Desktop changes are additive and selected by
  platform/size.
- Do not put desktop-only imports (`dart:io`, `window_manager`, `local_auth`)
  into shared domain code. Use the platform service interfaces.
- Reuse existing controllers, providers, insights and PDF services. Do not
  duplicate business logic for desktop.
- Prefer `const`, `RepaintBoundary` around charts, and virtualised lists.
- Keep widgets free of database access; go through providers/controllers.
- Every interactive element needs a focus state, a tooltip where the icon is
  ambiguous, and a disabled reason where applicable.
- Every new screen needs empty, loading and error states.
- Tests: unit for pure logic, widget for interaction, golden for layout,
  integration only for cross-screen flows.

## 9. Definition of done

A task is done only when:

- The behaviour works at the target window sizes and text scales.
- `dart format`, `flutter analyze`, `flutter test` and `tool/docs_check.sh` pass.
- Relevant tests exist and pass (unit/widget/golden).
- Mobile regression is green.
- The evidence file is complete and linked.
- `DESKTOP.md`, `REQUIREMENTS.md`, `UX_UI.md`/`DESIGN_SYSTEM_DESKTOP.md`,
  `CHANGELOG.md`, `STATE.md` and the journal are current.
- The commit exists with the task ID.
- Nothing is claimed that was not verified.

## 10. Handover checklist (end of a session)

- [ ] Working tree clean, or the exact uncommitted state is documented.
- [ ] `STATE.md` has the current phase, what works, what is broken and the next
      three tasks.
- [ ] `DESKTOP_TASKS.md` statuses match reality.
- [ ] Journal entry appended with evidence.
- [ ] `tool/verify.sh` result recorded.
- [ ] Open questions recorded instead of guessed.
- [ ] No secrets, keystores or personal data staged.

## 11. Model behaviour expectations

A model that follows this playbook is more valuable than a model that writes
faster. Specifically:

- Read before writing.
- Run the gates, actually read the output.
- Keep changes small and reversible.
- Update the docs in the same commit.
- Say "not verified" when it is not verified.
- Ask instead of inventing.
- Leave the repository in a state where the next model can continue without
  reading this conversation.

## 12. Quick links

- [`DESKTOP.md`](DESKTOP.md) — desktop product/UX/technical spec
- [`DESKTOP_TASKS.md`](DESKTOP_TASKS.md) — executable tasks
- [`BUILD.md`](BUILD.md) — toolchains and builds
- [`DESIGN_SYSTEM_DESKTOP.md`](DESIGN_SYSTEM_DESKTOP.md) — components/tokens
- [`TESTING.md`](TESTING.md) — test matrix
- [`RELEASE.md`](RELEASE.md) — release runbook
- [`STATE.md`](STATE.md) — current truth
- [`MEMORY.md`](MEMORY.md) — durable environment/business facts
