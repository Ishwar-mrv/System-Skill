# Card: fix a bug
1. Get the exact error text, the file, the steps and expected vs actual. Missing? Search the code first. Ask only if blocked.
2. Search the error text or function name. Open only those files.
3. Write 2 lines: what happens and why (root cause).
4. Edit the smallest part. Do not rewrite files, rename things or reformat.
5. Run the narrowest test, or trace the path. Check one nearby feature still works.
6. Two fixes failed? STOP. Trace again from the entry point and add temporary logs. Remove them after.
7. Update docs/CHANGELOG.md (Fixed) and docs/KNOWN-ISSUES.md. Run preflight.
Report: Cause, Fix, Files, Checked, Not verified.
