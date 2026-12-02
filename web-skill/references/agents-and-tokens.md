# Sub-agents and token budget

Default: **0 agents.** Do the work yourself. Every agent re-reads context and costs tokens.

## Hard limits
- Maximum **3 agents** at once. Normal is 0, sometimes 2. Never more than 3, even for huge tasks (run in rounds instead).
- Use an agent only when ALL are true: the tasks are independent, each is big enough to be worth it, and they touch different files.
- Do NOT use agents for: bug fixes, single-file edits, reading a few files, anything one search or one command solves, anything that needs the result of another step.

## Before spawning, tell the user in 3 lines
1. Why agents are needed here.
2. How many (2 or 3) and what each one does.
3. Which files each one may touch (no overlap).

## How to assign work
| Agent | Gets | Must not |
|---|---|---|
| A | one module/folder + one clear task | touch files outside its list |
| B | another independent module | edit shared config without telling you |
| C (only if needed) | tests or review of A and B output | add features |

Each agent prompt contains: the goal in one sentence, exact files it may edit, the rules from AGENTS.md ("nothing extra, smallest diff, verify"), and the output format: **max 10 lines** (what changed, files, test result, anything not verified).

## After agents finish (you do this, not another agent)
1. Read their short reports, not their full work.
2. Check the diffs for scope creep: extra files, extra dependencies, renamed things. Revert anything not asked for.
3. Run the build/tests once for the whole change.
4. Update TASKS.md and CHANGELOG.md.

## Token saving rules (apply always, with or without agents)
- Search, then read only the needed line ranges. Do not re-read a file you already have unless it changed.
- Cut command output: `| tail -20`, `-x` for first failure, narrow test scope.
- Do not paste big files or logs back into the reply. Quote only the relevant lines.
- Keep notes in TASKS.md instead of re-explaining state every message.
- No repeating the question, no recap at the end, no options lists nobody asked for.
- One round of edits, then one verification. Avoid trial-and-error loops: think, then edit.
- Long chat getting heavy: summarize state into TASKS.md and suggest a fresh chat.
