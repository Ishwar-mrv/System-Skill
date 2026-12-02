# Web-Skill

A universal Claude skill for fast, correct coding in large codebases, any language or stack.

## What it does
Makes Claude follow a disciplined loop: **Orient -> Locate -> Understand -> Edit -> Verify -> Report**, with search-first reading, root-cause debugging, smallest-diff edits and honest verification.

## Other AI tools

For Cursor, Copilot, ChatGPT, Gemini and other agents, use `AGENTS.md` in the repo root. It is the same workflow in one short file.

## Small models and long chats

Use the lite pack in `web-skill/assets/lite/`: a 40-line `AGENTS-lite.md`, one 10-line task card per job, a handoff template for new chats, and a git hook (`scripts/install-hooks.sh`) that runs `preflight.sh` on every commit. See `assets/lite/README.md`.

## When the AI forgets the rules

See `REMINDERS.md` for paste-ready reminders and automatic options (Claude Code hook, `CLAUDE.md`, `AGENTS.md`). The skill also has a self-check and a "reminder" trigger built in.

## Structure
```
web-skill/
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
    replit-agent-workflow.md  # plan card, tasks, checkpoints, rollback, browser tests, replit.md
    git-and-github.md         # what to push, when, branch decision table, push rules
    docs-maintenance.md       # keep docs in sync: folder structure, change map, workflow
    supabase.md               # read the SQL first, migrations, RLS, client rules
    project-audit.md          # scan a built project, report issues, fix in order
  scripts/
    preflight.sh              # finish-line check on changed files only, blocks secrets
    checkpoint.sh             # checkpoints as git tags, rollback plan (never destructive)
    install-hooks.sh          # git hooks: pre-commit, commit-msg, pre-push
    quick-scan.sh             # read-only fast scan (needs bash)
    docs-check.sh             # checks docs exist and match the latest change (needs bash)
  assets/
    lite/                     # AGENTS-lite, task cards, handoff and reminder for small models
    starter/replit.md           # project rules file for Replit Agent
    starter/gitignore.template  # .gitignore to copy at project start
    starter/tokens.css        # design tokens and base styles to copy into a new project
    docs-templates/           # starter docs: PLAN, TASKS, CHANGELOG, DESIGN, ... features/
    speed-toolkit.md
```

## Quick install (installers)

Read the script first, then run it. Use the dry run to see what would change.

Windows PowerShell:
```
irm https://raw.githubusercontent.com/Ishwar-mrv/System-Skill/main/install.ps1 -OutFile install.ps1
notepad install.ps1
.\install.ps1 -Global -DryRun
.\install.ps1 -Global -Tool claude,codex,antigravity,cursor
```
Mac, Linux, WSL or Git Bash:
```
curl -fsSLO https://raw.githubusercontent.com/Ishwar-mrv/System-Skill/main/install.sh
less install.sh
bash install.sh --global --dry-run
bash install.sh --global --tool claude,codex,antigravity,cursor
```
For one project instead of all projects, leave out `-Global` and add `-Project <folder>` (`--project <folder>`). Extras for a project: `-Rules` (AGENTS.md, CLAUDE.md), `-Lite` (short rules for small models), `-Docs` (docs templates and .gitignore), `-Hooks` (git hooks, needs Git Bash on Windows). An existing skill is replaced only with `-Force`, and the old copy is backed up first. Existing `.claude/settings.json` is never overwritten. Pin a release with `-Ref v1.0.0` (`--ref v1.0.0`) once you have tagged one.
`install.sh` was tested on Linux. `install.ps1` has the same logic but was not run on Windows yet: run it with `-DryRun` first.

## Install (manual copy)

The skill is the folder `web-skill/` with a `SKILL.md` in the open Agent Skills format. Copy the folder into the skills directory of your tool, then restart the tool. The folder name must match `name:` in SKILL.md (it does: `web-skill`).

| Tool | This project only | All projects |
|---|---|---|
| Claude Code | `.claude/skills/web-skill/` | `~/.claude/skills/web-skill/` |
| Codex | `.agents/skills/web-skill/` | `~/.agents/skills/web-skill/` |
| Antigravity | `.agents/skills/web-skill/` (older `.agent/skills/` still works) | `~/.gemini/config/skills/web-skill/` |
| Cursor | `.agents/skills/web-skill/` or `.cursor/skills/web-skill/` | `~/.agents/skills/web-skill/` or `~/.cursor/skills/web-skill/` |
| GitHub Copilot in VS Code | `.github/skills/web-skill/` | `~/.copilot/skills/web-skill/` |
| Claude.ai | zip only the `web-skill` folder, upload in Settings, Skills | |

One copy in `.agents/skills/` serves Codex, Antigravity and Cursor. Cursor also reads `.claude/skills/` and `.codex/skills/`.

Mac or Linux, project install for Codex, Antigravity and Cursor:
```
mkdir -p .agents/skills && cp -r web-skill .agents/skills/
```
Windows PowerShell:
```
New-Item -ItemType Directory -Force .agents\skills | Out-Null; Copy-Item -Recurse web-skill .agents\skills\
```
Antigravity, all projects:
```
mkdir -p ~/.gemini/config/skills && cp -r web-skill ~/.gemini/config/skills/
```
Paths were taken from each tool's public docs in December 2026 and tool vendors change them, so check the docs of your tool if the skill does not show up. Tools that have no skills support can use `AGENTS.md` (Codex reads it) or the lite pack in `web-skill/assets/lite/`. The scripts need bash (Git Bash or WSL on Windows).

## Honest note
A skill improves workflow and consistency, not raw intelligence. Best results come with an agentic tool (Claude Code) that can read files, edit them and run commands.

## Contributing
Add a new stack by creating a file in `references/` and a row in the routing table in `SKILL.md`. Keep SKILL.md under 500 lines.

## Credits

Created by Ishwar Singh, written with help from Claude (Anthropic).

## License
MIT
