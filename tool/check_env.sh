#!/usr/bin/env bash
# CourierDesk environment check.
#
# Reports whether this machine can build what the task needs. Read-only:
# it never installs anything, never edits the repo.
#
# Usage:
#   tool/check_env.sh              # core checks
#   tool/check_env.sh --desktop    # also require the Linux desktop toolchain
#
# Exit code 0 = ready, 1 = at least one required check failed.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# shellcheck disable=SC1091
source tool/versions.env

need_desktop=0
for arg in "$@"; do
  case "$arg" in
    --desktop) need_desktop=1 ;;
    -h|--help)
      sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      printf 'unknown argument: %s\n' "$arg" >&2
      exit 2
      ;;
  esac
done

fail=0
ok() { printf '  ok   %s\n' "$*"; }
bad() { printf '  FAIL %s\n' "$*"; fail=$((fail + 1)); }
info() { printf '  --   %s\n' "$*"; }

printf 'CourierDesk environment check\n'
printf 'root: %s\n\n' "$ROOT"

printf 'Repository\n'
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  ok "git repository"
  info "branch: $(git branch --show-current 2>/dev/null || echo 'detached')"
  if [[ -n "$(git status --porcelain 2>/dev/null)" ]]; then
    info "working tree has uncommitted changes"
  else
    ok "working tree clean"
  fi
else
  bad "not a git repository"
fi

for f in pubspec.yaml pubspec.lock AGENTS.md docs/STATE.md docs/DESKTOP_TASKS.md; do
  if [[ -f "$f" ]]; then ok "$f"; else bad "missing $f"; fi
done

printf '\nFlutter\n'
if command -v flutter >/dev/null 2>&1; then
  got="$(flutter --version 2>/dev/null | head -1 | awk '{print $2}')"
  if [[ "$got" == "$FLUTTER_VERSION" ]]; then
    ok "flutter $got"
  else
    bad "flutter $got (expected $FLUTTER_VERSION)"
  fi
  dart_got="$(dart --version 2>&1 | awk '{print $4}')"
  if [[ "$dart_got" == "$DART_VERSION" ]]; then
    ok "dart $dart_got"
  else
    bad "dart $dart_got (expected $DART_VERSION)"
  fi
  if flutter config --list 2>/dev/null | grep -q 'enable-linux-desktop: true'; then
    ok "linux desktop enabled"
  else
    info "linux desktop not enabled (flutter config --enable-linux-desktop)"
  fi
  if flutter config --list 2>/dev/null | grep -q 'enable-windows-desktop: true'; then
    ok "windows desktop enabled"
  else
    info "windows desktop not enabled (flutter config --enable-windows-desktop)"
  fi
else
  bad "flutter not on PATH"
fi

printf '\nHost\n'
info "os: $(uname -srm)"
if [[ -f /etc/os-release ]]; then
  info "distro: $(. /etc/os-release && printf '%s' "$PRETTY_NAME")"
fi
info "display: ${XDG_SESSION_TYPE:-unknown}${DISPLAY:+ (DISPLAY=$DISPLAY)}"

if [[ "$need_desktop" == "1" ]]; then
  printf '\nLinux desktop toolchain\n'
  for bin in clang cmake ninja pkg-config; do
    if command -v "$bin" >/dev/null 2>&1; then ok "$bin"; else bad "missing $bin"; fi
  done
  for pkg in gtk+-3.0 libsecret-1 libnotify cups sqlite3; do
    if pkg-config --exists "$pkg" 2>/dev/null; then
      ok "pkg-config $pkg"
    else
      bad "pkg-config $pkg missing (see docs/BUILD.md)"
    fi
  done
  if [[ -f "linux/CMakeLists.txt" ]]; then
    ok "linux/ runner present"
  else
    bad "linux/ runner missing"
  fi
  if [[ -f "windows/CMakeLists.txt" ]]; then
    ok "windows/ runner present"
  else
    bad "windows/ runner missing"
  fi
fi

printf '\n'
if [[ "$fail" -eq 0 ]]; then
  printf 'PASSED\n'
  exit 0
fi
printf 'FAILED with %d problem(s)\n' "$fail"
exit 1
