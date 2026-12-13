# Risks

Last updated: 2026-12-13 IST (handover pass)

| ID | Risk | Likelihood | Impact | Mitigation | Owner |
|---|---|---|---|---|---|
| R-01 | Commission rate unknown or wrong | High | High | Required onboarding field, live example, editable rules, report flag, never fabricate | build/user |
| R-02 | Single-device data loss or phone failure | Medium | Critical | Plain JSON backups (ADR-016, user-stored), rotating local snapshots, export, documented restore drill | build |
| R-03 | No tablet test device | Medium | Medium | Responsive widget tests, goldens, Chrome widths, structural breakpoints | build |
| R-04 | Physical phone unavailable during build | Medium | Medium | Chrome preview, APK sideload, test when connected; never claim device testing | user/build |
| R-05 | Scope creep into cloud, COD, OCR, roles | High | High | v1 scope in PRODUCT, phase gates, decisions log | user/build |
| R-06 | Documentation drifts from code | Medium | High | AGENTS contract, docs-sync agent, CI docs check, same-commit updates | build |
| R-07 | Money rounding or timezone bugs | Medium | Critical | Paise integers, IST date handling, unit tests, reconciliation reports | build |
| R-08 | Bill numbering duplicates | Low | High | Transactional counters, unique index, concurrency test | build |
| R-09 | Android fragmentation / plugin issues | Medium | Medium | Min SDK 24, test on target phone, pin compatible versions, avoid exotic plugins | build |
| R-10 | Performance degrades with years of data | Medium | Medium | Indexes, pagination, SQL aggregates, 10k-bill benchmark | build |
| R-11 | PDF/font rendering issues on device | Medium | Medium | Bundle fonts, test A5 portrait bills/statements and the A4 report, share/print on device | build |
| R-12 | Cloud sync conflicts / silent overwrite | Medium | High | Version-checked pushes (never silent LWW for money), conflict inbox with Keep mine/Use server, append-only payments + activity, wipe guards with regression tests | build |
| R-13 | Keystore lost, updates impossible | Low | Critical | Generate once, two offline backups, document in RELEASE, never commit. v1.0.0 keystore: ~/.courierdesk/keystore.jks + git-ignored android/key.properties (back both up) | user |
| R-14 | User finds the app too complex | Medium | High | 60-second bill flow, progressive disclosure, onboarding, customer testing | build/user |
| R-15 | Tamil localisation delay | Low | Low | ARB from day one, Tamil fonts bundled, translate later | build |

| R-16 | instabox free-plan pauses/cooldowns make the pilot server intermittently unreachable | High | Medium | Offline-first design (sync waits, nothing blocks), external 25-min watchdog + wake-on-request, nightly backups; revisit paid always-on hosting after pilot | user/build |
| R-17 | Owner pilot password shared outside the box | Low | High | Password exists only on the box (OWNER_LOGIN.txt, 600); rotate via Settings → Cloud sync → Change password; never commit it | user |

## Desktop edition risks (v2.0.0)

| Risk | Impact | Mitigation |
|---|---|---|
| Desktop work regresses Android | Shipped app breaks | Separate shell/router (ADR-026); mobile tests stay green every task; `v1.2.0` fallback |
| Windows never runtime-tested | Unknown UI/install defects | Owner's Windows PC + CI compile; QA matrix requires a real run before the tag |
| Linux reminder limits mistaken for a bug | User misses a due bill | In-app scheduler + explicit copy in Settings and release notes (ADR-032) |
| Secure storage unavailable without a keyring | Session-only sync login | Capability check + visible message; never silently lose tokens |
| Duplicated business logic on desktop | Wrong money numbers | Reuse controllers/insights; review rule; tests compare desktop output to Insights |
| 10k-row grids jank | Slow month-end work | Virtualised grid, budgets recorded, performance task in D5 |
| Packaging/signing gaps | Install friction | `.deb`/AppImage/zip/Inno first, code signing later and documented |
| Scope creep into Tier 2 | Release slips | Tier 1 frozen; Tier 2 items need their own ADR and task |
| Docs drift while building fast | Next model repeats mistakes | Playbook, task board, evidence log, `tool/verify.sh`, docs-sync audit |

## Review cadence

Review this register at every milestone. Add new risks; close mitigated ones with a note in the journal. A risk with no owner is not managed.
