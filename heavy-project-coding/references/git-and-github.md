# Git and GitHub: what to push, when, and which branch

Pushing sends work outside this machine and can deploy to production. Treat it as a user decision, not a routine step.

## Hard rules (never break)
1. **Never run `git push` unless the user's latest message says to push** (or approved a push for this task). Before pushing, show the exact command, the remote and the branch, and wait if the user did not name them.
2. **Never force-push** (`--force`, `-f`, `+branch`). Not even `--force-with-lease` without the user's explicit yes, and never on main, master or a shared branch.
3. **Never push straight to main or master** unless the change is tiny and safe (typo, copy, docs, one-line fix), the user is the only developer, and the user said so. Everything else goes through a branch.
4. **Never run these without a clear yes:** `git reset --hard`, `git clean -fd`, `git checkout .` or `git restore .` on changes you did not make, `git rebase` on a pushed branch, `git branch -D`, deleting a remote branch, `git push --delete`, history rewriting, `--no-verify`.
5. **Never push secrets or private data** (see the list below). A failed preflight (BLOCK) means no push.
6. Do not change git config (name, email, remote URL), add remotes, or change repo visibility without a yes. New repos are **private** by default.
7. Do not add `Co-authored-by` or AI mentions to commits unless the user asks.

## What to push
Source code, tests, `docs/` and README, `LICENSE`, `.gitignore`, `.env.example` (names only), database migrations (`supabase/migrations`), lockfiles (`package-lock.json`, `yarn.lock`, `poetry.lock`), config that has no secrets, small assets the app needs, `AGENTS.md` and `CLAUDE.md`.

## What NOT to push
| Never | Why |
|---|---|
| `.env`, `.env.*` (except `.env.example`), keys, `*.pem`, `serviceAccount*.json`, tokens | secrets leak, bots scan GitHub within minutes |
| Real student, parent, customer or staff data: exports, dumps, spreadsheets, photos | privacy law and trust. Use fake data in seeds and tests |
| `node_modules/`, `venv/`, `vendor/` | rebuilt from the lockfile |
| Build output and caches: `dist/`, `build/`, `.next/`, `coverage/` | generated. Exception: the host needs it (GitHub Pages) and the user decided |
| Logs, temp files, `.DS_Store`, `Thumbs.db`, personal IDE settings | noise |
| `*.sqlite`, `*.db`, `*.bak`, `*.dump`, backups, `.audit-backup/` | may hold real data |
| Archives (`.zip`, `.rar`, `.7z`) and large binaries over 5 MB | repo gets heavy. GitHub warns at 50 MB and blocks at 100 MB. Use Git LFS or external storage |
| Unfinished or broken code on main, commented-out code dumps, unrelated changes | keeps main deployable and the diff reviewable |
Create `.gitignore` at the start of the project from `assets/starter/gitignore.template`. If a file was already tracked, adding it to `.gitignore` is not enough: `git rm --cached <file>` (ask first).

## Before you commit
1. `git status`, then stage **by name** (`git add path/file`). No blind `git add .` or `-A` without reading `git status` and `git diff --staged`. Do not `git add -f` an ignored file without a yes.
2. One commit = one purpose. Unrelated changes go in separate commits.
3. Message format: `type: short summary`. Types: `feat`, `fix`, `docs`, `refactor`, `chore`, `security`, `style`, `test`, `perf`, `build`, `ci`. Imperative, lowercase start, 72 characters or less, no emoji, no vague text ("update files"). Optional scope: `fix(auth): block disabled users`. Add a body only to explain why.
4. `scripts/preflight.sh --staged` must pass (no BLOCK). Docs updated (CHANGELOG, TASKS).

## When to push
Push only when ALL are true:
1. The user asked or approved.
2. The task is finished and verified (tests, build or "not verified" stated), preflight passed, docs updated.
3. You are on the right branch (see below) and the remote is the right repo.
4. `git fetch` shows the branch is not behind. If it is behind, tell the user, do not force.

Good moments to **suggest** a push (one line, then wait): a verified slice is done, the end of a work session (to a branch, as a backup), before starting a risky change, before switching tasks. Do not suggest a push when tests fail, the build is broken, something is unverified or secrets were found.

**Push checklist:** `git status` clean for this task, `git diff --stat origin/<branch>..HEAD` matches what was asked, preflight passed, then `git push -u origin <branch>`. Report the branch, the commit hashes and the preview URL if the host makes one. Suggest a pull request if the change is on a branch.

## Branch decision table
| Situation | Branch |
|---|---|
| Typo, copy, docs, tiny safe one-line fix, user is the only developer and approved | main is allowed |
| Bug fix with logic or more than one file | `fix/<short-name>` |
| New feature | `feat/<short-name>` |
| Refactor, rename, moving folders | `refactor/<short-name>` |
| Database migration, RLS or security rules, auth, payments | branch always, preview and test before merge |
| New library or dependency upgrade | `chore/<short-name>` |
| Audit fixes | `audit-fixes` |
| Experiment, not sure it will stay | `exp/<short-name>` (may be thrown away) |
| Several people or agents work at the same time | one branch each |
| Production is broken | `hotfix/<short-name>` from main, small, reviewed fast |
**Hosting check:** if the repo is connected to Vercel, Netlify or similar, a push to main is a production deploy, and every other branch gets a preview URL. Anything beyond a tiny safe change goes to a branch first.

**Suggest a branch in one line, then wait:** "Suggest branch `feat/student-profile`: new feature touching auth tables, and main deploys to production. OK to create it?" Create it only after a yes (or if the user already said to use branches). Check `git branch --show-current` before every task.

## Branch hygiene
- Start from an up-to-date main: `git switch main`, `git pull`, `git switch -c <name>`. Local changes in the way? Tell the user first.
- Names: lowercase kebab-case, type prefix. One branch per task. Short-lived (days, not weeks).
- Keep it current: merge or rebase from main before the pull request if main moved. Never rebase a branch someone else uses.
- Merge through a pull request, even if you work alone (you get a diff review and a preview deploy). Squash merge is fine for tidy history. Delete the branch after merging (ask first for remote branches).
- Pull request text: what changed, why, how it was tested, screenshots for UI, docs updated, risks. Create the PR only when the user asks.
- Team projects: suggest protecting main on GitHub (require pull request, require checks, no force push). Suggest secret scanning and push protection if available. Suggest only, do not set up unasked.

## New repository
Private by default. First commit has README, LICENSE (ask the owner and the license), `.gitignore`, `docs/`, `.env.example`. Message: `chore: initial project setup`. Install the hooks: `bash scripts/install-hooks.sh`.
**Before making a repo public:** scan the whole history for secrets and personal data (a deleted file is still in history), check images and fonts have clear licenses, add README and LICENSE, confirm with the user.

## If a secret was pushed
1. Tell the user at once. Treat the secret as stolen.
2. The user **rotates** it (new key, revoke the old). This is the real fix.
3. Remove it from the code and use env variables.
4. Cleaning history (`git filter-repo` or BFG) and a force push is the user's decision, with a backup of the repo first. Collaborators must re-clone.
5. Record it in docs/DECISIONS.md or KNOWN-ISSUES.md, without the secret value.

## Hooks that enforce this (any AI tool)
`bash scripts/install-hooks.sh` installs: **pre-commit** (preflight on staged files), **commit-msg** (format, no emoji, 72 characters), **pre-push** (blocks force push, branch deletion, direct push to main, sensitive files inside pushed commits). Skip on purpose only with `--no-verify`. A tiny approved change straight to main: `ALLOW_MAIN_PUSH=1 git push`. Hooks live in `.git/hooks` and are not pushed: each clone installs them again.
