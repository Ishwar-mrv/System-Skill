#!/usr/bin/env bash
# install.sh: install the web-skill skill into AI coding tools.
# Works on Mac, Linux, WSL and Git Bash. Read it before you run it.
#
#   bash install.sh --global --tool claude,codex
#   bash install.sh --project . --tool codex,antigravity,cursor --rules --docs --hooks
#   bash install.sh --global --dry-run
#
# Options
#   --tool LIST     claude,codex,antigravity,cursor,copilot or all (default all)
#   --global        install for all projects (default is the current project)
#   --project DIR   project folder (default .)
#   --rules         project only: also add AGENTS.md (CLAUDE.md for Claude, copilot-instructions for Copilot)
#   --lite          with --rules: use the short AGENTS-lite.md and the task cards (small models)
#   --docs          project only: add docs/ templates and a .gitignore if missing
#   --hooks         project only: install the git hooks (needs a git repo)
#   --force         replace what exists (the old copy is backed up first)
#   --dry-run       show what would happen, change nothing
#   --ref NAME      git branch or tag to install from (pin a release)
#   --source DIR    use a local copy of the repo instead of downloading
#   --repo URL      repo to download from
set -eu

NAME="web-skill"
REPO_URL="https://github.com/Ishwar-mrv/System-Skill.git"
TOOLS="all"; PROJECT="."; GLOBAL=0; RULES=0; LITE=0; DOCS=0; HOOKS=0; FORCE=0; DRY=0; REF=""; SOURCE=""
SRC=""; COMMIT=""; TMP=""; DONE=""

usage() { sed -n '2,24p' "${BASH_SOURCE[0]:-/dev/null}" 2>/dev/null | sed 's/^# \{0,1\}//' || true; }

while [ $# -gt 0 ]; do
  case "$1" in
    --tool) TOOLS="${2:-}"; shift 2;;
    --global) GLOBAL=1; shift;;
    --project) PROJECT="${2:-}"; shift 2;;
    --rules) RULES=1; shift;;
    --lite) LITE=1; shift;;
    --docs) DOCS=1; shift;;
    --hooks) HOOKS=1; shift;;
    --force) FORCE=1; shift;;
    --dry-run) DRY=1; shift;;
    --ref) REF="${2:-}"; shift 2;;
    --source) SOURCE="${2:-}"; shift 2;;
    --repo) REPO_URL="${2:-}"; shift 2;;
    -h|--help) usage; exit 0;;
    *) echo "Unknown option: $1"; usage; exit 1;;
  esac
done

run() { if [ "$DRY" = 1 ]; then echo "DRY RUN: $*"; else "$@"; fi; }
cleanup() { if [ -n "$TMP" ]; then rm -rf "$TMP"; fi; }
trap cleanup EXIT

[ "$TOOLS" = "all" ] && TOOLS="claude,codex,antigravity,cursor,copilot"
for t in $(echo "$TOOLS" | tr ',' ' '); do
  case "$t" in claude|codex|antigravity|cursor|copilot) ;; *) echo "Unknown tool: $t"; exit 1;; esac
done
has_tool() { case ",$TOOLS," in *",$1,"*) return 0;; *) return 1;; esac; }

resolve_source() {
  if [ -n "$SOURCE" ]; then
    [ -f "$SOURCE/$NAME/SKILL.md" ] || { echo "No $NAME/SKILL.md in $SOURCE"; exit 1; }
    SRC="$(cd "$SOURCE" && pwd)"; return
  fi
  here="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || echo "")"
  if [ -n "$here" ] && [ -f "$here/$NAME/SKILL.md" ]; then SRC="$here"; return; fi
  command -v git >/dev/null 2>&1 || { echo "git is required to download the skill. Install git, or download the repo zip and run install.sh inside it."; exit 1; }
  TMP="$(mktemp -d)"
  echo "Downloading $REPO_URL ..."
  if [ -n "$REF" ]; then
    git clone --depth 1 --quiet --branch "$REF" "$REPO_URL" "$TMP/repo" 2>/dev/null || { echo "git clone failed for $REPO_URL (ref: $REF)"; exit 1; }
  else
    git clone --depth 1 --quiet "$REPO_URL" "$TMP/repo" 2>/dev/null || { echo "git clone failed for $REPO_URL"; exit 1; }
  fi
  SRC="$TMP/repo"
  COMMIT="$(git -C "$SRC" rev-parse --short HEAD 2>/dev/null || true)"
}
resolve_source

PROJECT_ABS=""
if [ "$GLOBAL" != 1 ]; then
  [ -d "$PROJECT" ] || run mkdir -p "$PROJECT"
  PROJECT_ABS="$(cd "$PROJECT" 2>/dev/null && pwd || echo "$PROJECT")"
fi

root_for() {
  if [ "$GLOBAL" = 1 ]; then
    case "$1" in
      claude) echo "$HOME/.claude/skills";;
      codex|cursor) echo "$HOME/.agents/skills";;
      antigravity) echo "$HOME/.gemini/config/skills";;
      copilot) echo "$HOME/.copilot/skills";;
    esac
  else
    case "$1" in
      claude) echo "$PROJECT_ABS/.claude/skills";;
      codex|antigravity|cursor) echo "$PROJECT_ABS/.agents/skills";;
      copilot) echo "$PROJECT_ABS/.github/skills";;
    esac
  fi
}

install_skill() { # skills root
  root="$1"; dest="$root/$NAME"
  case " $DONE " in *" $dest "*) return;; esac
  DONE="$DONE $dest"
  if [ -e "$dest" ]; then
    if [ "$FORCE" != 1 ]; then
      echo "Skipped (already installed): $dest   (use --force to update, the old copy is backed up)"; return
    fi
    bdir="$(dirname "$root")/skill-backups"
    b="$bdir/$NAME-$(date +%Y%m%d%H%M%S)"
    run mkdir -p "$bdir"; run mv "$dest" "$b"; echo "Old copy moved to $b"
  fi
  run mkdir -p "$root"
  run cp -R "$SRC/$NAME" "$dest"
  if [ "$DRY" != 1 ]; then
    [ -f "$dest/SKILL.md" ] || { echo "Install check failed: $dest/SKILL.md is missing"; exit 1; }
    grep -q "^name: $NAME\$" "$dest/SKILL.md" || { echo "Install check failed: name in SKILL.md is not $NAME"; exit 1; }
    echo "Installed: $dest"
  fi
}

copy_safe() { # from to
  [ -f "$1" ] || { echo "Missing in source, skipped: $1"; return; }
  if [ -e "$2" ]; then
    if [ "$FORCE" != 1 ]; then echo "Skipped (exists): $2   (use --force, the old file is backed up)"; return; fi
    run cp "$2" "$2.bak-$(date +%Y%m%d%H%M%S)"
  fi
  run mkdir -p "$(dirname "$2")"
  run cp "$1" "$2"
  [ "$DRY" = 1 ] || echo "Installed: $2"
}

# skill folders
for t in $(echo "$TOOLS" | tr ',' ' '); do install_skill "$(root_for "$t")"; done

# project-only extras
if [ "$GLOBAL" != 1 ]; then
  if [ "$RULES" = 1 ]; then
    if [ "$LITE" = 1 ]; then RULESRC="$SRC/$NAME/assets/lite/AGENTS-lite.md"; else RULESRC="$SRC/AGENTS.md"; fi
    copy_safe "$RULESRC" "$PROJECT_ABS/AGENTS.md"
    if [ "$LITE" = 1 ]; then
      if [ -d "$PROJECT_ABS/cards" ] && [ "$FORCE" != 1 ]; then echo "Skipped (exists): $PROJECT_ABS/cards"
      else run rm -rf "$PROJECT_ABS/cards"; run cp -R "$SRC/$NAME/assets/lite/cards" "$PROJECT_ABS/cards"; [ "$DRY" = 1 ] || echo "Installed: $PROJECT_ABS/cards"; fi
    fi
    if has_tool claude; then
      copy_safe "$SRC/examples/claude-code/CLAUDE.md" "$PROJECT_ABS/CLAUDE.md"
      if [ -e "$PROJECT_ABS/.claude/settings.json" ]; then
        echo "Left untouched: $PROJECT_ABS/.claude/settings.json. To add the reminder hook, merge the hooks block from examples/claude-code/settings.json in the repo by hand."
      else
        copy_safe "$SRC/examples/claude-code/settings.json" "$PROJECT_ABS/.claude/settings.json"
      fi
    fi
    if has_tool copilot; then copy_safe "$RULESRC" "$PROJECT_ABS/.github/copilot-instructions.md"; fi
  fi
  if [ "$DOCS" = 1 ]; then
    for f in PLAN.md TASKS.md CHANGELOG.md README.md; do copy_safe "$SRC/$NAME/assets/docs-templates/$f" "$PROJECT_ABS/docs/$f"; done
    copy_safe "$SRC/$NAME/assets/starter/gitignore.template" "$PROJECT_ABS/.gitignore"
  fi
  if [ "$HOOKS" = 1 ]; then
    if [ -d "$PROJECT_ABS/.git" ]; then run bash "$SRC/$NAME/scripts/install-hooks.sh" "$PROJECT_ABS"
    else echo "Skipped hooks: $PROJECT_ABS is not a git repo (run git init first)."; fi
  fi
else
  if [ "$RULES" = 1 ] || [ "$DOCS" = 1 ] || [ "$HOOKS" = 1 ]; then echo "Note: --rules, --docs and --hooks apply to project installs only (leave out --global)."; fi
fi

echo "Done.${COMMIT:+ Installed from commit $COMMIT.}"
[ "$DRY" = 1 ] && echo "This was a dry run, nothing changed." || echo "Restart your AI tool and check that $NAME appears in its skills list."
exit 0
