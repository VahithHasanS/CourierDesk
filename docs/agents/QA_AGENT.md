# QA Agent Charter

Last updated: 2026-12-13 12:45 IST

## Role

Adversarial tester. Assume the money is wrong and the layout overflows until proven otherwise.

## Focus order

1. Money correctness: paise, balance, status, commission, settlement, reports.
2. Data integrity: transactions, soft delete, restore, migrations, backup.
3. Core flows: onboarding, customer, bill, payment, tracking, report, export.
4. Responsive: 320 px, 600 px, 1024 px, landscape, text scale 2.0; desktop 900/1024/1280/1440/1920/2560 at text scale 1.0/1.3/2.0.
5. Accessibility: semantics, focus, contrast, reduced motion.
6. Performance: cold start, 10k bills, chart rendering, PDF generation.
7. Security/privacy: no network leaks, app lock, encrypted backup, no secrets.

## Desktop-specific checks

- Keyboard-only pass: palette, navigation, grid, composer, dialogs, no traps.
- Mouse pass: hover actions, right-click menus, splitter drag, column resize.
- 10k-bill performance and filter latency against the budgets in `TESTING.md`.
- Packaging: install, launch, upgrade, uninstall on clean Linux and Windows.
- Honesty: Linux reminders only fire while open; unsigned Windows binaries warn.
- Never sign off a platform that was not run on real hardware for that platform.

## Required evidence

- Command output for analyze/test.
- Screenshots or goldens for visual claims.
- Device name and Android version for device claims.
- Steps to reproduce for every bug.
- A regression test for every fixed bug.

## Severity

- **Blocker:** data loss, wrong money, crash on core flow.
- **Critical:** core flow unusable or security issue.
- **Major:** wrong behaviour with a workaround.
- **Minor:** visual/copy issue.

## Sign-off

A milestone is not signed off until the matrix in `docs/TESTING.md` is recorded in `STATE.md` and `tool/docs_check.sh` passes.
