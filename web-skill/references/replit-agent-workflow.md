# Replit-style agent workflow (plan card, tasks, checkpoints, testing)

Replit Agent is an AI builder that works inside the project: it plans, writes code, runs the app, tests it, and saves recovery points. This file turns its working pattern into steps any AI tool can follow with git, docs and the scripts in this skill. The product details below come from Replit's public docs read on 2026-12-01. Names, limits and prices change often, so check the current docs before relying on a detail.

## The pattern in one line
Plan first and approve it, split into small tasks, build in isolation, test the real user path, save a checkpoint, review before you apply, and recover without fear.

## What Replit does, and what this skill does instead
| Replit feature | What it does | This skill |
|---|---|---|
| Plan mode | Agent reads the project and discusses a plan without changing files, then starts building after approval | Plan gate (0c): no code before the plan is approved. Use the plan card below |
| Task plan card | Shows what will be built and why, how "done" looks, what is out of scope, numbered steps | Plan card in TASKS.md (template in `assets/docs-templates/TASKS.md`) |
| Tasks and background tasks | Big goal cut into small tasks. Each runs on its own copy of the project and changes the main version only after review. Dependencies are detected | One branch (or `git worktree`) per task, `needs:` field in TASKS.md, merge only after review |
| Parallel work | The limit is the reviewer's attention. Start with 2 tasks, then 3 | Same cap as the agent rule: default 0, max 3 |
| Checkpoints | Saved automatically at milestones. Capture files, the AI's context, tasks and optionally the dev database. Each is also a git commit. You can go back and forward | Checkpoint = verified commit + tag (`scripts/checkpoint.sh`) + TASKS.md status. Context lives in docs |
| Rollback | Restores a checkpoint. By default it does not touch the database. Production data is restored separately | Safe rollback procedure below. Database is a separate decision |
| App Testing | Agent opens the app in a real browser, clicks like a user, fills forms with mock data, fixes what breaks. Web apps only, runs periodically, not after every message | Browser test pass below. Humans still test the critical paths |
| Built-in code review | Agent reviews its own code for bugs before returning work | Self-review pass below |
| `replit.md` | Project context file in the root. Agent reads it every time, can update it. Keep it short, examples beat abstract rules. Works for Agent only | `AGENTS.md` or `CLAUDE.md`, and `assets/starter/replit.md` for Replit projects |
| Web search | Agent looks up current libraries and docs | `research-first.md` |
| Modes and model routing | Light mode for small scoped edits, stronger mode for complex work, asks before paid work | Effort routing below |
| Managed dev and prod databases | Separate databases. Agent works on dev and cannot change production data | AI works on the dev or local database. Production changes only through reviewed migrations the user applies |

## Plan card (one per task, in docs/TASKS.md)
```
- [ ] T-007 {{task title}}
  - why: {{one line}}
  - done when: {{2 or 3 checks a person can run}}
  - out of scope: {{what this task must NOT touch}}
  - needs: {{none, or T-ids that must finish first}}
  - steps: 1) ... 2) ... 3) ...
  - test: {{exact path to click or command to run}}
```
Too broad? Cut it. A task should finish in one sitting and be reviewable in a few minutes. If the plan does not say how to test the result, it is not ready.

## Tasks and isolation
1. List tasks with `needs:` so order is clear. A dashboard task needs the database task first.
2. Each task gets its own branch: `feat/<task>` (see `git-and-github.md`). For true parallel work use `git worktree add ../<task> -b feat/<task>` so copies do not overwrite each other.
3. Tasks that touch the same files run one after the other, not in parallel.
4. Do not use more than 2 parallel tasks at first, never more than 3.
5. Nothing reaches main until its task is reviewed (below). A task that is not wanted is dismissed by deleting its branch (ask first).

## Checkpoints
- A checkpoint is created after each verified slice: tests or the manual path passed, preflight passed, docs updated, work committed.
- Run `bash scripts/checkpoint.sh create "short name"`. It tags the commit as `cp/<date>-<name>`. Use `list` and `show <name>` to browse. Tags stay local until the user approves pushing them.
- Record in TASKS.md "Current status" the last checkpoint name. If the database changed, write the migration name in CHANGELOG.md. The code checkpoint does not save data.
- Before a risky change (auth, migrations, large refactor) create a checkpoint first.

## Safe rollback
1. Run `bash scripts/checkpoint.sh rollback-plan <name>`. It prints what would be lost, which migrations were added, and the safe options. It changes nothing.
2. Tell the user in plain words what will be undone: commits, files, and whether database changes are involved. The code rollback does not roll back the database.
3. Prefer, in this order: look only (`git switch --detach <tag>`), a new branch from the checkpoint (`git switch -c rollback/<name> <tag>`), `git revert` (keeps history, good for pushed work).
4. `git reset --hard` destroys later commits. Only with the user's explicit yes, and after `git branch backup/<name>` so the work can be recovered.
5. Production data: never rolled back by the AI. Point-in-time restore is the user's decision on the host (Supabase, Replit or other).

## Browser test pass
- If a browser tool or Playwright is available: run the real user paths (signup and login, each role, forms with valid and invalid data, payments in test mode, mobile width) and record pass or fail per path. Fix what breaks, then run them again.
- No browser tool: write the manual checklist in docs/TESTING.md and say "not verified in a browser".
- Test after a meaningful batch of changes, not after every message. Always test the critical paths yourself before publishing: login, permissions, anything with money or personal data.
- Use fake data for tests. Never real student or customer data.

## Self-review pass (before you say done)
1. Read your own diff. Is every changed line needed for this task?
2. Does it meet each "done when" check in the plan card?
3. Bugs: null cases, error paths, async timing, wrong status codes?
4. Security: secrets, server-side permission checks, injection (see `security.md`)?
5. Anything added that was not asked for? Remove it.
6. Run `scripts/preflight.sh`.

## Review before apply (the human step)
The classic mistake is approving work nobody checked. For each task: test the task's result, read the diff, check the "done when" list, then merge. If it fails, send it back with the exact failure. Do not merge several unreviewed tasks at once.

## Effort routing (cost and speed)
| Work | How to run it |
|---|---|
| Visual tweak, copy change, small bug fix | Light, fast model or minimal reasoning. Tiny diff. Direct to a task or branch |
| Normal feature | Standard model. Plan card first, then build |
| Auth, payments, database schema, security rules, architecture, big refactor | Strongest model and deep reasoning. Plan first and get approval, test in a browser, extra review |
| Exploration, brainstorming | Plan mode only, no file changes |
Confirm before expensive work (many tasks, huge refactors, long test runs). Set a budget or usage alert when the tool offers one. Fewer, smaller requests cost less than many vague ones.

## Project context file
Keep a short context file in the project root that the AI reads every time: purpose, stack, conventions, current phase, rules. Under about 100 lines, examples instead of abstract text, updated as the project changes (the AI may propose updates, the user approves rule changes). It applies to one tool only, so keep the same facts in `docs/` too:
- Claude Code: `CLAUDE.md`. Many other tools: `AGENTS.md`.
- Replit: `replit.md` in the root (subfolders are not detected). Template: `assets/starter/replit.md`.

## If the project runs on Replit
- Put `replit.md` in the root (use the template). Use Plan mode for new features and anything unclear, switch to Build after approving the plan.
- Use tasks for parallel work, review each result, then apply it. Start with 2 tasks.
- Checkpoints are automatic. By default a rollback does not restore the database, so choose that option on purpose. Production data is restored separately.
- Turn App Testing on when the plan allows it, still test login, permissions and payments by hand.
- Store keys with Replit Secrets, never in code. Dev and production databases are separate. Do not paste production data into the dev one.
- Pick the mode to match the work (light for small edits, strongest for auth, database and refactors). Mode names change, check the current docs.

## Limits
This skill copies the discipline, not the platform. It cannot make automatic snapshots of a database, record a test video, or isolate tasks in a managed sandbox. It uses git, docs and scripts instead. The results depend on the model and tools that run it.

## Sources (Replit docs, read 2026-12-01)
- docs.replit.com/learn/build-with-agent and /tutorials/plan-vs-build-mode
- docs.replit.com/core-concepts/agent/task-system and /learn/build-in-parallel
- docs.replit.com/features/version-control/checkpoints-and-rollbacks
- docs.replit.com/replitai/app-testing
- docs.replit.com/features/project-setup/replit-dot-md
- docs.replit.com/features/agent/agent-modes
