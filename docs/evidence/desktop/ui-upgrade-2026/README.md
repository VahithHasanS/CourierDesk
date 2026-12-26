# Desktop UI upgrade evidence (2026-12-26)

Owner-approved concept images: `/home/vahith-hasan/Drives/D Drive/Project Reviews/PC-4` (outside repo, not copied).

- `before-shell.png` — live app before Phase 1 (light rail), Xvfb.
- `phase1-shell.png` — after Phase 1 (dark rail), Xvfb.
- `phase23-dashboard.png` — Dashboard with New bill/New bulk/Customise actions.
- `phase23-customers.png` — Customers with KPI-card stats strip.
- `phase23-bills.png` — Bills workspace (divided stats strip kept per concept).

Honest limit: Xvfb has no window manager; forced row-click detail
screenshots were unreliable, so detail-pane widgets (tracking stepper,
customer hero, complaint timeline) are verified by workspace widget tests
(`test/desktop/desktop_ui_upgrade_test.dart` + workspace suites) instead.
No live-client data was used for screenshots beyond the owner's own
desktop profile on this machine; no records were created/edited/deleted.
