#!/usr/bin/env bash
# quick-scan.sh: read-only fast project scan. No network, no writes.
# Writes nothing to the project. Never prints matched text (so secrets are not echoed), only file:line.
# Usage: bash quick-scan.sh [project_path]
set -u
ROOT="${1:-.}"
cd "$ROOT" 2>/dev/null || { echo "Cannot open $ROOT"; exit 1; }

EXD="--exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist --exclude-dir=build --exclude-dir=.next --exclude-dir=venv --exclude-dir=.venv --exclude-dir=__pycache__ --exclude-dir=vendor --exclude-dir=coverage"
EXF="--exclude=package-lock.json --exclude=yarn.lock --exclude=pnpm-lock.yaml --exclude=*.min.js --exclude=*.min.css --exclude=*.map"
INC="--include=*.js --include=*.jsx --include=*.ts --include=*.tsx --include=*.mjs --include=*.vue --include=*.svelte --include=*.html --include=*.css --include=*.py --include=*.php --include=*.java --include=*.kt --include=*.go --include=*.rb --include=*.cs --include=*.rules --include=*.json --include=*.yml --include=*.yaml --include=*.sql"

files() { find . \( -name node_modules -o -name .git -o -name dist -o -name build -o -name .next -o -name venv -o -name .venv -o -name __pycache__ -o -name vendor -o -name coverage \) -prune -o -type f -print 2>/dev/null; }

# hits "label" "regex" [max_lines] [-i]
hits() {
  local out n
  out=$(grep -rnIE ${4:-} $EXD $EXF $INC -e "$2" . 2>/dev/null | cut -d: -f1,2)
  n=$(printf "%s" "$out" | grep -c . || true)
  if [ "${n:-0}" -gt 0 ]; then
    echo "  [$n] $1"
    printf "%s\n" "$out" | head -"${3:-3}" | sed 's/^/        /'
  fi
}

echo "=== 1. OVERVIEW ==="
echo "path: $(pwd)"
echo "files: $(files | wc -l)"
echo "top types:"; files | grep -E '\.[A-Za-z0-9]+$' | sed 's/.*\.//' | sort | uniq -c | sort -rn | head -8 | sed 's/^/  /'
echo "manifests:"
find . -maxdepth 3 \( -name node_modules -o -name .git \) -prune -o \( -name package.json -o -name requirements.txt -o -name pyproject.toml -o -name composer.json -o -name pom.xml -o -name build.gradle -o -name go.mod -o -name Cargo.toml -o -name pubspec.yaml -o -name firebase.json -o -name vercel.json -o -name Dockerfile -o -name docker-compose.yml -o -name manage.py \) -print 2>/dev/null | head -12 | sed 's/^/  /'
echo "docs/plan:"; ls -d README* PLAN* docs DESIGN* ARCHITECTURE* TASKS* CHANGELOG* AGENTS.md CLAUDE.md 2>/dev/null | sed 's/^/  /'
[ -z "$(ls -d PLAN* docs/PLAN* 2>/dev/null)" ] && echo "  (no PLAN file found)"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "git: branch $(git branch --show-current 2>/dev/null), uncommitted files: $(git status --porcelain 2>/dev/null | wc -l)"
  git log --oneline -5 2>/dev/null | sed 's/^/  /'
else
  echo "git: not a git repo (make a backup copy before editing)"
fi
echo "check commands:"
[ -f package.json ] && grep -oE '"(dev|start|build|test|lint)"[[:space:]]*:' package.json | tr -d '":' | tr -d ' ' | tr '\n' ' ' | sed 's/^/  npm scripts: /' && echo
[ -f requirements.txt ] || [ -f pyproject.toml ] && echo "  python project (try: pytest, python -m py_compile)"
echo "  test files: $(files | grep -Ec '(\.test\.|\.spec\.|/tests?/|test_)' || true)"

echo; echo "=== 2. SECRETS (file:line only, values hidden) ==="
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  t=$(git ls-files 2>/dev/null | grep -E '(^|/)\.env($|\.)|serviceAccount|\.pem$|\.key$|id_rsa' | grep -v '\.example$' | head -5)
  [ -n "$t" ] && { echo "  [tracked sensitive files in git]"; echo "$t" | sed 's/^/        /'; }
fi
hits "private key block" '-----BEGIN ([A-Z]+ )?PRIVATE KEY-----'
hits "AWS access key" 'AKIA[0-9A-Z]{16}'
hits "sk- style API key" 'sk-[A-Za-z0-9_-]{20,}'
hits "Google API key (Firebase web key is public by design, check restrictions)" 'AIza[0-9A-Za-z_-]{35}'
hits "service account JSON" '"private_key_id"|"type"[[:space:]]*:[[:space:]]*"service_account"'
hits "possible hard-coded secret" '(password|passwd|secret|api_?key|token)[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"' ]{8,}["'"'"']' 3 -i

echo; echo "=== 3. RISKY PATTERNS ==="
hits "innerHTML / document.write / eval / dangerouslySetInnerHTML" 'innerHTML|outerHTML|document\.write|dangerouslySetInnerHTML|[^a-zA-Z]eval\(|new Function\('
hits "shell exec with possible user input" 'child_process|os\.system\(|shell=True|exec\(|shell_exec|passthru\('
hits "SQL built by string join (possible)" '(SELECT|INSERT|UPDATE|DELETE)[^;]*(\+[[:space:]]*[a-zA-Z_]|\$\{|%s|\.format\()' 3 -i
hits "open database rules (allow ...: if true)" 'allow[^;]*:[[:space:]]*if[[:space:]]+true'
hits "CORS wildcard" 'Access-Control-Allow-Origin[^;]*\*|origin:[[:space:]]*["'"'"']\*["'"'"']'
hits "token or password in localStorage" 'localStorage\.setItem\([^)]*(token|password|secret)' 3 -i
hits "weak hash (md5/sha1)" '(md5|sha1)\(' 3 -i
hits "TLS verification off" 'verify=False|rejectUnauthorized:[[:space:]]*false'
hits "debug mode on" 'DEBUG[[:space:]]*=[[:space:]]*True|APP_DEBUG=true'
hits "plain http:// URL (not localhost)" 'http://[^l"'"'"' ]'

echo; echo "=== 4. CODE QUALITY ==="
hits "empty catch / except: pass" 'catch[[:space:]]*(\([^)]*\))?[[:space:]]*\{[[:space:]]*\}|except[[:space:]]*:[[:space:]]*pass'
echo "  console.log / print debug lines: $(grep -rnIE $EXD $EXF $INC -e 'console\.(log|debug)\(' . 2>/dev/null | wc -l)"
echo "  TODO/FIXME/HACK: $(grep -rnIE $EXD $EXF $INC -e 'TODO|FIXME|HACK' . 2>/dev/null | wc -l)"
echo "  largest source files (lines):"
files | grep -E '\.(js|jsx|ts|tsx|vue|svelte|html|css|py|php|java|kt|go|rb|cs)$' | grep -v '\.min\.' | head -2000 | xargs -r wc -l 2>/dev/null | grep -v ' total$' | sort -rn | head -5 | sed 's/^/    /'

echo; echo "=== 5. UI CHECKS ==="
if command -v python3 >/dev/null 2>&1; then
python3 - <<'PY'
import os,re
pat=re.compile('[\U0001F300-\U0001FAFF\u2600-\u27BF\u2B50\u2705\u274C]')
skip={'node_modules','.git','dist','build','.next','venv','.venv','__pycache__','vendor','coverage'}
ext=('.html','.css','.js','.jsx','.ts','.tsx','.vue','.svelte','.php')
hits=[]
for r,d,fs in os.walk('.'):
    d[:]=[x for x in d if x not in skip]
    for f in fs:
        if f.endswith(ext) and not f.endswith('.min.js'):
            p=os.path.join(r,f)
            try:
                for i,l in enumerate(open(p,encoding='utf-8',errors='ignore'),1):
                    if pat.search(l): hits.append(f"{p}:{i}")
            except Exception: pass
print(f"  [{len(hits)}] emoji in UI/source files" if hits else "  no emoji found")
for h in hits[:3]: print("        "+h)
PY
fi
hx=$(grep -rhoE $EXD --include=*.css --include=*.html --include=*.jsx --include=*.tsx --include=*.vue '#[0-9A-Fa-f]{6}\b' . 2>/dev/null | tr 'A-F' 'a-f' | sort -u | wc -l)
cv=$(grep -rhoE $EXD --include=*.css --include=*.html '^[[:space:]]*--[a-z0-9-]+[[:space:]]*:' . 2>/dev/null | wc -l)
echo "  distinct hex colors: $hx, CSS variables defined: $cv"
[ "$hx" -gt 12 ] && [ "$cv" -lt 5 ] && echo "  note: many colors, few tokens (consider design tokens)"
echo "  <img> without alt: $(grep -rnIP $EXD --include=*.html --include=*.jsx --include=*.tsx --include=*.vue '<img(?![^>]*\balt=)' . 2>/dev/null | wc -l)"
echo "  viewport meta in html: $(grep -rlI $EXD --include=*.html 'name="viewport"' . 2>/dev/null | wc -l) of $(files | grep -c '\.html$' || true) html files"

echo; echo "=== 6. SUPABASE / SQL (only if used) ==="
if [ -d supabase ] || grep -qs '@supabase/' package.json 2>/dev/null; then
  SQL=$(find supabase -type f -name '*.sql' 2>/dev/null | sort)
  echo "  supabase detected. SQL files: $(printf "%s\n" "$SQL" | grep -c . || true), migrations: $(printf "%s\n" "$SQL" | grep -c 'migrations/' || true)"
  if [ -z "$SQL" ]; then
    echo "  no SQL in repo: read the live schema (MCP list_tables, or ask the user for a schema export) before adding backend features"
  else
    STM=$(printf "%s\n" "$SQL" | xargs cat 2>/dev/null | grep -vE '^[[:space:]]*--' | tr '\n' ' ' | sed 's/;/;\n/g')
    tables=$(printf "%s\n" "$STM" | grep -ioE 'create table( if not exists)?[[:space:]]+("?public"?\.)?"?[a-z0-9_]+"?' | awk '{print $NF}' | sed 's/"//g; s/^public\.//' | sort -u)
    rls=$(printf "%s\n" "$STM" | grep -iE 'enable row level security' | grep -ioE 'alter table[[:space:]]+(only[[:space:]]+)?(if exists[[:space:]]+)?("?public"?\.)?"?[a-z0-9_]+"?' | awk '{print $NF}' | sed 's/"//g; s/^public\.//' | sort -u)
    echo "  tables created in SQL: $(printf "%s\n" "$tables" | grep -c . || true)"
    miss=$(comm -23 <(printf "%s\n" "$tables") <(printf "%s\n" "$rls"))
    [ -n "$miss" ] && { echo "  [tables with no 'enable row level security' in SQL]"; echo "$miss" | head -8 | sed 's/^/        /'; }
    c=$(printf "%s\n" "$STM" | grep -iE 'create policy' | grep -ciE '(using|with check)[[:space:]]*\([[:space:]]*true[[:space:]]*\)' || true)
    [ "${c:-0}" -gt 0 ] && echo "  [$c] policies with using(true) or with check(true): check who can reach them"
    c=$(printf "%s\n" "$STM" | grep -iE 'security definer' | grep -ivc 'search_path' || true)
    [ "${c:-0}" -gt 0 ] && echo "  [$c] security definer functions without search_path"
    c=$(printf "%s\n" "$STM" | grep -iE 'create (or replace )?view' | grep -ivc 'security_invoker' || true)
    [ "${c:-0}" -gt 0 ] && echo "  [$c] views without security_invoker (may bypass RLS)"
    c=$(printf "%s\n" "$STM" | grep -ciE '(fee|amount|price|total|paid|balance|salary)[a-z_]*[[:space:]]+(float|real|double precision)' || true)
    [ "${c:-0}" -gt 0 ] && echo "  [$c] money-like columns stored as float (use numeric or integer paise)"
    c=$(printf "%s\n" "$STM" | grep -ci 'user_metadata' || true)
    [ "${c:-0}" -gt 0 ] && echo "  [$c] SQL statements using user_metadata (users can edit it, do not use for permissions)"
    c=$(printf "%s\n" "$STM" | grep -ciE 'drop (table|column|schema)|truncate' || true)
    [ "${c:-0}" -gt 0 ] && echo "  [$c] destructive statements (drop/truncate) in SQL: review"
  fi
  hits "service-role or secret key referenced (must be server-only)" 'service_role|SERVICE_ROLE|sb_secret_'
  hits "select('*') in client calls (select only needed columns)" "\.select\(['\"]\*['\"]\)"
  hits "auth.getSession() (server code should verify with getUser or getClaims)" 'auth\.getSession\('
else
  echo "  supabase not detected"
fi

echo; echo "=== NEXT ==="
echo "Read only the critical paths: auth/login, data writes, fees/payments, DB rules, main entry."
echo "Then report issues by severity. This scan is a lead list, not proof: confirm each hit in the code."
