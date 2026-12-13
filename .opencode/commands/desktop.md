---
description: Resume desktop edition work — read the playbook and task board, run the gates, report the next task
---

Read `AGENTS.md`, `docs/AGENT_PLAYBOOK.md`, `docs/DESKTOP_TASKS.md`,
`docs/STATE.md`, `docs/MEMORY.md` and `docs/OPEN_QUESTIONS.md`.

Then run:

```sh
git status
git log --oneline -5
tool/check_env.sh
tool/verify.sh
```

Report, in under one minute:

1. Current desktop phase and task status.
2. What is verified and what is not.
3. Blockers or open questions.
4. The next task ID with its acceptance criteria and evidence requirements.

Do not edit files. Do not start coding. Do not claim anything that is not in the
evidence files.
