#!/usr/bin/env bash
# docs-check.sh: read-only check that docs exist and match the latest changes.
# Usage: bash docs-check.sh [project_path]
set -u
cd "${1:-.}" 2>/dev/null || { echo "Cannot open project path"; exit 1; }
echo "=== DOCS CHECK ==="
if [ ! -d docs ]; then
  echo "no docs/ folder. Create the minimal set (TASKS, CHANGELOG, PLAN draft) from assets/docs-templates."
  exit 0
fi
echo "present:"
for f in PLAN TASKS CHANGELOG DECISIONS ARCHITECTURE DESIGN AUTH DATA-MODEL API SETUP TESTING KNOWN-ISSUES README; do [ -f "docs/$f.md" ] && echo "  $f.md"; done
[ -d docs/features ] && echo "  features/: $(ls docs/features | grep -vc '^_' || true) file(s)"
for f in PLAN TASKS CHANGELOG; do [ -f "docs/$f.md" ] || echo "  MISSING: docs/$f.md"; done
[ -f docs/TASKS.md ] && ! grep -qi 'current status' docs/TASKS.md && echo "  note: TASKS.md has no 'Current status' block"

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  CH=$( { git diff --name-only; git diff --cached --name-only; git ls-files --others --exclude-standard; } 2>/dev/null | sort -u )
  [ -z "$CH" ] && CH=$(git diff --name-only HEAD~1 HEAD 2>/dev/null)
  code=$(printf "%s\n" "$CH" | grep -vE '^docs/|\.md$' | grep -c . || true)
  docs=$(printf "%s\n" "$CH" | grep -E '^docs/' | grep -c . || true)
  echo "latest change: code or other files $code, doc files $docs"
  if [ "${code:-0}" -gt 0 ]; then
    printf "%s\n" "$CH" | grep -q '^docs/CHANGELOG.md$' || echo "  WARN: code changed but docs/CHANGELOG.md was not updated"
    [ -f docs/TASKS.md ] && { printf "%s\n" "$CH" | grep -q '^docs/TASKS.md$' || echo "  WARN: code changed but docs/TASKS.md was not updated"; }
  fi
fi

echo "unfilled placeholders:"
grep -rn '{{' docs --include=*.md 2>/dev/null | grep -v 'docs/archive/' | cut -d: -f1,2 | head -8 | sed 's/^/  /'
echo "long docs (over 300 lines):"
find docs -name '*.md' -not -path 'docs/archive/*' 2>/dev/null | while read -r f; do n=$(wc -l < "$f"); [ "$n" -gt 300 ] && echo "  $f ($n lines): split or move parts to features/"; done
echo "broken relative links:"
find docs -name '*.md' 2>/dev/null | while read -r f; do
  d=$(dirname "$f")
  grep -oE '\]\([^)]+\)' "$f" | sed 's/^](//; s/)$//; s/#.*//' | grep -vE '^(https?:|mailto:|$)' | while read -r l; do
    [ -e "$d/$l" ] || echo "  $f -> $l"
  done
done
echo "(empty lists above mean nothing found)"
