# Keeping docs in sync (structure, change map, workflow)

Docs are part of the change. A feature, edit or fix is not finished until the docs match it. Templates are in `assets/docs-templates/`. Checker: `scripts/docs-check.sh`.

## Folder structure
```
project/
  README.md                what it is, how to run (short)
  AGENTS.md or CLAUDE.md   project rules, points to docs/ (snippet below)
  docs/
    README.md              index of docs + change map (read this first)
    PLAN.md  TASKS.md  CHANGELOG.md                       small projects
    DECISIONS.md  ARCHITECTURE.md  SETUP.md  DESIGN.md    medium projects
    DATA-MODEL.md  API.md  TESTING.md  KNOWN-ISSUES.md    large projects
    AUTH.md                    any project with login or roles
    features/<kebab-name>.md   one file per bigger feature
    audits/YYYY-MM-DD-audit.md audit reports
    archive/                   obsolete docs (do not delete without a yes)
  src/ ...                 the project's own code structure
```
Create only the docs the project size needs (see `project-docs.md`). Copy from `assets/docs-templates/`, fill every `{{placeholder}}`, remove sections that do not apply.

## Code folder structure
- Follow the structure that exists. Do not move or rename folders without the user's yes.
- New file goes next to the files that do the same job. Same naming style as its neighbours. One responsibility per file.
- New project: propose the structure in PLAN.md or ARCHITECTURE.md and wait for the ok. Typical shapes: web app (`src/components`, `pages` or `routes`, `lib`, `styles`, `assets`), API (`routes`, `services`, `models`, `middleware`, `config`, `tests`), database (`supabase/migrations`).

## Workflow for every chat that changes the project
1. **Start:** read `docs/README.md`, `PLAN.md`, `TASKS.md` and only the doc of the area you will touch. Not every doc.
2. **Classify the request:** new feature, edit, bug fix, refactor, config or dependency, UI, data.
3. **Scope check:** if it goes beyond PLAN.md, say so in one line and wait for the ok. After the ok, add the change to PLAN.md under "Plan changes".
4. **Do the work** with the rest of this skill.
5. **Update docs in the same change** using the change map below. Small targeted edits, not rewrites.
6. **Docs sync check:** run `scripts/docs-check.sh` if bash exists. Compare the docs with your diff: file names, routes, env variables, commands, table names.
7. **Report:** list the docs files you updated.
8. **Handoff:** before the chat ends or gets long, update "Current status" in TASKS.md (in progress, next step, open questions) so a new chat can continue.

## Change map
| Change | Update |
|---|---|
| New feature | TASKS, CHANGELOG, features/<name>.md (or ARCHITECTURE), DATA-MODEL if data, DESIGN if UI, SETUP if env var or dependency, TESTING if tests. PLAN only if scope changed and the user agreed |
| Edit to existing feature | CHANGELOG, the feature doc (edit the text, do not add a contradicting note), TASKS if tracked |
| Bug fix | CHANGELOG (Fixed), KNOWN-ISSUES (remove or mark fixed), TASKS |
| Refactor | ARCHITECTURE, DECISIONS, CHANGELOG |
| Dependency, env var, deploy change | SETUP, CHANGELOG, DECISIONS if it was a choice |
| Login, roles, permissions, profile change | AUTH (matrix and flows), DATA-MODEL, TESTING (auth test results), DECISIONS, CHANGELOG |
| Database or Supabase change | DATA-MODEL, CHANGELOG with the migration file name, DECISIONS |
| UI, theme, component rule | DESIGN, CHANGELOG |
| Security change | CHANGELOG (Security), KNOWN-ISSUES if something remains, DECISIONS |
| Feature removed or dropped | CHANGELOG (Removed), PLAN scope, remove mentions, move its doc to archive/ |
| User changes the scope or plan | PLAN (after the user agrees), DECISIONS |
| Audit | audits/YYYY-MM-DD-audit.md, KNOWN-ISSUES for what is not fixed, TASKS, CHANGELOG |

## Formats
- **CHANGELOG:** newest first. `## YYYY-MM-DD`, then one line each: `- Added|Changed|Fixed|Removed|Security: what (files)`.
- **TASKS:** `- [ ] T-012 task`, `- [x]` when verified. Stable IDs. Blocked tasks in their own list. Finished phase moves to "Done". Keep "Current status" at the top.
- **DECISIONS:** `D-007 | date | decision | why | rejected | status`. A changed decision gets a new row and the old one is marked superseded.
- **Feature docs:** status (planned, in progress, done, dropped), purpose, flow, files, data, permissions, edge cases, last changed.
- **Dates:** use the real date from the system (`date +%F`) or the user. Never invent a date. Unknown: leave the order of entries to show the sequence.

## Rules
1. Docs say what is true now. Do not write planned work as done. Use the status words.
2. One fact lives in one place. Link to it, do not copy it.
3. Code is the truth for what exists. If doc and code disagree, tell the user, then fix the doc (or ask if the code is wrong).
4. Edit the old text when facts change. Do not stack "update:" notes that contradict each other.
5. Short and scannable: tables and lists, no filler, no marketing text. Keep each doc under about 300 lines, split into `features/` when longer.
6. Never write secret values in docs. Env variable names only.
7. No docs deleted without a yes. Move outdated ones to `archive/`.
8. The project has no docs: create `docs/TASKS.md` and `docs/CHANGELOG.md` from the templates and record this change. Propose `PLAN.md` as a draft and wait for approval. Create the other docs only when the project size needs them.
9. Larger projects: keep `docs/README.md` as the index so the next chat reads one file first and saves tokens.
10. Strict scope applies to docs too: update the docs for what changed, do not rewrite or reorganize docs that were not affected.

Replit projects: put the same short rules in `replit.md` in the project root (template: `assets/starter/replit.md`). The Replit Agent reads that file, not AGENTS.md.

## Snippet for the project's own AGENTS.md or CLAUDE.md
```
## Project docs
Before any work read docs/README.md, docs/PLAN.md and docs/TASKS.md.
After every change update the docs listed in the change map in docs/README.md, in the same change.
Do not change the plan or scope without the user's ok. List the docs you updated in your report.
```
