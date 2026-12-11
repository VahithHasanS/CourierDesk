# CourierDesk

CourierDesk is the daily operations cockpit for the PC-4 courier branch in Namakkal. It is built for one busy person: book a parcel in under a minute, know exactly who owes what, update tracking, log complaints, and see the month's profit without opening a notebook.

## Status

Phase 0 — foundation. The app is under active construction. See [`docs/STATE.md`](docs/STATE.md) for the live task board and [`docs/ROADMAP.md`](docs/ROADMAP.md) for the plan.

## Key facts

- Offline-first. All data stays on the device unless the user explicitly exports or shares it.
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
- Full index: [`docs/INDEX.md`](docs/INDEX.md)
