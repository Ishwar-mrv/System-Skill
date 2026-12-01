# Speed toolkit

## Find things fast
```bash
rg -n "error text or symbol" .            # fast search with line numbers (fallback: grep -rn)
rg -l "symbol" --glob "!node_modules"     # list files only
rg -n "function\s+name|def name|class Name" .
git ls-files | head -100                  # project files, ignores junk
tree -L 2 -I "node_modules|.git|dist"     # structure
```
## Understand history
```bash
git log --oneline -15
git log -p -S"symbol" -- path             # who changed this and why
git blame -L 40,80 path
git diff HEAD~1
```
## Run narrow checks
```bash
npm test -- name        pytest -k name -x        go test ./pkg -run Name
npx tsc --noEmit        npx eslint path          python -m py_compile file.py
curl -i http://localhost:3000/api/x
```
## Habits
- Search first, open second. Batch reads. Narrowest test first.
- Count before reading: `wc -l file`; for big files view only the needed line range.
- Use the compiler/linter as a free bug finder before running the app.
