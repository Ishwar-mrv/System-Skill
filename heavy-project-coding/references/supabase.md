# Supabase and SQL: read the SQL first

Rule: before adding or changing any backend feature in a Supabase project, read the existing SQL. Never assume a table, column, policy or function exists. Never guess a type.

Key names, defaults and dashboard features change over time. Check the current Supabase docs for the exact feature before relying on memory (for example API key names, what the Data API exposes by default).

## Step 1: find the SQL source of truth
1. In the repo: `supabase/migrations/*.sql`, `supabase/schema*.sql`, `supabase/schemas/`, `supabase/seed.sql`, `supabase/config.toml`, `supabase/functions/` (edge functions).
2. Quick look: `rg -n "create table|alter table|create policy|create function|create trigger|create view|create index" supabase/`
3. No SQL in the repo: read the live schema. Use a Supabase MCP server or skill if available (list tables, read-only SQL). Otherwise ask the user for a schema export (`supabase db dump --schema public`). Mark anything you could not read as "not checked".
4. Dashboard changes not in migrations mean drift. Tell the user, and capture the diff in a migration (`supabase db diff`) before building on top.

## Step 2: read what the feature touches (only the relevant part)
Tables and columns with types, NOT NULL, defaults, primary and foreign keys, constraints, indexes, enums, views, functions (RPC), triggers, RLS policies per operation, grants, storage buckets and their policies, realtime publication, extensions, cron jobs.
Then state in 3 to 5 lines: what exists, what the feature needs, what will change. Reuse existing tables and naming. Do not create new tables or columns that were not asked for.

## Step 3: change the database only through migrations
- New timestamped file in `supabase/migrations/` (`supabase migration new short_name`). Never edit a migration that was already applied. Never change production by hand without a migration file.
- Small migrations, one purpose each. Use `if not exists` where it makes sense.
- Destructive SQL (drop table or column, truncate, delete without where, type change that loses data) needs the user's yes first. Prefer two steps: stop using it, then remove it later. Confirm a backup exists before a risky production migration.
- Test on local or a branch database first: `supabase start`, `supabase db reset` (local only, never against production). Never run SQL on production without the user's yes.
- Say clearly at the end: "migration written, not applied to production", with the file name and how to apply it.

## New table checklist (all in the same migration)
- Primary key (uuid default `gen_random_uuid()` or identity), `created_at timestamptz not null default now()`, `updated_at` with a trigger if needed.
- NOT NULL where the value is required, foreign keys with a deliberate `on delete` choice, check constraints for allowed values.
- Types: `timestamptz` (not `timestamp`), `text` (not `varchar(n)` without a reason), `numeric(12,2)` or integer paise for money (never float), boolean for flags.
- Indexes on foreign keys and on columns used in filters and sorts.
- `alter table ... enable row level security;` in the SAME migration, then policies. A table without RLS that the API can reach is open to everyone.
- Naming: snake_case, plural table names, same style as the existing tables.

## RLS policies
- One policy per operation (select, insert, update, delete) and per role. `to authenticated` (or the exact role), never an unnamed default.
- `using` decides which rows can be seen or changed. `with check` decides which rows can be written. Insert and update need `with check`.
- Own-row pattern, wrapped for speed: `(select auth.uid()) = user_id`.
- No `using (true)` or `with check (true)` on tables with user data. Public read of truly public data (for example published courses) is the only normal use.
- Roles (admin, teacher, student): use a membership or roles table, or app_metadata claims. **Never `user_metadata`**: users can edit it.
- Views: create with `security_invoker = true`, otherwise they run with the owner's rights and bypass RLS.
- Functions: default `security invoker`. If `security definer` is needed, set `search_path = ''`, schema-qualify names, and revoke execute from roles that should not call it.
- Storage: buckets private by default, with policies on `storage.objects`. Public bucket only for assets that are meant to be public.
- Test every policy as each role: anonymous, user A, user B (B must not see A's rows), admin. Use `supabase test db` (pgTAP) or `set local role` with test claims. After DDL, run the Supabase advisors (security and performance) if available and fix what they flag in your change.

## Client and server code
- Browser and mobile code gets only the public key (anon or publishable, check current name). The service-role or secret key lives only on a server or in edge function secrets (`supabase secrets set`). Never in `NEXT_PUBLIC_`-style variables.
- Handle `error` from every call. Select only needed columns, filter, and paginate (`.range`). No `select('*')` on big tables.
- Several dependent writes must be atomic: use a Postgres function (RPC) so they run in one transaction. Do not chain client calls.
- Server side: verify the user with `getUser()` or `getClaims()` (check current docs). Do not trust `getSession()` data on the server.
- Edge functions: verify the JWT, set CORS, read secrets from env, validate input.
- Realtime: enable only for tables that need it, unsubscribe on cleanup.
- Regenerate types after a schema change if the project uses them: `supabase gen types typescript --local`.

## Finish checklist
1. SQL read first, and the summary of what exists was stated.
2. Change is in a migration file, tested locally, not applied to production without a yes.
3. New tables have RLS and policies in the same migration, tested per role.
4. No service-role key in client code. No money in float. No `user_metadata` for permissions.
5. Types regenerated, DATA-MODEL.md, DECISIONS.md and CHANGELOG.md updated if the project keeps them.
6. Seed and test data are fake. No real student or parent data in SQL files.
