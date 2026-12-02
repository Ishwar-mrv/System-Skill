#!/usr/bin/env bash
# checkpoint.sh: Replit-style checkpoints with plain git tags. Never destructive.
#   bash checkpoint.sh create "short name"    tag the current commit (needs a clean tree)
#   bash checkpoint.sh list                   checkpoints, newest first
#   bash checkpoint.sh show <name>            what changed since that checkpoint
#   bash checkpoint.sh rollback-plan <name>   what would be lost and safe ways back (prints only)
set -u
cmd="${1:-list}"; arg="${2:-}"
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "Not a git repo"; exit 1; }

resolve() { # name or part of it -> full tag
  git tag -l 'cp/*' | grep -F -- "$1" | tail -1
}

case "$cmd" in
  create)
    [ -z "$arg" ] && { echo "Give a short name: checkpoint.sh create \"auth done\""; exit 1; }
    if [ -n "$(git status --porcelain)" ]; then
      echo "Uncommitted changes exist. Commit first: a checkpoint marks a commit, not loose files."; exit 1
    fi
    slug=$(printf "%s" "$arg" | tr 'A-Z ' 'a-z-' | tr -cd 'a-z0-9-' | cut -c1-40)
    tag="cp/$(date +%Y%m%d-%H%M)-$slug"
    git tag -a "$tag" -m "checkpoint: $arg" || exit 1
    echo "Checkpoint $tag at $(git rev-parse --short HEAD)"
    echo "Next: write the name in docs/TASKS.md (Current status). If data or schema changed, note the migration in docs/CHANGELOG.md."
    echo "The tag is local. Pushing it (git push origin $tag) needs the user's yes."
    ;;
  list)
    git tag -l 'cp/*' --sort=-creatordate --format='%(refname:short)  %(objectname:short)  %(contents:subject)' | head -20
    [ -z "$(git tag -l 'cp/*')" ] && echo "No checkpoints yet."
    ;;
  show)
    tag=$(resolve "$arg"); [ -z "$tag" ] && { echo "No checkpoint matches '$arg'"; exit 1; }
    echo "Since $tag:"; git log --oneline "$tag"..HEAD | head -20
    echo "Files:"; git diff --stat "$tag"..HEAD | tail -15
    ;;
  rollback-plan)
    tag=$(resolve "$arg"); [ -z "$tag" ] && { echo "No checkpoint matches '$arg'"; exit 1; }
    short=${tag#cp/}
    n=$(git rev-list --count "$tag"..HEAD)
    echo "Going back to $tag would undo $n commit(s) and these files:"
    git diff --stat "$tag"..HEAD | tail -15
    [ -n "$(git status --porcelain)" ] && echo "WARNING: uncommitted changes exist and would be lost by a hard reset."
    mig=$(git diff --name-only "$tag"..HEAD -- supabase/migrations migrations 2>/dev/null)
    if [ -n "$mig" ]; then
      echo "DATABASE: these migrations were added since the checkpoint. A code rollback does NOT undo them:"
      echo "$mig" | sed 's/^/  /'
    fi
    echo
    echo "Safe options (this command changed nothing):"
    echo "  1) Look only:            git switch --detach $tag   (come back with: git switch -)"
    echo "  2) New branch from it:   git switch -c rollback/$short $tag"
    echo "  3) Undo, keep history:   git revert --no-commit $tag..HEAD   then commit (good for pushed work)"
    echo "  4) Hard reset destroys later commits. Only with the user's explicit yes, and first run:"
    echo "       git branch backup/$short"
    echo "Production data is never rolled back by the AI. Point-in-time restore is the user's decision on the host."
    ;;
  *) echo "Usage: checkpoint.sh create|list|show|rollback-plan [name]"; exit 1 ;;
esac
