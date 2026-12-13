# Documentation Index

This folder is the durable memory of CourierDesk. A fresh agent should read `AGENTS.md`, then `STATE.md`, `MEMORY.md` and `OPEN_QUESTIONS.md` before touching code.

| Document | What it answers | Update when |
|---|---|---|
| [`STATE.md`](STATE.md) | What phase are we in? What is done, broken and next? | Every task and session end |
| [`MEMORY.md`](MEMORY.md) | Durable business facts, user preferences, environment | Facts or preferences change |
| [`PRODUCT.md`](PRODUCT.md) | Why the app exists, for whom, and what is in scope | Product scope changes |
| [`REQUIREMENTS.md`](REQUIREMENTS.md) | Functional and non-functional requirements with acceptance criteria | Every feature |
| [`UX_UI.md`](UX_UI.md) | Navigation, screens, flows, states, responsive rules, design system | Every UI change |
| [`ARCHITECTURE.md`](ARCHITECTURE.md) | Stack, layers, folder rules, patterns, platform strategy | Structural change |
| [`DATA_MODEL.md`](DATA_MODEL.md) | Tables, relationships, indexes, migrations, units | Every schema change |
| [`SYNC.md`](SYNC.md) | Cloud sync protocol, server topology, keepalive, backups | Every sync/server change |
| [`BUSINESS_RULES.md`](BUSINESS_RULES.md) | Money formulas, defaults, validation, settlement, reports | Every rule change |
| [`TESTING.md`](TESTING.md) | Test strategy, matrix, commands, QA checklist | Every test change |
| [`RELEASE.md`](RELEASE.md) | Signing, versioning, APK, install and update | Every release |
| [`ROADMAP.md`](ROADMAP.md) | Phases, milestones and exit criteria | Milestone changes |
| [`DECISIONS.md`](DECISIONS.md) | ADR log with context and consequences | Every real decision |
| [`RISKS.md`](RISKS.md) | Risk register and mitigations | Risks change |
| [`OPEN_QUESTIONS.md`](OPEN_QUESTIONS.md) | Inputs still needed from the user | Added or resolved |
| [`GLOSSARY.md`](GLOSSARY.md) | Domain vocabulary | Terms change |
| [`journal/`](journal/) | Append-only session history | Every session |
| [`agents/`](agents/) | Role charters and handoff protocol | Role changes |

## Update matrix

| Change | Documents |
|---|---|
| Task start or finish | `STATE.md`, `journal/YYYY-MM-DD.md` |
| Feature | `REQUIREMENTS.md`, `UX_UI.md` if visible, `CHANGELOG.md`, `STATE.md` |
| Schema | `DATA_MODEL.md`, `BUSINESS_RULES.md` if rules, `STATE.md` |
| Theme/component | `UX_UI.md`, `CHANGELOG.md` |
| Dependency | `ARCHITECTURE.md`, `DECISIONS.md` if consequential |
| Business rule | `BUSINESS_RULES.md`, `REQUIREMENTS.md`, `TESTING.md`, `DECISIONS.md` |
| Decision | `DECISIONS.md`, `MEMORY.md` if durable, `STATE.md` |
| Bug fix | `CHANGELOG.md`, `TESTING.md`, `STATE.md` |
| Release | `RELEASE.md`, `CHANGELOG.md`, `README.md`, `STATE.md` |
| Question resolved | `OPEN_QUESTIONS.md`, `MEMORY.md`, `DECISIONS.md` if behaviour changed |

## Conventions

- Every document begins with a title and a one-line purpose.
- Living documents carry `Last updated: YYYY-MM-DD HH:MM IST`.
- Use relative links so the repository works offline.
- Screenshots and generated artifacts belong under `docs/screenshots/` or `build/`, never inline in prose.
- Do not rewrite history in `DECISIONS.md` or `journal/`; supersede with a new entry.
