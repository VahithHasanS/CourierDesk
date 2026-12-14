# CourierDesk

CourierDesk is the daily operations cockpit for the PC-4 courier branch in Namakkal. It is built for one busy person: book a parcel in under a minute, know exactly who owes what, update tracking, log complaints, and see the month's profit without opening a notebook.

## Status

**v1.2.0 shipped (2026-12-13, git tag `v1.2.0`)** — offline-first Android app with opt-in cloud sync to the owner's instabox server.

**v2.0.0 shipped (2026-12-15, git tag `v2.0.0`)** — Linux and Windows desktop editions from the same codebase, with a keyboard-first shell, dense grids and the same ledger; plus Remittance statements, customer Invoices, complaint Tracking IDs and role-based logins. Spec [`docs/DESKTOP.md`](docs/DESKTOP.md), board [`docs/DESKTOP_TASKS.md`](docs/DESKTOP_TASKS.md), artifacts and checksums in [`docs/RELEASE.md`](docs/RELEASE.md). See [`docs/STATE.md`](docs/STATE.md) for the live task board and [`docs/SYNC.md`](docs/SYNC.md) for the sync system.

## Key facts

- Offline-first. All data lives on the device; optional cloud sync to the owner's own instabox server (no third-party cloud, no analytics).
- Money is stored in integer paise. Payment status is derived from the payment ledger.
- English at launch, Tamil-ready.
- Android phone and tablet now; Linux and Windows desktop at v2.0.0; macOS enabled later.
- Signed APK sideload is the Android release path; desktop ships as `.deb`/AppImage and portable zip/installer.

## Develop

```sh
flutter pub get
dart format .
flutter analyze
flutter test
tool/verify.sh                 # format + analyze + tests + docs gate
tool/check_env.sh --desktop    # toolchain report (Linux desktop)
flutter run -d chrome          # fast visual iteration
flutter run -d <device-id>     # physical Android phone
flutter run -d linux           # Linux desktop (this machine)
flutter run -d windows         # Windows desktop (Windows PC only)
```

Backend (server/ + infra/, Docker Compose — also runs on the instabox box):

```sh
docker compose -f infra/docker-compose.yml up --build   # Caddy :8080, API, Postgres
node server/scripts/smoke.mjs                            # end-to-end API smoke (env: BASE_URL/OWNER_EMAIL/OWNER_PASSWORD)
```

Use `flutter devices` to find the phone. For Android USB debugging: enable Developer Options, enable USB debugging, connect the cable, accept the prompt.

## Build

```sh
flutter build apk --debug
flutter build apk --release
flutter build linux --debug
flutter build linux --release
flutter build windows --release      # Windows PC only; Flutter has no cross-compile
```

Toolchains, system packages, headless runs and troubleshooting: [`docs/BUILD.md`](docs/BUILD.md). Release signing and installation: [`docs/RELEASE.md`](docs/RELEASE.md). The release keystore must never be committed.

## Project memory

A fresh agent should start at [`AGENTS.md`](AGENTS.md), then read [`docs/STATE.md`](docs/STATE.md), [`docs/MEMORY.md`](docs/MEMORY.md) and [`docs/OPEN_QUESTIONS.md`](docs/OPEN_QUESTIONS.md).

## Documentation map

- Product and scope: [`docs/PRODUCT.md`](docs/PRODUCT.md)
- Requirements: [`docs/REQUIREMENTS.md`](docs/REQUIREMENTS.md)
- UX, screens, design system: [`docs/UX_UI.md`](docs/UX_UI.md)
- Architecture: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)
- Data model: [`docs/DATA_MODEL.md`](docs/DATA_MODEL.md)
- Business rules: [`docs/BUSINESS_RULES.md`](docs/BUSINESS_RULES.md)
- Testing: [`docs/TESTING.md`](docs/TESTING.md)
- Decisions: [`docs/DECISIONS.md`](docs/DECISIONS.md)
- Risks: [`docs/RISKS.md`](docs/RISKS.md)
- Open questions: [`docs/OPEN_QUESTIONS.md`](docs/OPEN_QUESTIONS.md)
- Glossary: [`docs/GLOSSARY.md`](docs/GLOSSARY.md)
- Cloud sync protocol, deployment and operations: [`docs/SYNC.md`](docs/SYNC.md)
- Desktop edition: [`docs/DESKTOP.md`](docs/DESKTOP.md)
- Desktop task board: [`docs/DESKTOP_TASKS.md`](docs/DESKTOP_TASKS.md)
- Working method for any model: [`docs/AGENT_PLAYBOOK.md`](docs/AGENT_PLAYBOOK.md)
- Builds and toolchains: [`docs/BUILD.md`](docs/BUILD.md)
- Desktop design system: [`docs/DESIGN_SYSTEM_DESKTOP.md`](docs/DESIGN_SYSTEM_DESKTOP.md)
- Full index: [`docs/INDEX.md`](docs/INDEX.md)
