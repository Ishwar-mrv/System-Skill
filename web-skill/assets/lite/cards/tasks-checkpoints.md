# Card: plan a big job, split into tasks, checkpoint, go back
1. Write the plan first and wait for the user's ok. No code before that.
2. Split into small tasks. Put each in docs/TASKS.md with: why, done when, out of scope, needs, test.
3. One task per branch. Do tasks one after the other. Parallel only if they touch different files, max 2 at first, never more than 3.
4. Finish a task: test it, read your own diff, check "done when", run preflight. Then ask the user to review before merging.
5. After a verified task run `bash checkpoint.sh create "name"`. Write the name in docs/TASKS.md (Last checkpoint).
6. Going back: run `bash checkpoint.sh rollback-plan name`. Tell the user what will be lost. Code rollback does NOT undo the database.
7. Use a new branch from the checkpoint, or `git revert`. `git reset --hard` only with a clear yes, after `git branch backup/name`.
8. Never touch the production database. Work on the dev or local one.
