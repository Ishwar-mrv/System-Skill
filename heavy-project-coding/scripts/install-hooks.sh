#!/usr/bin/env bash
# install-hooks.sh: installs git hooks that work with every AI tool.
#   pre-commit : runs preflight.sh on staged files (blocks secrets, junk, open rules)
#   commit-msg : message must look like "type: short summary", no emoji, max 72 characters
#   pre-push   : blocks force push, branch deletion, direct push to main or master,
#                and sensitive files inside the commits being pushed
# Usage: bash install-hooks.sh [project_path]
# Skip on purpose: git commit --no-verify, git push --no-verify.
# Tiny approved change straight to main: ALLOW_MAIN_PUSH=1 git push
set -u
SELF="$(cd "$(dirname "$0")" && pwd)"
cd "${1:-.}" 2>/dev/null || { echo "Cannot open project path"; exit 1; }
git rev-parse --git-dir >/dev/null 2>&1 || { echo "Not a git repo. Run: git init"; exit 1; }
HOOKDIR=$(git rev-parse --git-path hooks)
mkdir -p "$HOOKDIR"
cp "$SELF/preflight.sh" "$HOOKDIR/preflight.sh"; chmod +x "$HOOKDIR/preflight.sh"

install_hook() { # name, body
  local f="$HOOKDIR/$1"
  if [ -f "$f" ] && ! grep -q 'heavy-project-coding' "$f"; then
    echo "Skipped $1: a hook with this name already exists. Merge by hand (see $SELF/install-hooks.sh)."
    return
  fi
  printf "%s\n" "$2" > "$f"; chmod +x "$f"; echo "Installed $1"
}

install_hook pre-commit '#!/usr/bin/env bash
# heavy-project-coding
bash "$(dirname "$0")/preflight.sh" --staged || { echo "Commit blocked. Fix the BLOCK items (git commit --no-verify skips this check, use it only on purpose)."; exit 1; }'

install_hook commit-msg '#!/usr/bin/env bash
# heavy-project-coding
msg=$(head -n1 "$1")
case "$msg" in Merge\ *|Revert\ *|fixup!*|squash!*) exit 0;; esac
if ! printf "%s" "$msg" | grep -qE "^(feat|fix|docs|refactor|chore|security|style|test|perf|build|ci)(\([a-z0-9_./-]+\))?: .{3,}$"; then
  echo "Commit message must look like:  type: short summary"
  echo "types: feat fix docs refactor chore security style test perf build ci"; exit 1
fi
if [ "${#msg}" -gt 72 ]; then echo "First line is longer than 72 characters."; exit 1; fi
if command -v python3 >/dev/null 2>&1; then
  python3 -c "import sys,re; t=sys.stdin.read(); sys.exit(1 if re.search(\"[\U0001F300-\U0001FAFF\u2600-\u27BF]\", t) else 0)" < "$1" || { echo "No emoji in commit messages."; exit 1; }
fi
exit 0'

install_hook pre-push '#!/usr/bin/env bash
# heavy-project-coding
zero=0000000000000000000000000000000000000000
while read -r lref lsha rref rsha; do
  [ -z "${lref:-}" ] && continue
  if [ "$lsha" = "$zero" ]; then echo "Blocked: deleting remote branch $rref needs the user explicit yes."; exit 1; fi
  if [ "$rsha" != "$zero" ] && ! git merge-base --is-ancestor "$rsha" "$lsha" 2>/dev/null; then
    echo "Blocked: not a fast-forward (force push or diverged history). Never force-push a shared branch."; exit 1
  fi
  case "$rref" in refs/heads/main|refs/heads/master)
    if [ "${ALLOW_MAIN_PUSH:-0}" != 1 ]; then
      echo "Blocked: direct push to $rref. Use a branch and a pull request."
      echo "Tiny change the user approved: ALLOW_MAIN_PUSH=1 git push"; exit 1
    fi;;
  esac
  if [ "$rsha" = "$zero" ]; then files=$(git log --name-only --pretty=format: "$lsha" --not --remotes 2>/dev/null)
  else files=$(git log --name-only --pretty=format: "$rsha..$lsha" 2>/dev/null); fi
  bad=$(printf "%s\n" "$files" | sort -u | grep -E "(^|/)\.env($|\.)|serviceAccount|\.pem$|\.key$|id_rsa|(^|/)node_modules/" | grep -v "\.example$")
  if [ -n "$bad" ]; then echo "Blocked: sensitive or generated files inside the commits being pushed:"; echo "$bad" | head -5; exit 1; fi
done
exit 0'
echo "Done. Hooks live in $HOOKDIR"
