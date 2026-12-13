# CourierDesk

CourierDesk is the daily operations cockpit for the PC-4 courier branch in Namakkal. It is built for one busy person: book a parcel in under a minute, know exactly who owes what, update tracking, log complaints, and see the month's profit without opening a notebook.

## Status

**v1.2.0 shipped (2026-12-13, git tag `v1.2.0`)** — offline-first Android app with opt-in cloud sync to the owner's instabox server. See [`docs/STATE.md`](docs/STATE.md) for the live task board and [`docs/SYNC.md`](docs/SYNC.md) for the sync system.

## Key facts

- Offline-first. All data lives on the device; optional cloud sync to the owner's own instabox server (no third-party cloud, no analytics).
- Money is stored in integer paise. Payment status is derived from the payment ledger.
- English at launch, Tamil-ready.
- Android phone and tablet now; Windows and Linux are a future target.
- Signed APK sideload is the v1 release path.

## Develop

```sh
flutter pub get
dart format .
flutter analyze
flutter test
flutter run -d chrome          # fast visual iteration
flutter run -d <device-id>     # physical Android phone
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
```

Release signing and installation are documented in [`docs/RELEASE.md`](docs/RELEASE.md). The release keystore must never be committed.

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
- Full index: [`docs/INDEX.md`](docs/INDEX.md)
