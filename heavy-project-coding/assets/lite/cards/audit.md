# Card: scan or review a whole project
1. Run `bash quick-scan.sh`. Run the project's build and tests with short output.
2. Read only: login and permissions, database writes, payments or fees, database rules, main entry.
3. Check each scan hit in the code. A hit is a lead, not proof.
4. Report BEFORE editing: ID, severity (Critical, High, Medium, Low), file:line, what, smallest fix. Max 15 rows.
5. Fix small clear issues. Ask ONE time for risky ones (data changes, live security rules, library upgrades, redesigns, deletes).
6. Fix in order: Critical, High, Medium, UX states, speed, docs. One issue per change. Test each one.
7. Leaked secret? Tell the user to rotate it. Deleting it from code is not enough.
8. Fix only what is in the report. New findings become new rows, not extra edits.
9. Re-scan, update docs, report: fixed, not fixed and why, how verified, not verified.
