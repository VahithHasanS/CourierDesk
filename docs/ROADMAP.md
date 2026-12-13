# Roadmap

Last updated: 2026-12-13 IST (desktop D1)

Status values: `TODO`, `IN PROGRESS`, `BLOCKED`, `REVIEW`, `DONE`. The live task board is `STATE.md`; this file holds the phase-level plan.

Note: the mobile phase statuses below are the original plan. v1.0.0, v1.1 and v1.2.0 have since shipped (see `STATE.md`); the desktop phase (2.0) is the active line.

## Phase 0 — Foundation

**Status: DONE**

- Documentation system and agent memory.
- Flutter scaffold, application id, dependencies, lint, CI.
- Design system: tokens, palettes, typography, themes, motion, haptics.
- Adaptive shell: bottom nav + FAB phone; rail + two-pane tablet.
- Onboarding, first Home and Bill composer preview with demo data.
- Git initialisation and first commit.

**Exit:** docs check passes, analyze is clean, debug APK builds, preview runs on Chrome/Android without overflow.

## Phase 1 — Core operations

**Status: IN PROGRESS** (v1.0 hardening below)

- Drift database, migrations, seed data, repositories.
- Customers CRUD, search, autocomplete, merge.
- Bill composer wired to the database, bill numbering, validation, drafts.
- Payments ledger, bill detail, status derivation, receipts.
- A5 portrait invoice PDF and share/print.
- Home wired to real data.

**Exit:** a real customer and bill can be created, paid partially, found and printed; data survives restart.

## Phase 1.5 — Release hardening for v1.0 (owner-approved 2026-12-11)

**Status: DONE (build)** — signed v1.0.0 produced 2026-12-11 and the owner device trial passed 2026-12-11. See STATE.md P15-01..P15-05.

- Payments ledger table (schema v2) + commission 25% editable/snapshotted (ADR-014).
- A5 portrait PDF bill/invoice + statements, amount in words (ADR-015).
- Plain local-file backup with file-picker restore (ADR-016).
- Local notification engine: dues, follow-ups, backup nudge, weekly summary.
- Signed v1.0.0 APK; upgrade-install retains data; on-device QA with real bills.

**Exit:** the branch runs a normal week (book → print → part-pay → remind → settle → back up) without paper registers.

## Phase 2 — Business intelligence and operations

**Status: TODO**

- Shipment tracking timeline and list/board.
- Commission rules, settlement/remittance, courier payable.
- Dues, cash book, expenses.
- Reports: revenue, P&L, commission, payment mix, sources, customers, cities, aging, shipment performance; CSV/PDF export.
- Complaints with follow-ups and attachments.
- Global search.

**Exit:** month-end review and weekly settlement can be completed without paper.

## Phase 3 — Trust, polish and accessibility

**Status: TODO**

- Backup/restore hardening, CSV import wizard.
- PIN + biometric app lock, screenshot protection.
- Local notifications for dues, follow-ups, backup and daily summary.
- Animations, haptics, empty/error states, reduced motion.
- Tablet two-pane everywhere, accessibility audit, golden tests.
- Performance pass at 10k bills.

**Exit:** full QA matrix passes; data can be backed up and restored; app feels finished.

## Phase 4 — Release

**Status: TODO**

- Release signing, versioning, signed APK.
- Install/update guide, backup before update.
- Final regression, release notes, handover documentation.
- Optional Play Store preparation.

**Exit:** signed APK installs and runs on the branch phone with real data.

## Phase 2.0 — Desktop edition (Linux + Windows, v2.0.0)

Owner-approved 2026-12-13. Same codebase, same database, same sync protocol.
Spec [`DESKTOP.md`](DESKTOP.md); tasks [`DESKTOP_TASKS.md`](DESKTOP_TASKS.md).

- D0 foundation: branch, Linux toolchain, baseline run, scripts, CI, handover docs. **DONE 2026-12-13**
- D1 desktop shell, platform ports, router, command palette, shortcuts, theme. **DONE 2026-12-13**
- D2 bills grids, saved views, batch actions, detail tabs, composer sheet, shipments. **DONE 2026-12-14**
- D3 customers, complaints, money, reports, dashboard. **DONE 2026-12-14**
- D4 settings, sync panel, auto-backup, notifications, app lock.
- D5 performance, accessibility, packaging, QA matrix, tag `v2.0.0`.

Exit: installers on Linux and Windows, full QA matrix recorded, Android
regression green, no schema/protocol change.

## Future

- Cloud sync and multi-device (opt-in). **Done in v1.2.0 pilot** — instabox backend, offline-first delta sync, conflicts, analysis; see docs/SYNC.md. Production hardening (always-on hosting, attachments) remains.
- Multi-branch and staff roles.
- Courier API tracking.
- OCR of paper bills.
- WhatsApp automation.
- Tamil UI.
- Play Store release.

## Sequencing rules

1. Money correctness before visual polish.
2. Real data before reports.
3. Phone before tablet, but never ship a phone-only layout.
4. Tests and docs in the same commit as the behaviour.
5. A milestone is not done until `STATE.md` and `CHANGELOG.md` say so.
