# Project docs and plan gate

Upkeep after the docs exist (change map, formats, folder structure, handoff): `docs-maintenance.md`. Starter files: `assets/docs-templates/`.

## Step 1: look before you write
Check the repo root and `docs/` for: PLAN.md, README.md, ARCHITECTURE.md, TASKS.md, ROADMAP, notes, any spec or design file.
- Plan exists: read it, follow it, update it when scope changes (only after the user agrees).
- No plan: do NOT start coding. Run the plan discussion below.

## Step 2: plan discussion (when no plan exists)
1. Ask the questions in ONE short batch (max 6). Examples: goal, who uses it, must-have features, stack/hosting, deadline, what is out of scope.
2. Where the user did not answer, state your assumption in one line each.
3. Write a draft `docs/PLAN.md` (template below). Keep it to one page.
4. Wait for the user's "ok" or changes. Only then pick the docs list and start building.
5. Build phase by phase as listed in PLAN.md. Do not jump ahead.

## Step 3: choose docs by project size (do not create all of them every time)
| Project size | Docs to create |
|---|---|
| Small (one page, script, tool) | PLAN.md, TASKS.md, CHANGELOG.md |
| Medium (app with login/DB/admin) | above + ARCHITECTURE.md, SETUP.md, DECISIONS.md (+ DESIGN.md if it has a UI, + AUTH.md if it has login or roles) |
| Large (multi-role, many modules, team) | above + API.md or DATA-MODEL.md, TESTING.md, KNOWN-ISSUES.md |

Put them in `docs/`. README.md stays in the root. If the plan already names its own docs, use those and nothing extra.

## Templates (fill with real content only, no filler)

**PLAN.md**: Goal. Users and roles. Must-have features. Out of scope. Stack and hosting. Phases (each with done-condition). Risks and open questions. Status: draft / approved.

**TASKS.md**: checklist per phase `- [ ] task`. Mark `- [x]` when verified. Add a "Blocked" list.

**ARCHITECTURE.md**: folder structure, how data flows (entry -> logic -> storage -> output), main modules and what each owns, external services.

**DESIGN.md**: brand colors with hex and use, fonts, type scale, spacing scale, radius, shadows, icon set, component rules, motion rules. Tokens only, no screenshots needed.

**SETUP.md**: install steps, env variables (names only, never values), run, test, build, deploy.

**DECISIONS.md**: one entry per decision: date, what, why, what was rejected.

**CHANGELOG.md**: date, what changed, files. One line each.

**API.md / DATA-MODEL.md**: endpoints or collections/tables with fields, types, who can read/write.

**TESTING.md**: what is tested, how to run, manual test checklist.

**KNOWN-ISSUES.md**: issue, impact, workaround, status.

## Keeping docs alive
After each finished task update TASKS.md and CHANGELOG.md in the same change. Edit docs only for facts that are true now. Do not write docs about features that do not exist.
