# Release

Last updated: 2026-12-15 IST (D5.7 audit)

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

## Cloud server (instabox pilot)

- Stack: Docker Compose in `infra/` (Caddy :8080, Fastify API,
  PostgreSQL 16) deployed under `/data/home/courierdesk/` on the box.
  Data bind-mounts live in `infra/data/` on the persistent `/data` disk.
- Deploy: push `server/` + `infra/`, create `infra/.env` on the box
  (600, never committed), `docker compose up -d --build`, then
  `instabox port publish <box> 8080` and verify `GET /healthz`.
- Owner account: `docker compose exec api node dist/seed.js <email> <password>`
  (prints nothing secret; the generated pilot password was stored in
  `/data/home/courierdesk/OWNER_LOGIN.txt` on the box only).
- Boot/keepalive/backups: `sudo bash infra/box-setup.sh` installs
  systemd units (stack at boot, 25-min in-box ping, nightly 02:15
  pg_dump). External watchdog: owner's PC cron every 25 min running
  `infra/keepalive/keepalive.sh` with `HEALTH_URL` set to the published
  `/healthz`; optional GitHub Actions schedule mirrors it (secret needed).
- Backup/restore drill: nightly dumps in `infra/backups/` (14 kept);
  pull copies to the owner PC with `instabox pull`; restore with
  `pg_restore` into a scratch DB before trusting a dump.
- Rollback: app rollback stays `git revert` to the tagged checkpoint;
  server rollback is `docker compose down` + redeploy of the previous
  image tag — client data is safe offline regardless.
- Known pilot limits: free-plan idle pause and runtime cooldowns can
  delay sync (first request wakes the box); see docs/SYNC.md.

## Desktop release (v2.0.0)

Linux and Windows ship from the same codebase as Android, at the same version
(2.0.0+6). Toolchains and troubleshooting: [`BUILD.md`](BUILD.md).

### Linux

```sh
tool/build_linux_packages.sh        # release build + .deb + AppImage
```

Artifacts: `courierdesk_2.0.0+6_amd64.deb`, `CourierDesk-2.0.0-x86_64.AppImage`.
Install: `sudo dpkg -i courierdesk_2.0.0+6_amd64.deb`; remove:
`sudo dpkg -r courierdesk` (user data in XDG dirs is kept). The AppImage
runs from any folder, no install. App id: `com.example.courierdesk`
(same as Android).

### Windows

```powershell
.\tool\build_windows_packages.ps1   # release build + zip + installer
```

Artifacts: `CourierDesk-2.0.0-portable.zip` and
`CourierDesk-Setup-2.0.0.exe` (per-user Inno Setup install), produced by
CI's windows job and the script above. CI is configured for this; the
first packaging run at the tag was still in progress at the D5.7 audit —
confirm the run is green before pointing anyone at the artifacts.
Binaries are **unsigned** in v2.0.0: SmartScreen will warn, and that is
documented rather than hidden.

### Verification rules

- Linux release is built and smoke-run on this machine.
- Windows release is built on the owner's PC (and compiled by CI); runtime QA
  is recorded on the Windows machine. Never call a CI compile "tested".
- Android is rebuilt at 2.0.0+6 and regression-tested before tagging.
- Tag `v2.0.0` only after the D5 QA matrix passes; `v1.2.0` stays available as
  the rollback point.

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

### v2.0.0 — 2026-12-15

- Version: `2.0.0+6`, git tag `v2.0.0`. Desktop edition (Linux + Windows)
  plus the folded-in Phase 3/4 features (Remittance, Invoices, complaint
  Tracking ID/raise-from-bill, roles & admin-approved resets); schema v8,
  backup v5, server migrations 0003–0005 (all deployed to the pilot box).
- Android APK: `app-release.apk` (79.0 MB), SHA-256
  `8a91123894b59ac81658e177aa10917d71b113b15b7f8b94e4b8a5d03f29b9be`;
  signing unchanged (certificate SHA-256
  `cb35b93beebb6b5965f04899cbcbf54a80a0af9939c8a3ab07d029d00927e8dc`).
  Installs over 1.2.0 with data retained (verified on SM A146B).
- Linux: `courierdesk_2.0.0+6_amd64.deb` SHA-256
  `6a2dc28c66573f2b871854023a7f9054401847a110ebc8aef86e8f719866dee9`;
  `CourierDesk-2.0.0-x86_64.AppImage` SHA-256
  `23af3d3ba177665780dc0b63a7d53de235b391e60ec216f3988c386698655b58`.
  Verified by extract/install/run + AppImage extract/run (D5.3).
- Windows: portable zip + setup exe from CI's windows job
  (`courierdesk-windows-release` artifacts) — CI configured; first
  packaging run at the tag in progress at the D5.7 audit (GitHub API),
  so artifact availability was not yet verified. **Unsigned**; runtime
  QA pending on the owner's PC.
- Verified: 459 tests green, `tool/verify.sh` + `desktop_check.sh` pass,
  D5.5 QA matrix (waivers recorded), on-device sign-in/sync + Phase 3
  flows on SM A146B. Rollback point remains `v1.2.0`.

## Server redeploy (instabox pilot)

1. Commit code. Push changed files: `instabox push box-663e0b ./server/src/sync.ts /data/home/courierdesk/server/src/sync.ts` (single files), or push whole `server/`+`infra/` trees after committing (directory push sends tracked files only).
2. `instabox exec box-663e0b -- 'cd /data/home/courierdesk/infra && docker compose up -d --build api'` — migrations run on API boot (watch logs for `migration applied`).
3. Verify: `curl https://8080-agrgw5jsxyxdhp4yni7tgzk2ku.instabox.tech/healthz` and `node server/scripts/smoke.mjs` with owner env (smoke uses a throwaway device; it revokes itself at the end via refresh-reuse — expected).
4. Keepalive on a new PC: install cron `*/25 * * * * HEALTH_URL=<published>/healthz infra/keepalive/keepalive.sh` (see docs/SYNC.md). GitHub Actions schedule mirrors it when the `HEALTH_URL` secret is set.
