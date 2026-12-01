# Auth

## Login methods
- {{email + password, phone OTP, Google, invite link}}

## Roles
| Role | Who | How assigned |
|---|---|---|
| {{role}} | {{who}} | {{server only, invite, admin}} |

## Permission matrix
| Resource and action | anonymous | {{role 1}} | {{role 2}} | admin |
|---|---|---|---|---|
| {{view own profile}} | no | yes | yes | yes |

## Flows
{{signup or invite, verify, login, logout, reset, change email, change password, deactivate}}

## Session policy
Idle timeout {{minutes}}, absolute timeout {{hours}}, token storage {{cookie or other}}.

## Enforcement points
- UI guards: {{files}}
- API or middleware: {{files}}
- Database rules or RLS: {{files}}

## Test results
- [ ] {{test from the auth test matrix}}
