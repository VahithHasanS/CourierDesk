# Roadmap

Last updated: 2026-12-11 14:08 IST

Status values: `TODO`, `IN PROGRESS`, `BLOCKED`, `REVIEW`, `DONE`. The live task board is `STATE.md`; this file holds the phase-level plan.

## Phase 0 — Foundation

**Status: IN PROGRESS**

- Documentation system and agent memory.
- Flutter scaffold, application id, dependencies, lint, CI.
- Design system: tokens, palettes, typography, themes, motion, haptics.
- Adaptive shell: bottom nav + FAB phone; rail + two-pane tablet.
- Onboarding, first Home and Bill composer preview with demo data.
- Git initialisation and first commit.

**Exit:** docs check passes, analyze is clean, debug APK builds, preview runs on Chrome/Android without overflow.

## Phase 1 — Core operations

**Status: TODO**

- Drift database, migrations, seed data, repositories.
- Customers CRUD, search, autocomplete, merge.
- Bill composer wired to the database, bill numbering, validation, drafts.
- Payments ledger, bill detail, status derivation, receipts.
- Invoice PDF (A4 + thermal) and share/print.
- Home wired to real data.

**Exit:** a real customer and bill can be created, paid partially, found and printed; data survives restart.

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

- Encrypted backup/restore, CSV import wizard.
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

## Future

- Cloud sync and multi-device (opt-in).
- Multi-branch and staff roles.
- Courier API tracking.
- OCR of paper bills.
- WhatsApp automation.
- Tamil UI.
- Windows and Linux desktop builds.
- Play Store release.

## Sequencing rules

1. Money correctness before visual polish.
2. Real data before reports.
3. Phone before tablet, but never ship a phone-only layout.
4. Tests and docs in the same commit as the behaviour.
5. A milestone is not done until `STATE.md` and `CHANGELOG.md` say so.
