# Authentication, authorization and profiles

Goal: a complete, safe login and permission system. Security work is never "extra": when the user asks for login, roles or profiles, build the whole set below, not a demo.

## Principles
1. Use a trusted provider or the framework's own auth (Supabase Auth, Firebase Auth, Auth.js, Clerk, Django auth, Laravel). Do not write your own crypto, token format or session store unless the user insists.
2. Authentication proves who you are. Authorization decides what you may do. Both are enforced on the **server or in database rules**. Hiding a button or a page is only UX.
3. Deny by default. Least privilege. A new user gets the lowest role.
4. Roles and permissions are never taken from the client (no `role` in a signup or profile request body).
5. One place for permission checks (middleware, policy functions, RLS), not scattered if-statements.

## Decide first (write it in docs/AUTH.md and PLAN.md, get the ok)
Login methods (email+password, phone OTP, Google, invite link). Roles (for an institute: admin, teacher, student, parent). Who can sign up on their own and who is created or invited by an admin. Scope of data per role (own records, own batch, everything). Which data is sensitive (marks, fees, phone numbers, children's data). Optional features wanted (MFA, social login, device list).

## Feature set
**Required:** sign up or invite, email verification (or OTP), login, logout, forgot and reset password, change password, session handling, route guards, API guards, database rules, roles, profile view and edit, deactivate user (admin).
**Optional, only if asked:** MFA, Google or other OAuth, phone OTP, "remember me", device or session list, audit log, account deletion and data export, impersonation (avoid).

## Authentication rules
- **Passwords:** minimum 8 characters (prefer 10 or more), allow at least 64, accept spaces and any characters, no silly composition rules, no forced periodic change. Block very common or breached passwords when the provider supports it. Hash with argon2id, scrypt or bcrypt. Never store, log or email a password.
- **Signup:** validate email format and password server-side. Same response for an existing email ("check your email") so accounts cannot be guessed. Default role is the lowest one. Email must be verified before access to anything sensitive.
- **Invite flow (staff, students):** admin creates the account, user gets a one-time link with a random token (at least 32 bytes), sets own password, link expires (24 to 72 hours) and works once.
- **Login:** generic error ("email or password is wrong"). No hint whether the email exists. Same response time where possible. Block disabled users. Rate limit by IP and by account, use growing delays instead of permanent lockout (permanent lockout lets attackers lock out real users).
- **Sessions:** prefer HttpOnly, Secure, SameSite=Lax cookies. New session ID on login. Idle timeout and absolute timeout (for example 30 minutes idle for admin, longer for students). Invalidate all sessions on password change and on deactivation. Logout must end the session on the server.
- **Tokens (JWT):** short-lived access token (5 to 15 minutes) plus rotating refresh token. Verify signature, expiry, issuer and audience on the server. If the client library keeps tokens in localStorage, any XSS steals them: no `innerHTML` with user data, set a Content-Security-Policy.
- **Reset password:** random single-use token (32+ bytes), store only its hash, expires in 15 to 60 minutes, same response whether the email exists, end all sessions after reset, notify the user by email.
- **Change email:** needs the current password (re-authentication), a confirmation link to the NEW address, and a notice to the OLD address. **Change password:** needs the current password.
- **Sensitive actions** (change email or password, delete account, change role, payments): ask for re-authentication if the session is not fresh.
- **MFA:** TOTP or passkeys, recommended for admin accounts. Recovery codes stored hashed. Never SMS-only for admin.
- **OAuth (Google etc.):** authorization code flow with PKCE, `state` checked, exact redirect URI allowlist. Link to an existing account only if the provider says the email is verified, otherwise account takeover is possible.
- **Phone OTP:** 6 digits, expires in 5 to 10 minutes, maximum 3 to 5 attempts, resend limit and cooldown, rate limit per number and per IP, single use. SMS costs money, so protect the endpoint from abuse.
- **First admin:** created by a seed script, CLI or the provider console, never by an open signup form. No default or shared passwords in code.
- **Secrets:** provider keys and JWT secrets only in env variables on the server. See `security.md`.

## Authorization rules
- **Model:** simple apps: one role per user stored in a table only the server can write. Bigger apps: roles table + user_roles + optional permissions. Keep a permission matrix (role x resource x action) in docs/AUTH.md and implement it as code or policies, not from memory.
- **Three layers, all required:** (1) UI guard for UX, (2) API or middleware check on every request, (3) database rules or RLS as the last wall. If only layer 1 exists, there is no authorization.
- **Ownership:** every read or write of a record checks that it belongs to the user or to a scope the role may see (own children, own batch, own institute). Never trust an ID from the URL or body. This stops IDOR.
- **Mass assignment:** accept only an allowlist of fields from the client. `role`, `status`, `is_admin`, `institute_id`, `email_verified` are never client-writable.
- **Multi-tenant** (several institutes or batches): every table has a tenant or batch column, every query and policy filters by it.
- **Admin actions:** role changes, deactivation, deletes and data exports need the admin check, a confirmation, and an audit log entry (who, what, when, target, no secrets and no full personal data).
- **Service keys and background jobs** run with their own minimal permissions. Service-role keys never reach the client.
- **Role changes** take effect at once: refresh or revoke the session or token.
- **Responses:** return 401 for not logged in and 403 for not allowed. Do not leak details in errors.

## Profile system rules
- **Data model:** a separate `profiles` (or `users`) table in a 1:1 link with the auth user id. Auth data (email, password hash, provider ids) stays in the auth system. Profile row is created automatically at signup by a trusted trigger or server function.
- **User-editable fields only** (allowlist): full name, display name, phone, avatar, language, bio or class and similar. **Not user-editable:** role, status, email verified, tenant, created_at, fee or marks data.
- **Names:** one `full_name` plus optional `display_name`. Do not force first and last name, do not reject Hindi or other scripts, do not limit to ASCII. Trim spaces, limit length (for example 100).
- **Validation on the server:** types, lengths, phone format (E.164 or the local rule), allowed languages. Escape on output.
- **Avatar:** limit size (for example 2 MB), check type by content (JPEG, PNG, WebP), resize and compress, strip EXIF (location data), random file name, store under the user's id folder in a private bucket and serve with signed URLs, or in a public bucket only if avatars are meant to be public. Default avatar with initials, not emoji.
- **Privacy:** decide who sees which field (self, staff, same batch, public). Default is private. Public profile pages show the minimum. Do not put phone, email, address or marks in public URLs, logs or analytics.
- **Children's data:** students under 18 are minors. Collect the minimum, restrict access to staff and linked guardians, and check the current local law on consent (for example India's DPDP Act). A parent-student link is its own table, created by an admin or a verified flow.
- **Account states:** active, invited, disabled, deleted. Disabled users cannot log in and their sessions end. Deletion: confirm with password, remove or anonymize personal data, keep only what the law or accounts require, offer data export if asked.
- **Email and phone changes** follow the verification rules above.
- **No gamified clutter:** a profile completeness bar only if the user asked for it.

## UX for auth and profile screens
- Screens: login, signup or accept-invite, verify email, forgot password, reset password, profile view, profile edit, change password, sessions (optional).
- Labels above fields, right `type` and `autocomplete` (`username`, `email`, `current-password`, `new-password`, `one-time-code`, `tel`, `name`), show-password toggle, password rules shown before the user types, paste allowed (password managers).
- Errors next to the field, specific for formats ("password needs at least 8 characters"), generic for credentials.
- Loading state on submit, no double submit, focus moves to the first error.
- Success messages are short. After login go back to the page the user wanted (validate the return URL, same site only, to avoid open redirects).
- Profile edit: show current values, save button disabled until something changed, warn about unsaved changes, image crop for avatar, clear success or error state.
- Mobile first, 44px targets, works with keyboard and screen readers. No emoji, real icons only.

## Stack notes
**Supabase** (example, adapt and test locally, check current Supabase docs for exact defaults and key names):
```sql
create type public.app_role as enum ('admin', 'teacher', 'student', 'parent');

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null default '' check (char_length(full_name) <= 100),
  display_name text check (char_length(display_name) <= 50),
  phone text check (phone ~ '^\+?[0-9]{10,15}$'),
  avatar_path text,
  status text not null default 'active' check (status in ('active', 'disabled')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.profiles enable row level security;

create table public.user_roles (
  user_id uuid not null references auth.users (id) on delete cascade,
  role public.app_role not null,
  primary key (user_id, role)
);
alter table public.user_roles enable row level security;
-- no client write policies on user_roles: roles are written only by the server or an admin function

create function public.has_role(_role public.app_role)
returns boolean language sql stable security definer set search_path = ''
as $$ select exists (select 1 from public.user_roles where user_id = (select auth.uid()) and role = _role) $$;
revoke execute on function public.has_role(public.app_role) from public, anon;
grant execute on function public.has_role(public.app_role) to authenticated;

create policy "read own profile" on public.profiles for select to authenticated
  using ((select auth.uid()) = id);
create policy "admin reads profiles" on public.profiles for select to authenticated
  using (public.has_role('admin'));
create policy "update own profile" on public.profiles for update to authenticated
  using ((select auth.uid()) = id) with check ((select auth.uid()) = id);

-- RLS is per row, not per column: limit the columns a user may change
revoke update on public.profiles from authenticated;
grant update (full_name, display_name, phone, avatar_path) on public.profiles to authenticated;

create function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, full_name)
    values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', ''));
  insert into public.user_roles (user_id, role) values (new.id, 'student'); -- lowest role, never from client data
  return new;
end $$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();
```
Put roles in `user_roles` or `app_metadata`, never `user_metadata`. Server checks use `getUser()` or `getClaims()`.

**Firebase** (example):
```
match /users/{uid} {
  allow read: if request.auth != null && (request.auth.uid == uid || request.auth.token.role == 'admin');
  allow create, delete: if false;   // created by a trusted function at signup
  allow update: if request.auth != null && request.auth.uid == uid
    && request.resource.data.diff(resource.data).affectedKeys().hasOnly(['fullName', 'phone', 'photoPath']);
}
```
Set roles as custom claims with the Admin SDK on a server only. The user must refresh the token after a role change. Never `allow read, write: if true`.

**Custom backend (Node, PHP, Django, etc.):** use the framework's auth and session middleware, a `requireAuth` and a `requireRole` or policy function on every route, parameterized queries, a rate limiter on login and reset routes, and CSRF protection when using cookies.

## Test matrix (all must pass before "done")
1. Anonymous user cannot open any protected page or API route.
2. User A cannot read or change user B's profile or records, even by changing the ID.
3. A student cannot call teacher or admin actions (direct API call, not only through the UI).
4. Sending `role: "admin"` in signup or profile update has no effect.
5. User cannot change `status`, role or email-verified fields.
6. Expired or tampered token is rejected. After logout the old token or cookie no longer works.
7. Reset link works once, expires, and the old password stops working.
8. Same message for existing and unknown emails on signup, login and reset.
9. Rate limit blocks repeated login and OTP attempts.
10. Disabled user cannot log in and an existing session ends.
11. Role change applies at once.
12. Avatar upload rejects wrong type and oversized files; stored file has no EXIF.
13. Database rules tested directly as anonymous, user A, user B and admin.
Write the result (pass or not verified) in docs/TESTING.md.

## Finish checklist
Permission matrix written in docs/AUTH.md and matches the code. Three enforcement layers exist. No client-controlled role or status. Sessions and tokens follow the rules above. All flows (signup or invite, verify, login, logout, reset, change email and password) work and have error states. Profile edit uses an allowlist. Test matrix done. No secrets in code or logs.
