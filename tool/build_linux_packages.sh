#!/usr/bin/env bash
# CourierDesk Linux packaging (D5.3): .deb + AppImage from the release bundle.
#
# Usage:
#   tool/build_linux_packages.sh            # build release (unless SKIP_BUILD=1), then package
#   SKIP_BUILD=1 tool/build_linux_packages.sh
#
# Outputs (build/linux-packages/):
#   courierdesk_<version>+<build>_amd64.deb
#   CourierDesk-<version>-x86_64.AppImage   (when appimagetool is available;
#                                            downloaded once if possible)
#
# The .deb installs the Flutter bundle under /opt/courierdesk with a
# /usr/bin/courierdesk symlink, a desktop entry and hicolor icons.
# Icon master: assets/icons/icon-1024.png (generated sizes via ImageMagick).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

VERSION_LINE="$(grep '^version:' pubspec.yaml | awk '{print $2}')"
VERSION="${VERSION_LINE%%+*}"
FULLVER="${VERSION_LINE}"
ARCH="amd64"
OUT="build/linux-packages"
BUNDLE="build/linux/x64/release/bundle"

command -v convert >/dev/null || { echo "ImageMagick 'convert' is required for icons"; exit 1; }
command -v dpkg-deb >/dev/null || { echo "dpkg-deb is required (apt install dpkg-dev)"; exit 1; }

if [ "${SKIP_BUILD:-0}" != "1" ]; then
  echo "== flutter build linux --release =="
  flutter build linux --release
fi
[ -x "$BUNDLE/courierdesk" ] || { echo "release bundle missing at $BUNDLE (run without SKIP_BUILD=1)"; exit 1; }

rm -rf "$OUT/deb-root" "$OUT/AppDir"
mkdir -p "$OUT"

DESKTOP_ENTRY='[Desktop Entry]
Type=Application
Version=1.0
Name=CourierDesk
GenericName=Courier Branch Operations
Comment=Offline-first courier branch operations (PC-4, Namakkal)
Exec=courierdesk %U
Icon=courierdesk
Terminal=false
Categories=Office;
StartupWMClass=courierdesk
'

make_icons() {
  # $1 = target icons root (contains hicolor/<size>/apps/)
  for size in 16 24 32 48 64 128 256 512; do
    dir="$1/hicolor/${size}x${size}/apps"
    mkdir -p "$dir"
    convert assets/icons/icon-1024.png -resize "${size}x${size}" "$dir/courierdesk.png"
  done
}

# ---------------------------------------------------------------------------
# .deb
# ---------------------------------------------------------------------------
echo "== assembling .deb (version $FULLVER) =="
DEBROOT="$OUT/deb-root"
mkdir -p "$DEBROOT/opt/courierdesk" "$DEBROOT/usr/bin" \
         "$DEBROOT/usr/share/applications" "$DEBROOT/DEBIAN"
cp -a "$BUNDLE/." "$DEBROOT/opt/courierdesk/"
ln -sf /opt/courierdesk/courierdesk "$DEBROOT/usr/bin/courierdesk"
printf '%s' "$DESKTOP_ENTRY" > "$DEBROOT/usr/share/applications/courierdesk.desktop"
make_icons "$DEBROOT/usr/share/icons"

cat > "$DEBROOT/DEBIAN/control" <<EOF
Package: courierdesk
Version: $FULLVER
Section: utils
Priority: optional
Architecture: $ARCH
Maintainer: PC-4 Courier Desk
Depends: libc6 (>= 2.34), libgtk-3-0, libsecret-1-0
Description: CourierDesk — courier branch operations
 Offline-first desktop edition for the PC-4 courier branch (Namakkal):
 bills, customers, tracking, money, remittance statements, invoices,
 reports and cloud sync. Works fully offline; data stays on this device
 unless branch cloud sync is signed in.
EOF

dpkg-deb --build --root-owner-group "$DEBROOT" "$OUT/courierdesk_${FULLVER}_${ARCH}.deb"
echo "built $OUT/courierdesk_${FULLVER}_${ARCH}.deb"

# ---------------------------------------------------------------------------
# AppImage (best effort: needs appimagetool, fetched once when possible)
# ---------------------------------------------------------------------------
echo "== assembling AppImage =="
APPDIR="$OUT/AppDir"
mkdir -p "$APPDIR"
cp -a "$BUNDLE/." "$APPDIR/"
  printf '%s' "$DESKTOP_ENTRY" > "$APPDIR/courierdesk.desktop"
convert assets/icons/icon-1024.png -resize 256x256 "$APPDIR/icon.png"
cp "$APPDIR/icon.png" "$APPDIR/courierdesk.png"
cat > "$APPDIR/AppRun" <<'EOF'
#!/bin/sh
exec "$(dirname "$0")/courierdesk" "$@"
EOF
chmod +x "$APPDIR/AppRun" "$APPDIR/courierdesk"

TOOL=""
if command -v appimagetool >/dev/null; then
  TOOL="$(command -v appimagetool)"
elif [ -x "$OUT/appimagetool-x86_64.AppImage" ]; then
  TOOL="$OUT/appimagetool-x86_64.AppImage"
else
  echo "appimagetool not found — trying one download (continuous release)..."
  if curl -fsSL -m 120 -o "$OUT/appimagetool-x86_64.AppImage" \
       https://github.com/AppImage/AppImageKit/releases/download/continuous/appimagetool-x86_64.AppImage; then
    chmod +x "$OUT/appimagetool-x86_64.AppImage"
    TOOL="$OUT/appimagetool-x86_64.AppImage"
  else
    echo "WARN: download failed; skipping AppImage (install appimagetool and re-run)"
  fi
fi

if [ -n "$TOOL" ]; then
  APPIMAGE_OUT="$OUT/CourierDesk-${VERSION}-x86_64.AppImage"
  # appimagetool is itself an AppImage: extract-and-run avoids FUSE.
  if "$TOOL" --appimage-extract-and-run "$APPDIR" "$APPIMAGE_OUT" 2>/dev/null; then
    echo "built $APPIMAGE_OUT"
  elif "$TOOL" "$APPDIR" "$APPIMAGE_OUT"; then
    echo "built $APPIMAGE_OUT"
  else
    echo "WARN: appimagetool failed; the AppDir is staged at $APPDIR"
  fi
fi

echo "== done =="
ls -la "$OUT"/*.deb "$OUT"/*.AppImage 2>/dev/null || ls -la "$OUT"
