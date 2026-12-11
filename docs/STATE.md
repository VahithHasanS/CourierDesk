# Project State

Last updated: 2026-12-11 15:56 IST
Session: build-2026-12-11
Phase: 0 — Foundation
Overall status: IN PROGRESS

## Current milestone

**P0 — Documentation system, Flutter foundation, design system and first UI preview.**

Exit criteria:

- Documentation system exists, is seeded and passes `tool/docs_check.sh`.
- Flutter app builds for Android debug.
- Theme system, adaptive shell and first Home/Bill preview run without overflow on phone and tablet widths.
- Project is committed to Git.

## Task board

| ID | Task | Status | Acceptance | Owner |
|---|---|---|---|---|
| P0-00 | Seed documentation from approved blueprint | DONE | All required docs exist, linked, seeded | build |
| P0-01 | OpenCode agents, commands, docs check | DONE | `/resume`, `/sync-docs`, docs-sync agent, check script work | build |
| P0-02 | Flutter scaffold, app id, dependencies, lint | DONE | `flutter analyze` clean, Android debug build succeeds | build |
| P0-03 | Design system: tokens, palettes, typography, themes | DONE | Light/dark/system + palettes + AMOLED preview | build |
| P0-04 | Adaptive shell and navigation | DONE | Bottom nav + FAB on phone, rail + two-pane on tablet, no overflow | build |
| P0-05 | First UI preview: onboarding, Home, Bill composer | DONE | Demo data screens run on Chrome and Android | build |
| P0-06 | Git initialisation and first commit | IN PROGRESS | Clean commit of docs + scaffold + Phase 0 UI | build |
| P1-01 | Drift database, migrations, seed data | TODO | Tables, DAOs, tests | build |
| P1-02 | Customers CRUD and autocomplete | TODO | Create/edit/search/select customer | build |
| P1-03 | Bill composer wired to database | TODO | Save bill, validate, derive status | build |
| P1-04 | Payments ledger and bill detail | TODO | Partial payments, balance, status | build |
| P2-01 | Tracking timeline | TODO | Manual statuses and shipment list | build |
| P2-02 | Settlements and commission engine | TODO | Weekly settlement, payable, commission rules | build |
| P2-03 | Reports and exports | TODO | Revenue, P&L, dues, customers, export | build |
| P2-04 | Complaints and expenses | TODO | CRUD, reminders, attachments | build |
| P3-01 | Backup, restore, import | TODO | Encrypted backup, CSV import | build |
| P3-02 | Security and app lock | TODO | PIN + biometric, auto-lock | build |
| P3-03 | Notification reminders | TODO | Dues, follow-ups, backup | build |
| P3-04 | Polish, accessibility, golden tests | TODO | Full QA matrix | build |
| P4-01 | Release signing and APK | TODO | Signed APK installs on phone | build |

## Done this session

- Flutter project scaffolded (`courierdesk`, Android).
- Documentation system seeded.
- Business model, rules, screens and decisions captured.
- All 71 Flutter tests pass (core units + widget tests + responsive overflow).
- `flutter analyze` clean with 0 warnings.
- Android debug APK built successfully.
- Chrome web preview works with CourierDesk branding.
- Documentation validation script (`tool/docs_check.sh`) passes with 0 warnings.

## Next up (ordered)

No new tasks - project is ready for P0-06 git commit and Phase 1 planning.

## Blocked / needs input

None. Branch commission rate to be collected in onboarding; business name/logo/address/bill-number format will be editable defaults.

## Verification

- `flutter analyze`: clean, 0 warnings (confirmed).
- `flutter test`: all 71 tests pass (core, settings, widget, responsive).
- Android debug APK: built successfully (`flutter build apk --debug`).
- Chrome preview: works on http://localhost:8099 with CourierDesk branding.
- Physical device: not yet connected but Chrome iteration complete.

## Handoff notes

- The user approved: offline-first, branch collects and remits weekly, branch keeps a percentage of actual, no source payouts, no COD/extra charges, manual tracking, start fresh, English now/Tamil-ready, physical phone + Chrome testing, signed APK sideload.
- The app name is CourierDesk. Header default is "PC-4 Courier Desk".
- The UI must feel premium: animations, haptics, multiple palettes, light/dark/system, AMOLED, responsive tablet layouts, zero overflow.
- Read `docs/BUSINESS_RULES.md` before touching money.
- Read `docs/UX_UI.md` before touching UI.
