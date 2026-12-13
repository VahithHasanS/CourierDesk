#!/usr/bin/env bash
# CourierDesk desktop check.
#
# Runs the full gate plus a Linux desktop build, then a headless smoke run
# under Xvfb so a broken renderer is caught without a physical display.
#
# Usage:
#   tool/desktop_check.sh             # gate + build + headless smoke
#   tool/desktop_check.sh --no-smoke  # gate + build only
#
# A smoke screenshot is written to $SMOKE_OUT (default: /tmp/opencode).
# The smoke run is not a substitute for a real window check; record which
# method produced any committed screenshot.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

smoke=1
for arg in "$@"; do
  case "$arg" in
    --no-smoke) smoke=0 ;;
    -h|--help)
      sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      printf 'unknown argument: %s\n' "$arg" >&2
      exit 2
      ;;
  esac
done

fail=0
step() { printf '\n== %s ==\n' "$*"; }
bad() { printf '  FAIL %s\n' "$*"; fail=1; }
ok() { printf '  ok   %s\n' "$*"; }

step "environment"
if ! tool/check_env.sh --desktop; then
  bad "environment check"
fi

step "gate"
if ! tool/verify.sh --desktop; then
  bad "verify gate"
fi

if [[ "$fail" -ne 0 ]]; then
  printf '\nRESULT: FAILED (environment or gate)\n'
  exit 1
fi

if [[ "$smoke" == "1" ]]; then
  step "headless smoke"
  if ! command -v Xvfb >/dev/null 2>&1 || ! command -v import >/dev/null 2>&1; then
    printf '  skip  Xvfb or ImageMagick import not installed (see docs/BUILD.md)\n'
  else
    smoke_out="${SMOKE_OUT:-/tmp/opencode}"
    mkdir -p "$smoke_out"
    display_num=$(( 90 + RANDOM % 9 ))
    Xvfb ":$display_num" -screen 0 1600x1000x24 >"$smoke_out/xvfb.log" 2>&1 &
    xvfb_pid=$!
    sleep 2
    app_log="$smoke_out/desktop-smoke.log"
    DISPLAY=":$display_num" GDK_BACKEND=x11 LIBGL_ALWAYS_SOFTWARE=1 \
      "./build/linux/x64/debug/bundle/courierdesk" >"$app_log" 2>&1 &
    app_pid=$!
    sleep 10
    shot="$smoke_out/desktop-smoke.png"
    if DISPLAY=":$display_num" import -window root "$shot" 2>/dev/null \
      && [[ -s "$shot" ]]; then
      ok "screenshot $shot"
    else
      bad "screenshot capture failed (see $app_log)"
    fi
    if grep -qiE 'exception|error: |failed assertion' "$app_log"; then
      bad "startup log reports errors (see $app_log)"
    else
      ok "startup log clean"
    fi
    kill "$app_pid" 2>/dev/null
    kill "$xvfb_pid" 2>/dev/null
    wait "$app_pid" 2>/dev/null
    wait "$xvfb_pid" 2>/dev/null
  fi
fi

printf '\n'
if [[ "$fail" -eq 0 ]]; then
  printf 'RESULT: PASSED\n'
  exit 0
fi
printf 'RESULT: FAILED\n'
exit 1
