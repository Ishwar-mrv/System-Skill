# Data, cloud, deploy

## Firebase
- Auth state timing (`onAuthStateChanged`), unsubscribe listeners, correct collection/doc path, security rules vs client query, composite index errors (follow the console link), batched writes, no admin keys in client.
## Supabase / Postgres / SQL
- Read the SQL first for any backend feature. Full rules: `supabase.md`.
- RLS policies (rows invisible = policy issue), parameterized queries, indexes, transactions, migration order, timezone handling.
## MongoDB
- Schema drift, missing indexes, ObjectId vs string compare, unbounded `find`.
## Vercel / Netlify / static hosting
- Env vars set in dashboard for the right environment, build command + output dir, case-sensitive filenames (works local, fails live), serverless timeout, rewrites/redirects, redeploy after env change.
## Docker
- Port mapping, volume paths, env file, build cache, container vs host `localhost`.
## CI/CD
- Read the failing job log from the first error, not the last line. Check Node/Python version in CI, missing secrets, lockfile mismatch.
## Git safety
- Work on a branch, small commits, never force-push shared branches, never commit secrets.
