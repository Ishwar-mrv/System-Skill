#!/usr/bin/env bash
# preflight.sh: fast finish-line check on CHANGED files only. Read-only.
# Usage: bash preflight.sh [--staged] [project_path]
# Exit 1 when a BLOCK item is found, else 0. Never prints matched text, only file:line.
set -u
STAGED=0
[ "${1:-}" = "--staged" ] && { STAGED=1; shift; }
cd "${1:-.}" 2>/dev/null || { echo "Cannot open project path"; exit 2; }
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "PREFLIGHT: not a git repo. Run quick-scan.sh for a full scan instead."; exit 0
fi

if [ "$STAGED" = 1 ]; then
  CH=$(git diff --cached --name-only --diff-filter=ACMR)
else
  CH=$( { git diff --name-only --diff-filter=ACMR; git diff --cached --name-only --diff-filter=ACMR; git ls-files --others --exclude-standard; } 2>/dev/null | sort -u )
fi
[ -z "$CH" ] && { echo "PREFLIGHT: no changed files."; exit 0; }

SRC=$(printf "%s\n" "$CH" | grep -E '\.(js|jsx|ts|tsx|mjs|vue|svelte|html|css|py|php|java|kt|go|rb|cs|sql|rules|json|ya?ml)$' | grep -vE 'package-lock|yarn\.lock|pnpm-lock|\.min\.')
BLOCKS=0; WARNS=0

# scanfiles REGEX [grep flags] -> prints file:line for each hit in changed files
scanfiles() {
  printf "%s\n" "$SRC" | while read -r f; do
    [ -f "$f" ] && grep -nIE ${2:-} -e "$1" "$f" 2>/dev/null | cut -d: -f1 | sed "s|^|$f:|"
  done
}
# report LEVEL LABEL HITS
report() {
  local n; n=$(printf "%s" "$3" | grep -c . || true)
  [ "${n:-0}" -eq 0 ] && return
  if [ "$1" = BLOCK ]; then BLOCKS=$((BLOCKS+n)); else WARNS=$((WARNS+n)); fi
  echo "$1: $2 ($n)"
  printf "%s\n" "$3" | head -3 | sed 's/^/      /'
}

# ---- BLOCK ----
s=$(printf "%s\n" "$CH" | grep -E '(^|/)\.env($|\.)|serviceAccount|\.pem$|\.key$|id_rsa' | grep -v '\.example$')
report BLOCK "sensitive file in this change (never commit it)" "$s"
report BLOCK "private key block" "$(scanfiles '-----BEGIN ([A-Z]+ )?PRIVATE KEY-----')"
report BLOCK "AWS access key" "$(scanfiles 'AKIA[0-9A-Z]{16}')"
report BLOCK "sk- style API key" "$(scanfiles 'sk-[A-Za-z0-9_-]{20,}')"
report BLOCK "service account JSON" "$(scanfiles '"private_key_id"')"
report BLOCK "open database rules (allow ...: if true)" "$(scanfiles 'allow[^;]*:[[:space:]]*if[[:space:]]+true')"

# ---- WARN ----
report WARN "possible hard-coded secret" "$(scanfiles '(password|passwd|secret|api_?key|token)[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"' ]{8,}["'"'"']' -i)"
report WARN "innerHTML / eval / document.write / dangerouslySetInnerHTML" "$(scanfiles 'innerHTML|outerHTML|document\.write|dangerouslySetInnerHTML|[^a-zA-Z]eval\(|new Function\(')"
report WARN "empty catch or except: pass (hides errors)" "$(scanfiles 'catch[[:space:]]*(\([^)]*\))?[[:space:]]*\{[[:space:]]*\}|except[[:space:]]*:[[:space:]]*pass')"
report WARN "SQL built by string join" "$(scanfiles '(SELECT|INSERT|UPDATE|DELETE)[^;]*(\+[[:space:]]*[a-zA-Z_]|\$\{|%s|\.format\()' -i)"
report WARN "token or password in localStorage" "$(scanfiles 'localStorage\.setItem\([^)]*(token|password|secret)' -i)"
report WARN "service-role key referenced (must be server-only)" "$(scanfiles 'service_role|SERVICE_ROLE|sb_secret_')"
report WARN "debug mode on" "$(scanfiles 'DEBUG[[:space:]]*=[[:space:]]*True|APP_DEBUG=true')"
report WARN "console.log left in code" "$(scanfiles 'console\.(log|debug)\(')"

# emoji in changed UI or source files
if command -v python3 >/dev/null 2>&1; then
  e=$(printf "%s\n" "$SRC" | python3 -c '
import sys,re
pat=re.compile("[\U0001F300-\U0001FAFF\u2600-\u27BF\u2B50\u2705\u274C]")
for f in sys.stdin.read().split("\n"):
    if not f or f.endswith(".json"): continue
    try:
        for i,l in enumerate(open(f,encoding="utf-8",errors="ignore"),1):
            if pat.search(l): print(f"{f}:{i}")
    except Exception: pass
')
  report WARN "emoji in code or UI (use real icons)" "$e"
fi

# new SQL tables without RLS
for f in $(printf "%s\n" "$SRC" | grep '\.sql$'); do
  [ -f "$f" ] && grep -qi 'create table' "$f" && ! grep -qi 'enable row level security' "$f" && report WARN "SQL file creates a table but has no 'enable row level security' (Supabase: add it in the same migration)" "$f"
done

# possible new dependencies
for f in package.json requirements.txt pyproject.toml composer.json go.mod Gemfile; do
  printf "%s\n" "$CH" | grep -qx "$f" || continue
  if [ "$STAGED" = 1 ]; then d=$(git diff --cached -U0 -- "$f" 2>/dev/null); else d=$(git diff HEAD -U0 -- "$f" 2>/dev/null); fi
  a=$(printf "%s\n" "$d" | grep '^+' | grep -v '^+++' | grep -E '"[^"]+"[[:space:]]*:[[:space:]]*"[~^<>=*0-9]|^\+[A-Za-z0-9_.-]+[=<>~]' | wc -l)
  [ "$a" -gt 0 ] && report WARN "possible new or changed dependency in $f: was it approved by the user?" "$f"
done


# ---- push hygiene: files that should not go to GitHub ----
report BLOCK "node_modules, venv or similar dependency folder in this change" "$(printf "%s\n" "$CH" | grep -E '(^|/)(node_modules|venv|\.venv)/')"
report WARN "generated, local or junk files in this change (add to .gitignore, do not push)" "$(printf "%s\n" "$CH" | grep -E '(^|/)(dist|build|\.next|__pycache__|coverage|\.audit-backup|\.idea)/|\.DS_Store$|Thumbs\.db$|\.log$|\.sqlite3?$|\.db$|\.bak$|\.(zip|rar|7z|tar|gz)$|\.vscode/settings\.json$')"
big=""; huge=""
for f in $(printf "%s\n" "$CH" | tr ' ' '?'); do
  [ -f "$f" ] || continue
  sz=$(wc -c < "$f" 2>/dev/null || echo 0)
  [ "$sz" -gt 52428800 ] && huge="$huge$f"$'\n' && continue
  [ "$sz" -gt 5242880 ] && big="$big$f"$'\n'
done
report BLOCK "file over 50 MB (GitHub limit is 100 MB: use Git LFS or external storage)" "$(printf "%s" "$huge")"
report WARN "file over 5 MB (needed in the repo? consider LFS or external storage)" "$(printf "%s" "$big")"
[ -f .gitignore ] || report WARN "no .gitignore in the project" ".gitignore"

# scope and docs
nfiles=$(printf "%s\n" "$CH" | grep -c . || true)
[ "$nfiles" -gt 10 ] && report WARN "$nfiles files changed: confirm every file was asked for" "$nfiles files"
code=$(printf "%s\n" "$CH" | grep -vE '^docs/|\.md$' | grep -c . || true)
if [ -d docs ]; then
  if [ "${code:-0}" -gt 0 ] && ! printf "%s\n" "$CH" | grep -q '^docs/CHANGELOG.md$'; then
    report WARN "code changed but docs/CHANGELOG.md not updated" "docs/CHANGELOG.md"
  fi
  if [ "${code:-0}" -gt 0 ] && [ -f docs/TASKS.md ] && ! printf "%s\n" "$CH" | grep -q '^docs/TASKS.md$'; then
    report WARN "code changed but docs/TASKS.md not updated" "docs/TASKS.md"
  fi
else
  echo "NOTE: no docs/ folder. Create TASKS.md and CHANGELOG.md from assets/docs-templates."
fi


# branch advice
br=$(git branch --show-current 2>/dev/null)
if [ "$br" = main ] || [ "$br" = master ]; then
  risky=$(printf "%s\n" "$CH" | grep -Ei '(auth|login|migrations/|\.rules$|package\.json|requirements\.txt)' | head -1)
  if [ "$nfiles" -gt 5 ] || [ -n "$risky" ]; then
    report WARN "working on $br with a larger or risky change: suggest a branch (feat/..., fix/..., refactor/...) and a pull request" "branch $br"
  fi
fi

echo "---"
echo "Before you report: 1) root cause stated  2) change tested or marked 'not verified'  3) nothing extra added  4) docs updated  5) reply short, plain, no emoji"
if [ "$BLOCKS" -gt 0 ]; then
  echo "PREFLIGHT: BLOCKED ($BLOCKS blocking, $WARNS warnings). Fix the BLOCK items first."
  exit 1
fi
echo "PREFLIGHT: PASSED ($WARNS warnings). Review the warnings. This is not proof of correctness: run the tests."
exit 0
