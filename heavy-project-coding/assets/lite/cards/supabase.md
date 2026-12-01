# Card: Supabase and SQL
1. Read the existing SQL first: supabase/migrations, schema files, policies, functions. No SQL in the repo? Read the live schema or ask the user. Never assume a table or column.
2. Write 3 to 5 lines: what exists, what will change.
3. Change the database only with a NEW migration file. Never edit an old one.
4. Test locally (supabase start, db reset). Never run SQL on production without the user's yes.
5. drop, truncate or delete data: ask first and confirm a backup.
6. Every new table: enable row level security and write policies in the SAME migration.
7. Policies per operation, `to authenticated`, `with check` on insert and update, never `using (true)` on user data.
8. Money is numeric or integer paise, never float. Roles never from user_metadata.
9. Service-role key only on a server, never in client code. Handle every `error`.
10. End with: migration file name, "not applied to production", how to apply. Update DATA-MODEL and CHANGELOG. Run preflight.
