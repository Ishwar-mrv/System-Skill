#!/usr/bin/env bash
# install.sh: installs heavy-project-coding skill and rules into a project or global directory.
# Usage: bash install.sh [--tool claude|antigravity|agents|cursor|copilot|codex|all] [--project PATH] [--global] [--lite] [--hooks] [--docs] [--force]
set -euo pipefail

TOOLS="all"
PROJECT="."
GLOBAL=0
LITE=0
HOOKS=0
DOCS=0
FORCE=0
REPO_URL="${SYSTEM_SKILL_REPO:-https://github.com/Ishwar-mrv/System-Skill.git}"

usage() {
  cat <<'EOF'
Usage: install.sh [options]
  --tool LIST     Comma-separated: claude, antigravity, agents, cursor, copilot, codex, all (default: all)
  --project PATH  Target project directory (default: .)
  --global        Install skills globally into $HOME (~/.claude/skills, ~/.agents/skills)
  --lite          Use AGENTS-lite.md and cards/ instead of full AGENTS.md
  --hooks         Install git hooks into the project (requires .git)
  --docs          Copy starter docs/ templates and .gitignore if missing
  --force         Overwrite existing rule/config files
  -h, --help      Show this help
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --tool) [ $# -ge 2 ] || { echo "Missing value for --tool"; exit 1; }; TOOLS="$2"; shift 2 ;;
    --project) [ $# -ge 2 ] || { echo "Missing value for --project"; exit 1; }; PROJECT="$2"; shift 2 ;;
    --global) GLOBAL=1; shift ;;
    --lite) LITE=1; shift ;;
    --hooks) HOOKS=1; shift ;;
    --docs) DOCS=1; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1"; usage; exit 1 ;;
  esac
done

copy_file_safe() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] && [ "$FORCE" -ne 1 ]; then
    echo "Skipped (exists): $dst (use --force to overwrite)"
    return
  fi
  cp "$src" "$dst"
  echo "Installed: $dst"
}

copy_skill_dir() {
  local src_skill="$1" skills_root="$2"
  mkdir -p "$skills_root"
  local dst="$skills_root/heavy-project-coding"
  rm -rf "$dst"
  cp -R "$src_skill" "$dst"
  echo "Installed skill: $dst"
}

has_tool() {
  local needle="$1"
  printf ",%s," "$EXPANDED_TOOLS" | grep -q ",$needle,"
}

EXPANDED_TOOLS=""
OLD_IFS="$IFS"
IFS=','
for raw in $TOOLS; do
  t=$(printf "%s" "$raw" | tr '[:upper:]' '[:lower:]' | tr -d ' ')
  case "$t" in
    all) EXPANDED_TOOLS="$EXPANDED_TOOLS,claude,antigravity,cursor,copilot" ;;
    agents) EXPANDED_TOOLS="$EXPANDED_TOOLS,antigravity" ;;
    claude|antigravity|cursor|copilot|codex) EXPANDED_TOOLS="$EXPANDED_TOOLS,$t" ;;
    "") ;;
    *) echo "Unknown tool: $t"; exit 1 ;;
  esac
done
IFS="$OLD_IFS"
EXPANDED_TOOLS="${EXPANDED_TOOLS#,}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || pwd)"
TEMP_DIR=""
cleanup() {
  if [ -n "$TEMP_DIR" ] && [ -d "$TEMP_DIR" ]; then
    rm -rf "$TEMP_DIR"
  fi
}
trap cleanup EXIT

if [ -f "$SCRIPT_DIR/heavy-project-coding/SKILL.md" ]; then
  SRC_ROOT="$SCRIPT_DIR"
else
  command -v git >/dev/null 2>&1 || { echo "git is required to download $REPO_URL"; exit 1; }
  TEMP_DIR=$(mktemp -d)
  echo "Downloading skill from $REPO_URL..."
  git clone --depth 1 --quiet "$REPO_URL" "$TEMP_DIR"
  SRC_ROOT="$TEMP_DIR"
fi

SKILL_SRC="$SRC_ROOT/heavy-project-coding"
if [ "$LITE" -eq 1 ]; then
  RULES_SRC="$SRC_ROOT/heavy-project-coding/assets/lite/AGENTS-lite.md"
else
  RULES_SRC="$SRC_ROOT/AGENTS.md"
fi

if [ "$GLOBAL" -eq 1 ]; then
  if has_tool claude; then
    copy_skill_dir "$SKILL_SRC" "$HOME/.claude/skills"
  fi
  if has_tool antigravity || has_tool codex; then
    copy_skill_dir "$SKILL_SRC" "$HOME/.agents/skills"
  fi
  if has_tool cursor || has_tool copilot; then
    echo "Note: cursor and copilot rules are project-scoped. Run without --global inside a project."
  fi
  if [ "$HOOKS" -eq 1 ] || [ "$DOCS" -eq 1 ]; then
    echo "Note: --hooks and --docs only apply to project installs (without --global)."
  fi
else
  mkdir -p "$PROJECT"
  TARGET_ROOT="$(cd "$PROJECT" && pwd)"

  if has_tool claude; then
    copy_skill_dir "$SKILL_SRC" "$TARGET_ROOT/.claude/skills"
    if [ "$LITE" -ne 1 ]; then
      copy_file_safe "$SRC_ROOT/examples/claude-code/CLAUDE.md" "$TARGET_ROOT/CLAUDE.md"
      copy_file_safe "$SRC_ROOT/examples/claude-code/settings.json" "$TARGET_ROOT/.claude/settings.json"
    fi
  fi

  if has_tool antigravity || has_tool codex; then
    copy_skill_dir "$SKILL_SRC" "$TARGET_ROOT/.agents/skills"
    copy_file_safe "$RULES_SRC" "$TARGET_ROOT/AGENTS.md"
    if [ "$LITE" -eq 1 ]; then
      CARDS_DST="$TARGET_ROOT/cards"
      if [ ! -e "$CARDS_DST" ] || [ "$FORCE" -eq 1 ]; then
        rm -rf "$CARDS_DST"
        cp -R "$SRC_ROOT/heavy-project-coding/assets/lite/cards" "$CARDS_DST"
        echo "Installed: $CARDS_DST"
      else
        echo "Skipped (exists): $CARDS_DST (use --force to overwrite)"
      fi
    fi
  fi

  if has_tool cursor; then
    copy_file_safe "$RULES_SRC" "$TARGET_ROOT/.cursorrules"
  fi

  if has_tool copilot; then
    copy_file_safe "$RULES_SRC" "$TARGET_ROOT/.github/copilot-instructions.md"
  fi

  if [ "$DOCS" -eq 1 ]; then
    for tpl in PLAN.md TASKS.md CHANGELOG.md README.md; do
      copy_file_safe "$SRC_ROOT/heavy-project-coding/assets/docs-templates/$tpl" "$TARGET_ROOT/docs/$tpl"
    done
    copy_file_safe "$SRC_ROOT/heavy-project-coding/assets/starter/gitignore.template" "$TARGET_ROOT/.gitignore"
  fi

  if [ "$HOOKS" -eq 1 ]; then
    if [ -d "$TARGET_ROOT/.git" ]; then
      bash "$SRC_ROOT/heavy-project-coding/scripts/install-hooks.sh" "$TARGET_ROOT"
    else
      echo "Skipped hooks: $TARGET_ROOT is not a git repo (run 'git init' first)."
    fi
  fi
fi

echo "Done."
