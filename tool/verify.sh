#!/usr/bin/env bash
# CourierDesk verification gate.
#
# Every task — mobile or desktop — must pass this before it is called done.
#
# Usage:
#   tool/verify.sh              # format, analyze, test, docs check
#   tool/verify.sh --desktop    # also build the Linux desktop debug bundle
#   tool/verify.sh --quick      # skip the test suite (never for a final gate)
#
# Exit 0 only if every selected gate passed. Output is line-oriented and safe
# to paste into an evidence file.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

build_desktop=0
quick=0
for arg in "$@"; do
  case "$arg" in
    --desktop) build_desktop=1 ;;
    --quick) quick=1 ;;
    -h|--help)
      sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      printf 'unknown argument: %s\n' "$arg" >&2
      exit 2
      ;;
  esac
done

results=()
fail=0

run() {
  local name="$1"
  shift
  printf '\n== %s ==\n' "$name"
  local start
  start=$(date +%s)
  if "$@"; then
    local secs=$(( $(date +%s) - start ))
    results+=("PASS  $name  (${secs}s)")
  else
    local code=$?
    results+=("FAIL  $name  (exit $code)")
    fail=1
  fi
}

# The docs check scans markdown; dependency trees must not be present or it
# reports broken links inside node_modules. They are gitignored build output.
if [[ -d server/node_modules || -d server/dist ]]; then
  printf 'note: ignoring server/node_modules and server/dist for the docs check\n'
fi

run "dart format" bash -c 'dart format --output=none --set-exit-if-changed .'
run "flutter analyze" flutter analyze

if [[ "$quick" == "1" ]]; then
  results+=("SKIP  flutter test  (--quick)")
else
  run "flutter test" flutter test
fi

run "docs check" bash tool/docs_check.sh

if [[ "$build_desktop" == "1" ]]; then
  run "linux debug build" flutter build linux --debug
fi

printf '\n================ CourierDesk verify summary ================\n'
for line in "${results[@]}"; do
  printf '%s\n' "$line"
done
printf '============================================================\n'

if [[ "$fail" -eq 0 ]]; then
  printf 'RESULT: PASSED\n'
  exit 0
fi
printf 'RESULT: FAILED\n'
exit 1
