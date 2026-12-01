# Claude Code setup

1. Copy `CLAUDE.md` to your project root.
2. Copy the `hooks` block from `settings.json` into `.claude/settings.json` in your project (or `~/.claude/settings.json` for all projects). If the file already exists, merge it, do not overwrite.
3. Restart Claude Code. The hook output is added to context on every prompt.
