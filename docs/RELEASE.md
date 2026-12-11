# Release

Last updated: 2026-12-11 14:08 IST

## Release path for v1

Signed APK sideload onto the branch phone. No Play Store account is required. Keep the door open for Play Store later.

## Versioning

- `pubspec.yaml` `version: MAJOR.MINOR.PATCH+BUILD`.
- Bump PATCH for fixes, MINOR for features, MAJOR for a breaking data or UX change.
- Increment BUILD for every distributed APK.
- Tag releases in Git: `v1.0.0`.
- Record every release in `CHANGELOG.md` and `docs/STATE.md`.

## Signing

1. Generate a release keystore once, on a trusted machine:

```sh
keytool -genkeypair -v \
  -keystore ~/.courierdesk/keystore.jks \
  -keyalg RSA -keysize 4096 -validity 10000 \
  -alias courierdesk
```

2. Store the keystore and passwords outside the repository, backed up in two safe places. Losing it prevents updating the installed app.
3. Create `android/key.properties` (never committed):

```properties
storePassword=...
keyPassword=...
keyAlias=courierdesk
storeFile=/absolute/path/to/keystore.jks
```

4. Configure `android/app/build.gradle.kts` to read `key.properties` for release builds. Keep debug signing for debug builds.
5. Confirm `.gitignore` excludes `key.properties`, `*.jks`, `*.keystore` and `android/app/*.jks`.

## Build

```sh
flutter clean
flutter pub get
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --release
```

Artifact: `build/app/outputs/flutter-apk/app-release.apk`.

For a Play Store future: `flutter build appbundle --release`.

## Install and update

1. Copy the APK to the phone (USB, nearby share, or a local file share).
2. Allow install from the file manager/browser when prompted.
3. Install over the previous version; data is retained because the application id and signing key are unchanged.
4. Open the app and verify the dashboard totals and a sample bill.
5. Keep the previous APK until the new one is verified.

## Pre-release checklist

- [ ] Version and build number bumped.
- [ ] `CHANGELOG.md` updated.
- [ ] `docs/STATE.md` verification section current.
- [ ] `dart format`, `flutter analyze`, `flutter test`, `tool/docs_check.sh` pass.
- [ ] Debug and release APKs built.
- [ ] Fresh install and upgrade install tested.
- [ ] Backup exported and restore tested on a copy.
- [ ] Phone, tablet width, 320 px width and text scale 2.0 checked.
- [ ] No secrets or keystore in Git.
- [ ] Release notes prepared for the user.

## Play Store (future)

Requires a developer account, privacy policy, store listing, screenshots, content rating, data safety declaration and a signed AAB. Because the app is offline and stores customer data locally, the privacy policy must be explicit. Do not publish until the user approves.

## Rollback

Keep the previous signed APK. Reinstall it over the new version only if the signing key is unchanged; database migrations may not be reversible, so restore the pre-update backup if a schema change is involved.

## Release record

### v1.0.0 — 2026-12-11

- Version: `1.0.0+3` at tag (builds +1..+3; +3 adds Share backup fix), git tag `v1.0.0`.
- Artifact: `build/app/outputs/flutter-apk/app-release.apk` (~70 MB), built with `flutter build apk --release`.
- Signing: project keystore `~/.courierdesk/keystore.jks` (alias `courierdesk`, RSA-4096); passwords only in git-ignored `android/key.properties` on the build machine. Back up BOTH files in two safe places — losing them makes updates impossible (R-13).
- Certificate SHA-256 (public): `cb35b93beebb6b5965f04899cbcbf54a80a0af9939c8a3ab07d029d00927e8dc`
- Verified: `apksigner verify --print-certs` ✓, `flutter analyze` clean, `flutter test` 93/93, debug APK builds.
- Device verification: installed and live-tested on SM A146B (Android 15) — onboarding, bill create/print/part-pay, restart persistence, backup export/restore/reset cycle, reminder permission + scheduled alarm, share-sheet backup. All passed (see journal 2026-12-11).
