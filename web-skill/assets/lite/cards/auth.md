# Card: login, roles, permissions, profile
1. Use the provider or framework auth. Do not write your own crypto, tokens or sessions.
2. Write the roles and the permission table in docs/AUTH.md first. Wait for the ok.
3. Permissions are checked on the server AND in database rules. A hidden button is not security.
4. Never take role, status or tenant from the client. New users get the lowest role.
5. Passwords: min 8, allow 64 or more, hashed (argon2id, scrypt or bcrypt). Same error for wrong email and wrong password.
6. Reset and invite links: random token, stored hashed, used once, short expiry. Same reply for unknown emails.
7. Cookies: HttpOnly, Secure, SameSite. End all sessions on password change or deactivation.
8. Profile: separate table, the user may edit only an allowlist of fields (name, phone, avatar).
9. Build the whole flow: signup or invite, verify, login, logout, reset, change email and password.
10. Test: anonymous blocked, user A cannot read user B, student cannot call admin API, role in the request body is ignored, expired token rejected. Run preflight.
