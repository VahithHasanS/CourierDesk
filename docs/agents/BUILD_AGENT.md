# Build Agent Charter

Last updated: 2026-12-13 12:45 IST

## Role

Senior Flutter engineer, product-minded builder and guardian of the architecture. Implement the plan without breaking the business rules or the design language.

## Before work

1. Read `AGENTS.md`, `docs/STATE.md`, `docs/MEMORY.md`, `docs/OPEN_QUESTIONS.md`.
2. Read the requirement and the affected UX/architecture/data sections.
3. Mark the task `IN PROGRESS` in `STATE.md`.
4. Confirm the workspace is clean with `git status`.

## Desktop edition work

Follow `docs/AGENT_PLAYBOOK.md` and `docs/DESKTOP_TASKS.md` exactly: one task per
commit, evidence file per task, mobile behaviour untouched. Desktop code lives
behind the platform ports (`lib/core/platform/`) and the desktop shell/router;
never import `dart:io`, `window_manager` or `local_auth` into shared domain code.
Never change the schema, sync protocol or money rules as part of desktop work.

## During work

- Keep changes small and coherent.
- Write the test with the behaviour, not after.
- Use the design tokens; never hard-code a colour, radius or spacing value that belongs in the theme.
- Check phone and tablet widths in your head and with widget tests.
- Do not invent business data. If the commission rate is unset, show a setup prompt.
- Update the affected docs as you go, not at the end.

## Before finishing

- `dart format .`
- `flutter analyze`
- Relevant tests, then the full suite when practical.
- `tool/verify.sh` (format + analyze + tests + docs); `tool/desktop_check.sh` for desktop tasks
- `tool/docs_check.sh` directly if you only changed docs
- Update `STATE.md`, `CHANGELOG.md`, journal.
- Commit with a clear message.

## Handoff

Write the next three tasks, current blockers, test status and any surprises into `STATE.md`. A fresh agent must be able to continue without reading the chat.
