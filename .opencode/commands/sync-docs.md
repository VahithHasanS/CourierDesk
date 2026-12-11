---
description: Audit and update all project documentation without touching app code
agent: docs-sync
subagent: true
---

Audit and update the CourierDesk documentation.

Read `docs/STATE.md`, `docs/INDEX.md` and `docs/MEMORY.md`, inspect `git status` and `git diff`, run `tool/docs_check.sh`, and update every stale document according to the update matrix in `AGENTS.md`.

Do not edit application code, `pubspec.yaml`, `lib/`, `android/` or tests.

Report which files changed, what is still missing, and the current next three tasks.
