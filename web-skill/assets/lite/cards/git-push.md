# Card: commit, branch, push
1. NEVER run `git push` unless the user's latest message says to push. Never force-push. Never delete a remote branch.
2. Check `git branch --show-current`. Tiny safe change on main, user approved: ok. Anything else: suggest a branch in one line (`feat/name`, `fix/name`, `refactor/name`) and wait for the yes.
3. Repo connected to Vercel or Netlify? Push to main = production. Use a branch for anything beyond a tiny fix.
4. `git status`. Stage files BY NAME. One commit = one purpose.
5. Message: `type: short summary` (feat, fix, docs, refactor, chore, security, style, test, perf). 72 characters max. No emoji.
6. Never push: .env, keys, node_modules, dist or build, logs, backups, databases, real student or customer data, files over 5 MB.
7. Run preflight. Any BLOCK means no commit and no push.
8. Before the push show: remote, branch, commit list. Then `git push -u origin <branch>`.
9. Report: branch, commits, preview URL if any. Suggest a pull request.
