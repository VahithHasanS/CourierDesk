# Risks

Last updated: 2026-12-11 14:08 IST

| ID | Risk | Likelihood | Impact | Mitigation | Owner |
|---|---|---|---|---|---|
| R-01 | Commission rate unknown or wrong | High | High | Required onboarding field, live example, editable rules, report flag, never fabricate | build/user |
| R-02 | Single-device data loss or phone failure | Medium | Critical | Encrypted backups, rotating local snapshots, export, documented restore drill | build |
| R-03 | No tablet test device | Medium | Medium | Responsive widget tests, goldens, Chrome widths, structural breakpoints | build |
| R-04 | Physical phone unavailable during build | Medium | Medium | Chrome preview, APK sideload, test when connected; never claim device testing | user/build |
| R-05 | Scope creep into cloud, COD, OCR, roles | High | High | v1 scope in PRODUCT, phase gates, decisions log | user/build |
| R-06 | Documentation drifts from code | Medium | High | AGENTS contract, docs-sync agent, CI docs check, same-commit updates | build |
| R-07 | Money rounding or timezone bugs | Medium | Critical | Paise integers, IST date handling, unit tests, reconciliation reports | build |
| R-08 | Bill numbering duplicates | Low | High | Transactional counters, unique index, concurrency test | build |
| R-09 | Android fragmentation / plugin issues | Medium | Medium | Min SDK 24, test on target phone, pin compatible versions, avoid exotic plugins | build |
| R-10 | Performance degrades with years of data | Medium | Medium | Indexes, pagination, SQL aggregates, 10k-bill benchmark | build |
| R-11 | PDF/font rendering issues on device | Medium | Medium | Bundle fonts, test A4 and 80 mm, share/print on device | build |
| R-12 | Future cloud sync conflicts | Medium | High | Sync-ready keys and timestamps, opt-in design, conflict strategy before implementation | build |
| R-13 | Keystore lost, updates impossible | Low | Critical | Generate once, two offline backups, document in RELEASE, never commit. v1.0.0 keystore: ~/.courierdesk/keystore.jks + git-ignored android/key.properties (back both up) | user |
| R-14 | User finds the app too complex | Medium | High | 60-second bill flow, progressive disclosure, onboarding, customer testing | build/user |
| R-15 | Tamil localisation delay | Low | Low | ARB from day one, Tamil fonts bundled, translate later | build |

## Review cadence

Review this register at every milestone. Add new risks; close mitigated ones with a note in the journal. A risk with no owner is not managed.
