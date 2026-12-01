# Heavy Project Coding Skill

A universal Claude skill for fast, correct coding in large codebases, any language or stack.

## What it does
Makes Claude follow a disciplined loop: **Orient -> Locate -> Understand -> Edit -> Verify -> Report**, with search-first reading, root-cause debugging, smallest-diff edits and honest verification.

## Other AI tools

For Cursor, Copilot, ChatGPT, Gemini and other agents, use `AGENTS.md` in the repo root. It is the same workflow in one short file.

## Small models and long chats

Use the lite pack in `heavy-project-coding/assets/lite/`: a 40-line `AGENTS-lite.md`, one 10-line task card per job, a handoff template for new chats, and a git hook (`scripts/install-hooks.sh`) that runs `preflight.sh` on every commit. See `assets/lite/README.md`.

## When the AI forgets the rules

See `REMINDERS.md` for paste-ready reminders and automatic options (Claude Code hook, `CLAUDE.md`, `AGENTS.md`). The skill also has a self-check and a "reminder" trigger built in.

## Structure
```
heavy-project-coding/
  SKILL.md                  # core workflow (always loaded)
  references/               # loaded only when needed
    stack-detection.md
    web-frontend.md
    backend.md
    data-and-cloud.md
    mobile-and-other.md
    debug-playbook.md
    project-docs.md           # plan gate, docs list and templates
    agents-and-tokens.md      # sub-agent limits, token saving
    research-first.md         # how to use docs, websites and GitHub before coding
    security.md               # secure coding checklist, platform checks, reporting
    ui-ux.md                  # premium UI/UX rules, palettes, icons, motion, anti-slop
    build-mode.md             # plan then build a complete premium website or app
    auth-and-profiles.md      # authentication, authorization, profile system, test matrix
    typography.md             # fonts, pairings, loading, Hindi text rules
    git-and-github.md         # what to push, when, branch decision table, push rules
    docs-maintenance.md       # keep docs in sync: folder structure, change map, workflow
    supabase.md               # read the SQL first, migrations, RLS, client rules
    project-audit.md          # scan a built project, report issues, fix in order
  scripts/
    preflight.sh              # finish-line check on changed files only, blocks secrets
    install-hooks.sh          # git hooks: pre-commit, commit-msg, pre-push
    quick-scan.sh             # read-only fast scan (needs bash)
    docs-check.sh             # checks docs exist and match the latest change (needs bash)
  assets/
    lite/                     # AGENTS-lite, task cards, handoff and reminder for small models
    starter/gitignore.template  # .gitignore to copy at project start
    starter/tokens.css        # design tokens and base styles to copy into a new project
    docs-templates/           # starter docs: PLAN, TASKS, CHANGELOG, DESIGN, ... features/
    speed-toolkit.md
```

## Install

### Windows Terminal (PowerShell)
Run directly inside any project folder (installs for Claude Code, Antigravity/Agents, Cursor, and Copilot):
```powershell
irm https://raw.githubusercontent.com/Ishwar-mrv/System-Skill/main/install.ps1 | iex
```
With options (hooks, starter `docs/`, specific tool):
```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Ishwar-mrv/System-Skill/main/install.ps1))) -Tool all -Hooks -Docs
```
Install globally across all projects (`~/.claude/skills/` and `~/.agents/skills/`):
```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/Ishwar-mrv/System-Skill/main/install.ps1))) -Global
```
From a local clone:
```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Project C:\path\to\your-project -Tool all -Hooks -Docs
```
Parameters: `-Tool claude|antigravity|agents|cursor|copilot|codex|all`, `-Project <path>`, `-Global`, `-Lite`, `-Hooks`, `-Docs`, `-Force`.

### macOS / Linux / Git Bash
```bash
curl -fsSL https://raw.githubusercontent.com/Ishwar-mrv/System-Skill/main/install.sh | bash
```
With options or from a local clone:
```bash
bash install.sh --project /path/to/your-project --tool all --hooks --docs
bash install.sh --global --tool claude,antigravity
```

### Manual
- **Claude Code**: copy `heavy-project-coding/` into `~/.claude/skills/` (global) or `<project>/.claude/skills/` (per project).
- **Antigravity / Agents / Codex**: copy `heavy-project-coding/` into `~/.agents/skills/` (global) or `<project>/.agents/skills/` and `AGENTS.md` to project root.
- **Cursor / Copilot**: copy `AGENTS.md` to `.cursorrules` or `.github/copilot-instructions.md`.
- **Claude.ai**: zip the `heavy-project-coding` folder and upload via Settings > Skills.

## Honest note
A skill improves workflow and consistency, not raw intelligence. Best results come with an agentic tool (Claude Code) that can read files, edit them and run commands.

## Contributing
Add a new stack by creating a file in `references/` and a row in the routing table in `SKILL.md`. Keep SKILL.md under 500 lines.

## Credits

Created by Ishwar Singh, written with help from Claude (Anthropic).

## License
MIT
