# Docs index

| File | What it holds | Update when |
|---|---|---|
| PLAN.md | goal, scope, phases, approval | scope changes (user agrees first) |
| TASKS.md | current status, task checklist | every task start and finish |
| CHANGELOG.md | every change, newest first | every change |
| DECISIONS.md | why a choice was made | a real choice was made |
| ARCHITECTURE.md | folder structure, data flow, modules | structure or flow changes |
| DESIGN.md | colors, fonts, spacing, components | UI tokens or components change |
| AUTH.md | roles, permission matrix, auth flows, session policy | login, role or permission change |
| DATA-MODEL.md | tables or collections, fields, access rules | schema or rules change |
| SETUP.md | install, env variable names, run, deploy | dependency, env var or deploy change |
| TESTING.md | what is tested, how to run | tests change |
| KNOWN-ISSUES.md | open problems and workarounds | issue found or fixed |
| features/ | one file per bigger feature | that feature changes |

## Change map (what to update)
- New feature: TASKS, CHANGELOG, features/<name>.md (or ARCHITECTURE), DATA-MODEL if data, DESIGN if UI, SETUP if env or dependency. PLAN only if scope changes and the user agreed.
- Edit to a feature: CHANGELOG, that feature's doc, TASKS if tracked.
- Bug fix: CHANGELOG, KNOWN-ISSUES, TASKS.
- Refactor: ARCHITECTURE, DECISIONS, CHANGELOG.
- Login, role or profile change: AUTH.md, DATA-MODEL, TESTING (auth tests), DECISIONS, CHANGELOG.
- Database change: DATA-MODEL, CHANGELOG (migration name), DECISIONS.
- Removed feature: CHANGELOG, PLAN scope, remove mentions, move its doc to archive/.
