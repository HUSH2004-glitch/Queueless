# Testing

## How
pytest against a REAL PostgreSQL database named `queueless_test` (guard in conftest refuses names not ending `_test`). Schema is built by running the Alembic migrations, so migrations are tested. Each test runs in a transaction that is rolled back.

## Windows run
```powershell
cd backend; .venv\Scripts\Activate.ps1
$env:TEST_DATABASE_URL="postgresql+psycopg://postgres:PASSWORD@localhost:5432/queueless_test"
python -m pytest -q
```
## Auth test coverage
`tests/features/auth/test_auth.py` covers normalized registration, duplicate and
invalid credentials, Argon2 hash storage, restricted self-registration roles,
bearer-token failures, inactive accounts, and profile language updates. These
tests use the real PostgreSQL test database described above.

`tests/features/businesses/test_businesses.py` covers business creation with a
closed queue, one-business-per-owner enforcement, role and ownership checks,
404/403 behavior, duration validation, public name/category/location search,
queue status, inactive-business filtering, and hidden deactivated services.

Queue tests cover every pair in the ticket transition matrix, queue lifecycle,
join/cancel/walk-in/call-next/serve/complete/no-show/close behavior, owner and
customer access, event/version changes, derived positions, and dashboard data.
The concurrency test commits its setup rows because worker threads use separate
PostgreSQL connections and cannot see the ordinary test fixture's uncommitted
outer transaction. It removes only the rows it created in a `finally` cleanup.

## Results log (only what was actually executed)
| Date | Scope | Result | Where run |
|---|---|---|---|
| 2026-12-05 | Phase 1–2: health, model constraints, migration up/down/up | 14 passed | Linux sandbox, PostgreSQL via embedded server |
| 2026-12-05 | Auth + existing backend tests (registration, login, JWT, roles, profile, encoded Alembic URL regression) | 31 passed, 1 existing deprecation warning | Windows workspace, local PostgreSQL `queueless_test` |
| 2026-12-06 | Full backend suite including business and service API tests | 40 passed, 1 existing deprecation warning | Windows workspace, local PostgreSQL `queueless_test` |
| 2026-12-06 | Full backend suite including all queue state, API, and 50-thread concurrency tests | 105 passed, 1 existing deprecation warning | Windows workspace, local PostgreSQL `queueless_test` |
| 2026-12-05 | Manual: uvicorn start, GET /health, GET /docs | health OK, docs 200 | Linux sandbox |

## Planned
WebSocket tests · ETA unit tests with hand-calculated data · Flutter
widget/navigation tests · manual phone test script.
