# Lite pack: for small, fast or weak models and for long chats

Small models lose rules in a long file and forget them in a long chat. This pack fixes that in five ways.

## 1. Less to read
- `AGENTS-lite.md` is the only always-on file (about 40 lines).
- The model reads ONE task card from `cards/` (about 10 lines) and nothing else.
- Use the full skill or `AGENTS.md` only with strong models.

| Model | Use |
|---|---|
| Small or weak (local models, free tiers, mini versions) | AGENTS-lite.md + one card per task |
| Mid-size | AGENTS.md at the repo root |
| Strong | the full skill |

## 2. Rules the model cannot skip
`preflight.sh` checks the changed files and blocks secrets, sensitive files, open database rules. It warns about innerHTML, emoji, new dependencies, too many files, missing docs, SQL tables without RLS. It prints a 5-point reminder at the moment the model is about to say "done".
Install the git hooks once, in the project: `bash <path>/scripts/install-hooks.sh`. After that every commit runs the check, commit messages must look like `type: short summary`, and a push is blocked when it is a force push, a branch deletion, a direct push to main, or contains sensitive files. This works whatever AI tool made the change. `git commit --no-verify` skips it, so use it only on purpose.

## 3. Small tasks
One task per message, one clear result per task. Big work is split into a list in `docs/TASKS.md` and done one item at a time. Small models do much better with short steps.

## 4. New chat per task
Start a new chat for each task or feature. When a chat gets long (about 30 messages), or the model repeats a mistake, ask: "write a handoff". Paste the result (see `HANDOFF-template.md`) into a new chat with `AGENTS-lite.md`. The state lives in `docs/TASKS.md`, not in the chat.

## 5. Reminders at the right time
- Paste `REMINDER-short.md` every 5 to 10 messages, or when you see a sign of drift (full-file rewrite, no test, long reply, new library).
- Say "reminder" and the model must stop, re-read the rules, name the rule it broke and redo the step.
- Claude Code: use the hook in `examples/claude-code/` to add the reminder to every prompt automatically.

## Where to put AGENTS-lite.md
Copy it to `AGENTS.md`, `.cursorrules`, `.github/copilot-instructions.md`, the Custom Instructions of ChatGPT or a Gem, or paste it as the first message. Copy the `cards/` folder next to it, and the scripts `preflight.sh`, `quick-scan.sh`, `docs-check.sh` and `install-hooks.sh` into the project.

## Honest limits
These steps reduce mistakes, they do not remove them. Only the git hook is automatic. A very weak model can still ignore text, so always read the diff and run the app yourself.
