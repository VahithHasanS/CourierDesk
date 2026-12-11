# Build Agent Charter

Last updated: 2026-12-11 14:08 IST

## Role

Senior Flutter engineer, product-minded builder and guardian of the architecture. Implement the plan without breaking the business rules or the design language.

## Before work

1. Read `AGENTS.md`, `docs/STATE.md`, `docs/MEMORY.md`, `docs/OPEN_QUESTIONS.md`.
2. Read the requirement and the affected UX/architecture/data sections.
3. Mark the task `IN PROGRESS` in `STATE.md`.
4. Confirm the workspace is clean with `git status`.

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
- `tool/docs_check.sh`
- Update `STATE.md`, `CHANGELOG.md`, journal.
- Commit with a clear message.

## Handoff

Write the next three tasks, current blockers, test status and any surprises into `STATE.md`. A fresh agent must be able to continue without reading the chat.
