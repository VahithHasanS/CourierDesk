#!/usr/bin/env bash
# CourierDesk documentation check.
# Validates that the durable memory exists, is linked, and is not obviously stale.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

fail=0
warn=0

say() { printf '%s\n' "$*"; }
ok() { say "  ok   $*"; }
warn_msg() { say "  warn $*"; warn=$((warn + 1)); }
err() { say "  FAIL $*"; fail=$((fail + 1)); }

say "CourierDesk docs check"
say "root: $ROOT"
say ""

required=(
  "AGENTS.md"
  "README.md"
  "CHANGELOG.md"
  "docs/INDEX.md"
  "docs/STATE.md"
  "docs/MEMORY.md"
  "docs/PRODUCT.md"
  "docs/REQUIREMENTS.md"
  "docs/UX_UI.md"
  "docs/ARCHITECTURE.md"
  "docs/DATA_MODEL.md"
  "docs/BUSINESS_RULES.md"
  "docs/TESTING.md"
  "docs/RELEASE.md"
  "docs/ROADMAP.md"
  "docs/DECISIONS.md"
  "docs/RISKS.md"
  "docs/OPEN_QUESTIONS.md"
  "docs/GLOSSARY.md"
  "docs/agents/BUILD_AGENT.md"
  "docs/agents/DESIGN_AGENT.md"
  "docs/agents/QA_AGENT.md"
  "tool/docs_check.sh"
  "tool/check_env.sh"
  "tool/verify.sh"
  "tool/desktop_check.sh"
  "tool/versions.env"
  "docs/DESKTOP.md"
  "docs/DESKTOP_TASKS.md"
  "docs/AGENT_PLAYBOOK.md"
  "docs/BUILD.md"
  "docs/DESIGN_SYSTEM_DESKTOP.md"
  "docs/evidence/TEMPLATE.md"
  ".opencode/agents/docs-sync.md"
  ".opencode/agents/desktop-builder.md"
  ".opencode/commands/resume.md"
  ".opencode/commands/desktop.md"
  ".github/workflows/ci.yml"
)

say "Required files"
for f in "${required[@]}"; do
  if [[ -f "$f" ]]; then
    ok "$f"
  else
    err "missing $f"
  fi
done

say ""
say "Content checks"

if grep -q "Last updated:" docs/STATE.md; then ok "STATE.md has a timestamp"; else err "STATE.md missing Last updated"; fi
if grep -q "## Next up" docs/STATE.md; then ok "STATE.md has Next up"; else err "STATE.md missing Next up"; fi
if grep -q "## Current milestone" docs/STATE.md; then ok "STATE.md has a milestone"; else err "STATE.md missing Current milestone"; fi
if grep -q "## \[Unreleased\]" CHANGELOG.md; then ok "CHANGELOG has Unreleased"; else err "CHANGELOG missing Unreleased"; fi
if grep -q "## 2. Read in this order" AGENTS.md; then ok "AGENTS has boot order"; else err "AGENTS missing boot order"; fi
if grep -q "Documentation contract" AGENTS.md; then ok "AGENTS has docs contract"; else err "AGENTS missing docs contract"; fi
if grep -q "docs/AGENT_PLAYBOOK.md" AGENTS.md; then ok "AGENTS points at the playbook"; else err "AGENTS missing playbook pointer"; fi
if grep -qE "### D0|## D0" docs/DESKTOP_TASKS.md; then ok "desktop task board has D0"; else err "desktop task board missing D0"; fi
if grep -q "## D5" docs/DESKTOP_TASKS.md; then ok "desktop task board has D5"; else err "desktop task board missing D5"; fi
if grep -q "Desktop edition" docs/STATE.md; then ok "STATE tracks the desktop edition"; else warn_msg "STATE has no desktop section yet"; fi

if grep -RIn --exclude-dir=.git --exclude-dir=build --exclude-dir=.dart_tool -E "TODO: fill|TBD|PLACEHOLDER" docs AGENTS.md README.md >/dev/null 2>&1; then
  warn_msg "placeholder text found in docs"
else
  ok "no obvious placeholders"
fi

say ""
say "Relative markdown links"
python3 - "$ROOT" <<'PY'
import os, re, sys
root = sys.argv[1]
missing = []
pattern = re.compile(r'\[[^\]]+\]\(([^)]+)\)')
for base, dirs, files in os.walk(root):
    dirs[:] = [d for d in dirs if d not in {'.git', 'build', '.dart_tool', '.idea', 'node_modules', 'dist', 'vendor', '.history', 'coverage'}]
    for name in files:
        if not name.endswith('.md'):
            continue
        path = os.path.join(base, name)
        with open(path, encoding='utf-8') as fh:
            text = fh.read()
        for target in pattern.findall(text):
            if target.startswith(('http://', 'https://', '#', 'mailto:')):
                continue
            target = target.split('#', 1)[0].strip()
            if not target:
                continue
            resolved = os.path.normpath(os.path.join(base, target))
            if not os.path.exists(resolved):
                missing.append((os.path.relpath(path, root), target))
if missing:
    print(f"  FAIL {len(missing)} broken link(s)")
    for src, target in missing[:20]:
        print(f"       {src} -> {target}")
    sys.exit(1)
print("  ok   all relative links resolve")
PY
link_status=$?
if [[ $link_status -ne 0 ]]; then fail=$((fail + 1)); fi

say ""
if [[ $fail -gt 0 ]]; then
  say "FAILED: $fail error(s), $warn warning(s)"
  exit 1
fi
say "PASSED with $warn warning(s)"
