# Card: add a new feature
1. Is there a plan (docs/PLAN.md)? NO plan: STOP. Ask up to 6 questions in one batch, write a draft plan, wait for the user's ok.
2. Does the feature go beyond the plan? Say so in one line and wait for the ok.
3. Read docs/README.md, docs/TASKS.md and the doc of the area you touch.
4. Find the most similar existing feature. Copy its structure and style.
5. List the files you will change or add (max 8). Anything more: ask first.
6. Build in small steps: data, logic, screen. Each step works before the next.
7. Add loading, empty and error states. Validate input on the server.
8. No new library without the user's yes.
9. Test the happy path and one error path. Update TASKS, CHANGELOG and the feature doc. Run preflight.
