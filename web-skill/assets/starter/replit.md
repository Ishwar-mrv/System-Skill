# Project rules (replit.md)

Keep this file short. Replit Agent reads it from the project root. Fill the {{placeholders}}, delete what does not apply.

## Project
{{one line: what the app does and who uses it}}
Stack: {{frontend}}, {{backend}}, {{database}}. Languages: {{English, Hindi}}.
Current phase: {{what is being built now}}

## How to work
- Plan first. For a new feature or anything unclear, write a plan with: why, done when, out of scope, steps, how to test. Wait for my approval before building.
- Do only what I ask. Add nothing extra. An idea goes in one line: "Suggestion (not done): ...".
- Small tasks, one clear result each. Review before apply.
- Find the root cause before editing. Smallest change. Do not invent files, functions or columns: search first.
- Test the real user path. Cannot test? Say "not verified" and list the steps to test.
- Update docs/CHANGELOG.md and docs/TASKS.md after every change.

## Security
- Keys only in Secrets. Never in code or in chat.
- Check permissions on the server and in database rules. Never take role or status from the client.
- Work on the dev database only. Production data and schema changes only through reviewed migrations I apply.

## UI
- Use the tokens in docs/DESIGN.md. No emoji, real SVG icons from one set. One primary button per view.
- Every data view has loading, empty and error states. Check at 360px width.
- Fonts: max 2 families. Hindi text: lang="hi", line height 1.6 to 1.8, no letter-spacing.

## Replies
Short and plain. Start with the result. No filler, no emoji.
List what changed, how it was checked, and docs updated.

## Git
Never push unless I say push. Never force-push. Use a branch for big or risky work and ask me first.
Commit message: type: short summary (feat, fix, docs, refactor, chore, security).
