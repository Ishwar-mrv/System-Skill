# Debug playbook

1. **Read the error fully**: message, type, file:line, first frame in OUR code (skip library frames).
2. **Reproduce** with the smallest input. If you cannot reproduce, add logging at boundaries.
3. **Bisect**: where does the data stop being correct? (input -> parse -> logic -> store -> output). Halve the path until you find the exact step.
4. **Hypotheses**: list 2-3, say what evidence would prove each, check cheapest first.
5. **Check recent change**: `git log -p -S"name"`, `git diff`, `git bisect` for "it worked before".
6. **Environment diff** (works here, fails there): versions, env vars, case-sensitivity, timezone, permissions, cache.
7. **Fix the cause**, add a regression test if a test setup exists.
8. **Confirm**: original repro passes + related tests pass.

## Common culprits (check these early)
null/undefined, missing await, wrong type (string vs number), off-by-one, stale cache/state, wrong env var, wrong path/case, version mismatch, race condition, permission/auth, timezone/encoding, trailing slash/URL mistakes.

## Stop conditions
Two failed fixes -> stop, re-trace from entry point, question assumptions, simplify to a minimal repro.
