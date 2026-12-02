# Web-Skill

Universal coding workflow, security rules, and git safety scripts for AI coding tools (Claude Code, Codex, Antigravity, Cursor, GitHub Copilot).

## Install

### Windows Terminal (PowerShell)
```powershell
irm https://raw.githubusercontent.com/Ishwar-mrv/System-Skill/main/install.ps1 -OutFile install.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Global
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Project . -Rules -Docs -Hooks
```

### Mac / Linux / WSL / Git Bash
```bash
curl -fsSLO https://raw.githubusercontent.com/Ishwar-mrv/System-Skill/main/install.sh
bash install.sh --global
bash install.sh --project . --rules --docs --hooks
```

### Options
| Flag | What it does |
|---|---|
| `-Tool` / `--tool` | `claude`, `codex`, `antigravity`, `cursor`, `copilot`, or `all` (default: `all`) |
| `-Global` / `--global` | Install for all projects |
| `-Project` / `--project` | Target project folder (default: `.`) |
| `-Rules` / `--rules` | Project only: add `AGENTS.md`, `CLAUDE.md`, or `copilot-instructions.md` |
| `-Lite` / `--lite` | With `-Rules`/`--rules`: use short `AGENTS-lite.md` + `cards/` for small models |
| `-Docs` / `--docs` | Project only: copy starter `docs/` templates and `.gitignore` if missing |
| `-Hooks` / `--hooks` | Project only: install `pre-commit`, `commit-msg`, and `pre-push` git hooks (requires Git + Bash) |
| `-Force` / `--force` | Replace existing files (backs up old copy first; never overwrites `.claude/settings.json`) |
| `-DryRun` / `--dry-run` | Preview changes without modifying files |
| `-Ref` / `--ref` | Pin a git branch or tag (e.g. `v1.0.0`) |

## Skill paths (manual copy)

Copy `web-skill/` into your tool's skills folder and restart the tool:

| Tool | Project | Global |
|---|---|---|
| Claude Code | `.claude/skills/web-skill/` | `~/.claude/skills/web-skill/` |
| Codex / Cursor | `.agents/skills/web-skill/` | `~/.agents/skills/web-skill/` |
| Antigravity | `.agents/skills/web-skill/` | `~/.gemini/config/skills/web-skill/` |
| GitHub Copilot | `.github/skills/web-skill/` | `~/.copilot/skills/web-skill/` |
| Claude.ai | Zip `web-skill/` and upload in Settings > Skills | — |

## What's inside
- `web-skill/`: `SKILL.md` workflow, `references/` (stack, security, UI/UX, auth, Supabase, git, docs), `scripts/` (`preflight.sh`, `install-hooks.sh`, `checkpoint.sh`, `docs-check.sh`, `quick-scan.sh`), and `assets/` (`lite/`, `starter/`, `docs-templates/`).
- `AGENTS.md` / `REMINDERS.md`: Standalone rules and paste-ready reminders for any AI tool.
- `examples/claude-code/`: Sample `CLAUDE.md` and `settings.json` prompt hook.

## License
MIT
