# Backend / APIs

## Universal checks
- Input validation, auth/permission check on every protected route, correct status codes, consistent error shape.
- Async: missing `await`, unhandled rejections, race conditions, connection not closed.
- Config: env vars present, CORS origins, timeouts, pagination/limits.
- N+1 queries, missing indexes, unbounded loops, large payloads.
- Never log secrets or personal data.

## Per language quick hints
- **Node/Express**: error middleware, `await` in async handlers, body parser order, CORS before routes.
- **Python (FastAPI/Flask/Django)**: mutable default args, blocking calls in async code, migrations not applied, virtualenv/version mismatch, Django `DEBUG`/`ALLOWED_HOSTS`.
- **PHP/Laravel**: `.env` cache (`php artisan config:clear`), mass assignment, CSRF, storage link, file permissions.
- **Java/Spring**: bean wiring, null Optional, transaction boundaries, lazy loading exceptions.
- **Go**: ignored errors, goroutine leaks, nil maps/pointers, context cancel.
- **.NET**: DI registration, async deadlocks, nullable warnings.
- **Rust**: ownership/borrow errors (read the compiler hint fully), `unwrap` panics.

## Verify
Hit the endpoint (curl/Postman), check response + status + DB state, run related tests.
