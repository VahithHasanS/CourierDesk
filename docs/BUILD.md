# Build and Toolchain Guide

Last updated: 2026-12-15 IST (D5.7 audit)
Verified on: Ubuntu 26.04.1 LTS (GNOME Wayland), Flutter 3.47.5, Dart 3.13.4

This guide covers Android (existing), Linux desktop (primary development) and
Windows desktop (target; CI compiles it, runtime QA still needs the owner's
Windows PC). Packaging is covered in [`RELEASE.md`](RELEASE.md).

## 1. Pinned versions

| Tool | Version | Notes |
|---|---|---|
| Flutter | 3.47.5 stable | Do not upgrade mid-phase without an ADR |
| Dart | 3.13.4 | Bundled with Flutter |
| Android SDK | 36.0.0 | Platforms 31–37 installed |
| JDK | 21 | OpenJDK 21.0.13.1 |
| Ubuntu | 24.04+ | Verified on 26.04 |
| Windows | 10/11 x64 | Visual Studio 2022 required |
| CMake | 3.13+ | Flutter Linux/Windows requirement |

`tool/versions.env` is the machine-readable copy. `tool/check_env.sh` checks the
important ones.

## 2. Linux desktop

### 2.1 System packages

```sh
sudo apt-get update
sudo apt-get install -y \
  clang cmake ninja-build pkg-config \
  libgtk-3-dev liblzma-dev libstdc++-12-dev \
  libsecret-1-dev libjsoncpp-dev \
  libnotify-dev \
  libcups2-dev libgnutls28-dev libavahi-client-dev \
  libsqlite3-dev libglu1-mesa \
  xvfb imagemagick \
  grim gnome-screenshot
```

Why each group:

- **gtk/cmake/ninja** — Flutter Linux runner.
- **libsecret/jsoncpp** — `flutter_secure_storage` (sync tokens).
- **libnotify** — `flutter_local_notifications` Linux.
- **cups + gnutls + avahi** — `printing` (CUPS API needs both dev packages).
- **sqlite3** — native database tooling; the app bundles SQLite via
  `sqlite3_flutter_libs` through `drift_flutter`.
- **xvfb** — headless widget/integration runs and screenshots.
- **grim/gnome-screenshot** — evidence screenshots on Wayland (see 2.5).

### 2.2 Enable targets

```sh
flutter config --enable-linux-desktop --enable-windows-desktop
flutter doctor -v
```

Expected: `[✓] Linux toolchain`.

### 2.3 Run

```sh
flutter pub get
flutter run -d linux
```

Debug build:

```sh
flutter build linux --debug
./build/linux/x64/debug/bundle/courierdesk
```

Release build:

```sh
flutter build linux --release
./build/linux/x64/release/bundle/courierdesk
```

### 2.4 Headless smoke (CI / no physical display)

```sh
Xvfb :99 -screen 0 1600x1000x24 &
DISPLAY=:99 ./build/linux/x64/debug/bundle/courierdesk &
sleep 5
DISPLAY=:99 import -window root /tmp/courierdesk-smoke.png
```

For integration tests:

```sh
xvfb-run -a flutter test integration_test -d linux
```

### 2.5 Screenshots on Wayland

`grim` fails on GNOME Wayland (`wlr-screencopy` unavailable) and the GNOME
screenshot D-Bus method can be denied. Reliable options:

1. `gnome-screenshot -f /path.png` (may prompt once).
2. Run the app under `Xvfb` and capture with ImageMagick `import`.
3. Use the desktop's interactive screenshot tool and save to
   `docs/evidence/desktop/`.

Record which method was used; never claim a real-desktop screenshot if it came
from Xvfb.

## 3. Windows desktop

### 3.1 Prerequisites

- Windows 10/11 x64.
- Visual Studio 2022 with **Desktop development with C++**:
  - MSVC v143, Windows 10/11 SDK, CMake tools.
- Flutter 3.47.5 on `PATH`.
- Git.

```powershell
flutter config --enable-windows-desktop
flutter doctor -v
```

### 3.2 Build

```powershell
flutter pub get
flutter run -d windows
flutter build windows --release
```

Output: `build\windows\x64\runner\Release\`.

### 3.3 Package

- Portable zip + installer: `tool/build_windows_packages.ps1` (see 3.4).
- MSIX: only with a code-signing certificate; see `RELEASE.md`.

## 4. Android regression

Desktop work must not break mobile. Before every D-phase commit:

```sh
flutter build apk --debug
```

Release APK signing uses the git-ignored `android/key.properties`; never commit
it or the keystore.

## 5. CI

Workflow: `.github/workflows/ci.yml`.

| Job | Runner | What it proves |
|---|---|---|
| `gate` | ubuntu-latest | format, analyze, test, docs check |
| `linux-build` | ubuntu-latest | Linux release build + tarball (the `.deb`/AppImage are packaged locally by `tool/build_linux_packages.sh`, not by this job) |
| `windows-build` | windows-latest | Windows release compile + packaging script (portable zip + Inno installer, uploaded as artifacts) |
| `android-debug` | ubuntu-latest | Android debug build |

CI installs the same apt packages. Windows CI compiles only; runtime QA is manual
on the owner's Windows PC. Never describe a Windows CI compile as "runtime
tested".

Two runner details worth keeping (both cost a red build once):

- **Do not point `PUB_CACHE` inside the workspace.** `subosito/flutter-action`
  keeps its cache outside the repo by default; when `PUB_CACHE` was set to
  `${{ github.workspace }}/.pub-cache`, `tool/docs_check.sh` walked the package
  sources and reported 61 broken README links. `tool/docs_check.sh` also skips
  `.pub-cache` defensively.
- **Windows runners may lack `unzip`**, which the flutter-action setup script
  needs to extract the SDK. The `windows-build` job installs it with Chocolatey
  and appends the shim folder to `GITHUB_PATH` before calling the action.

## 6. Clean rebuild

```sh
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build linux --debug
```

If plugins were added/removed:

```sh
flutter pub get
flutter build linux --debug   # regenerates generated_plugin_registrant
```

## 7. Troubleshooting

| Error | Fix |
|---|---|
| `GTK 3.0 development libraries are required` | `sudo apt install libgtk-3-dev` |
| `Package gnutls was not found` / `avahi-client` | `sudo apt install libgnutls28-dev libavahi-client-dev` |
| `libsecret` missing at build | `sudo apt install libsecret-1-dev libjsoncpp-dev` |
| `libnotify` missing | `sudo apt install libnotify-dev` |
| Printing plugin fails | `sudo apt install libcups2-dev` and ensure `pkg-config --exists cups` |
| `docs_check` fails on pino links | Fixed: the checker skips `node_modules`/`dist` — if it recurs, pull the latest `tool/docs_check.sh` rather than deleting trees |
| Web build breaks after desktop imports | Move desktop-only code behind conditional imports/stubs |
| `flutter test` passes but desktop overflows | Add desktop sizes to the widget test; use `LayoutBuilder` |
| Window invisible on second monitor | Clamp restored bounds in `window_manager` |
| Windows build fails on CMake | Install VS 2022 C++ workload + Windows SDK |
| MSIX install blocked | Needs a trusted signing certificate; use the portable zip for now |
| `adb` device conflicts | Use `~/Android/Sdk/platform-tools/adb`, one adb at a time |

## 8. Related documents

- [`DESKTOP.md`](DESKTOP.md)
- [`DESKTOP_TASKS.md`](DESKTOP_TASKS.md)
- [`AGENT_PLAYBOOK.md`](AGENT_PLAYBOOK.md)
- [`RELEASE.md`](RELEASE.md)
- [`TESTING.md`](TESTING.md)
- [`MEMORY.md`](MEMORY.md)

## Linux packaging (D5.3)

`tool/build_linux_packages.sh` builds the release bundle and packages it:

- `.deb` — bundle under `/opt/courierdesk`, `/usr/bin/courierdesk`
  symlink, desktop entry, hicolor icons (16–512 from
  `assets/icons/icon-1024.png`). Depends: `libc6 (>= 2.34), libgtk-3-0,
  libsecret-1-0`. Install: `sudo dpkg -i build/linux-packages/courierdesk_<ver>_amd64.deb`;
  remove: `sudo dpkg -r courierdesk` (user data in XDG dirs is kept).
- AppImage — `CourierDesk-<ver>-x86_64.AppImage` via appimagetool
  (downloaded once into the output dir if missing; skipped with a warning
  when unavailable — the .deb always builds).

`SKIP_BUILD=1` repackages the existing release bundle. Requires
ImageMagick (`convert`) and `dpkg-deb`. Verification record:
`docs/evidence/desktop/d5.3-linux-packaging.md`.

### 3.4 Packaging script (D5.4)

`tool/build_windows_packages.ps1` builds the release bundle, zips it as
`CourierDesk-<version>-portable.zip`, and compiles
`tool/windows/courierdesk.iss` (Inno Setup 6) into
`CourierDesk-Setup-<version>.exe` when ISCC is available — per-user
install (no admin), shortcuts, uninstaller. CI's windows job is configured
to run the same script (`-SkipBuild` after its release build) and upload
both artifacts; the first packaging run at tag `v2.0.0` was still in
progress at the D5.7 audit, so treat CI artifact availability as pending
until that run is green. The exe icon is the parcel mark
(`windows/runner/resources/app_icon.ico`, generated from
`assets/icons/icon-1024.png`). Runtime install QA is on the owner's
Windows PC; see `docs/evidence/desktop/d5.4-windows-packaging.md`.
