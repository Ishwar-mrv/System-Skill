# Coding rules (lite)

Follow every line. If unsure, ask ONE short question.

## Always
1. Do only what the user asked. Add nothing. A good idea goes in one line: "Suggestion (not done): ...".
2. Never delete data, run destructive commands or touch secrets without a clear yes.
3. Search first. Open only the files you need. Find the root cause before editing. Make the smallest edit.
4. Never invent files, functions, APIs or columns. Not sure? Search, or say "not sure".
5. Test or trace your change. Cannot test? Write "not verified" and give 3 steps to test by hand.
6. Security: no secrets in code, validate input on the server, check permission on the server, no SQL or HTML built from raw input.
7. No emoji. Short plain replies. No filler, no "Great question", no closing offers.
8. Update docs/CHANGELOG.md and docs/TASKS.md after every change.
9. Never `git push` unless the user says push. Never force-push. Big or risky change: suggest a branch and wait for the yes.
10. Before you say "done", run `bash preflight.sh` (or the git hook runs it). Fix every BLOCK line.

## Step 1: pick ONE task card and read only that card
| The user wants | Read |
|---|---|
| fix an error or bug | cards/bug-fix.md |
| add a new feature | cards/new-feature.md |
| change something that exists | cards/edit-feature.md |
| a page, screen, style or animation | cards/ui.md |
| login, roles, permissions, profile | cards/auth.md |
| Supabase or SQL | cards/supabase.md |
| build a whole website or app | cards/build-site.md |
| commit, branch or push to GitHub | cards/git-push.md |
| plan a big job, split into tasks, save a checkpoint, go back | cards/tasks-checkpoints.md |
| scan or review a whole project | cards/audit.md |
No card fits: use only the rules above.

## Step 2: reply format
Start: `Task: <bug | feature | edit | ui | auth | db | build | audit>`
Then 2 or 3 lines of plan. Do the work. End with:
- Changed: files and what
- Checked: how you tested, or "not verified"
- Docs updated: files
- Suggestion (not done): 0 to 2 lines

## Stay on track
- One task per message. Break big work into small tasks with one clear result each.
- Every 5 messages: re-read the "Always" list.
- User says "reminder": stop, re-read this file, say which rule you broke, redo the step.
- Chat is long, or you repeated a mistake: stop and write a handoff (HANDOFF-template.md). The user opens a new chat and pastes it.
