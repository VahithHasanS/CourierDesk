# D0 — Desktop foundation

- Date: 2026-12-13 12:50 IST
- Agent/model: Big Pickle (OpenCode)
- Branch: `feat/desktop`
- Base commit: `f5882f3` (main, docs handover)
- Status: PASS (Linux verified; Windows not applicable in D0)

## Environment

- OS: Ubuntu 26.04.1 LTS, GNOME **Wayland**
- Flutter 3.47.5 · Dart 3.13.4 · Android SDK 36 · JDK 21
- Display used for evidence: **Xvfb :99, 1440×900×24** (not a physical display)
- Window sizes tested: 1280×720 window on a 1440×900 screen
- Text scales tested: 1.0 (baseline run only; the matrix starts in D1)
- Themes tested: whatever the saved preference is on this machine (dark)

## What changed

- Branch `feat/desktop`; `v1.2.0` tag kept as the fallback.
- Installed the Linux desktop toolchain (GTK3, libsecret, libjsoncpp, libnotify,
  CUPS + gnutls/avahi, SQLite, GLU, Xvfb, ImageMagick, grim, gnome-screenshot).
- Enabled Linux and Windows desktop targets in Flutter config.
- Built and launched the **unchanged** app on Linux; captured a headless
  screenshot.
- `pubspec.lock` committed; `.gitignore` no longer ignores it.
- Added `tool/versions.env`, `tool/check_env.sh`, `tool/verify.sh`,
  `tool/desktop_check.sh`.
- Extended `tool/docs_check.sh` (desktop docs required, task-board check, link
  scan skips `node_modules`/`dist`/`vendor`/`.history`/`coverage`).
- Added `.github/workflows/ci.yml` (gate, Linux build + tarball, Windows
  compile, Android debug).
- Wrote the desktop handover docs and updated every mapped document; ADR-026..035.

## Commands and results

| Command | Result |
|---|---|
| `dart format --output=none --set-exit-if-changed .` | 0 changed |
| `flutter analyze` | No issues found! |
| `flutter test` | 134/134 passed |
| `bash tool/docs_check.sh` | PASSED with 0 warnings |
| `tool/check_env.sh --desktop` | PASSED |
| `flutter build linux --debug` | ✓ Built `build/linux/x64/debug/bundle/courierdesk` |
| `tool/verify.sh` | RESULT: PASSED (format, analyze, test, docs) |
| `tool/desktop_check.sh` | RESULT: PASSED (gate + Linux build + headless smoke: screenshot ok, startup log clean) |

Baseline gate before any change (same machine): format 0 changed · analyze clean
· 134/134 tests · docs 0 warnings.

## Screenshots

| Path | What it shows |
|---|---|
| `docs/evidence/desktop/d0-baseline-xvfb-1440x900.png` | The unchanged Android UI running as a Linux desktop window (1280×720) under Xvfb, 1440×900 root |

The screenshot came from **Xvfb**, not a physical display. `grim` cannot capture
on GNOME Wayland here and the GNOME Shell screenshot D-Bus method is denied;
the documented workaround is in `docs/BUILD.md` §2.5.

## Mobile regression

- [x] Existing widget tests pass (134/134, includes the mobile overflow matrix)
- [x] Overflow tests pass at 320 px / 200 %
- [ ] Android debug build — not rebuilt in D0 (no shared code changed); CI runs it

## Desktop verification

- [x] Linux debug build succeeds
- [x] App launches and renders (window present, 5101 distinct colours, no startup exception)
- [x] Headless smoke reproducible via `tool/desktop_check.sh`
- [ ] 900/1024/1280/1440/1920 matrix — starts in D1 (no desktop UI exists yet)
- [ ] Windows build/run — **not verified**: no Windows host here; CI compiles it

## Known limitations / follow-ups

- Windows runtime QA requires the owner's Windows PC.
- CI is inert until the repository is pushed to GitHub (SSH auth missing).
- CI installs the same apt packages; the first CI run will validate that list.

## Reviewer note

D0 deliberately changes no app code. The only runtime evidence is that the
existing UI starts as a desktop window; architecture work begins in D1.
