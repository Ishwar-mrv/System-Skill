# Audit mode: scan a built project, find issues, fix them

Use when the user says: audit, scan the project, project check karo, issues dhoondo, review the whole project, make it production ready. The audit request is the user's permission to fix what the audit finds. It is not permission to add features or redesign.

## Phase A: fast scan (read-only, cheap)
1. Run `bash scripts/quick-scan.sh <project path>`. It prints a compact lead list: overview, secrets (file:line only), risky patterns, code quality, UI checks. No bash (plain Windows)? Do the same with `rg` or `grep` using the patterns in the script.
2. Run the project's own checks once, with trimmed output: build, lint, tests, `npm audit` or `pip-audit` (if available). Failing build or tests is issue number one.
3. Look for a plan and docs. Read PLAN.md or README for what the project is supposed to do.
4. Read only the critical paths: login and permissions, writes to the database, fees or payments, database rules (`firestore.rules`, RLS policies), main entry file. About 5 to 10 files. Search before opening, read line ranges.
5. Supabase project: section 6 of the scan lists tables without RLS, open policies, risky functions and views. Read the policies of the tables that hold user data (see `supabase.md`).
6. Treat scan hits as leads. Open the code and confirm each one before listing it as an issue.

## Phase B: report (before any edit)
List confirmed issues, highest risk first. Maximum 15 rows, count the rest. Columns:

| ID | Severity | Type | Where (file:line) | What is wrong | Fix (smallest) |

- Severity: **Critical** (secret leaked, open database, auth bypass, data loss), **High** (main flow broken, serious security hole), **Medium** (bug in a side flow, weak validation, missing states), **Low** (quality, docs, polish).
- Type: Bug, Security, UX, Performance, Quality, Docs.
- Add two short lists: "Could not check" (needed tools or access were missing) and "Needs your decision" (see Phase C).
- Plain words. No scare language. No issue without evidence (file and line).

## Phase C: what is fixed directly and what needs a yes
**Fix directly** (small, local, one correct answer): bugs, validation gaps, injection risks, missing await, empty catches that hide errors, missing loading/empty/error states, emoji in UI, broken links, console debug leftovers, missing alt text, wrong status codes, docs that are wrong.

**Ask first, in ONE batch** (list them, user answers once):
- database schema or data changes, migrations, deleting data or files
- changing security rules on a live app (a wrong rule can lock out every user: test with the emulator or rules tests first)
- dependency major upgrades or adding/removing packages
- visible behavior changes, redesigns, renamed routes or fields
- anything with two valid approaches where the choice matters
- rotating secrets (the user must do it, you cannot)

Leaked secret: report first, tell the user to rotate it, then remove it from code and add it to env variables. Deleting alone does not fix it.

## Phase D: fix in this order
1. Critical, then High (broken main flows, security holes)
2. Medium bugs and security
3. UX states and accessibility
4. Performance (measure first, fix the biggest cost only)
5. Quality and docs

Rules while fixing:
- Work on a branch `audit-fixes`. No git: copy the files you will change to `.audit-backup/` first.
- One issue = one small change = verify = one commit (or one CHANGELOG line). Do not mix refactors into fixes.
- Strict scope: fix only the issues in the report. Anything new you notice goes to the report as a new row, not into the diff.
- After each fix run the narrowest check that proves it. After the last fix run build and tests once.
- Two failed attempts on one issue: stop, mark it "not fixed", explain why, move on.

## Phase E: close out
1. Re-run `quick-scan.sh` and the project checks. Compare with Phase A.
2. Update docs: TASKS.md (remaining items), CHANGELOG.md (what was fixed), KNOWN-ISSUES.md (not fixed and why). Create them only if the project size calls for it.
3. Final report, short:
   - Fixed: ID list with one line each
   - Not fixed: ID, reason, what you need from the user
   - Verified how: commands and results
   - Not verified: anything you could not run
   - Next suggested step (one line)

## Token and speed
Default 0 agents. A very large repo (hundreds of files) may use 2 read-only agents, one for security and one for bugs and quality, each reporting in 10 lines. You do the fixing yourself so edits stay consistent.
