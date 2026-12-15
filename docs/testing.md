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
queue status, inactive-business filtering, hidden deactivated services, and
owner-only retrieval of owned businesses and inactive services.

Queue tests cover every pair in the ticket transition matrix, queue lifecycle,
join/cancel/walk-in/call-next/serve/complete/no-show/close behavior, owner and
customer access, event/version changes, derived positions, and dashboard data.
The concurrency test commits its setup rows because worker threads use separate
PostgreSQL connections and cannot see the ordinary test fixture's uncommitted
outer transaction. It removes only the rows it created in a `finally` cleanup.

`tests/features/realtime/test_realtime.py` covers two clients receiving the
same called event, invalid JWT rejection before WebSocket acceptance, isolation
between queue rooms, public-only event snapshots, and connection cleanup.

Prediction tests cover the pure EWMA/range formulas, cold-start fallback,
recent-record EWMA arithmetic, confidence thresholds, remaining serving time,
and ETA integration into ticket and queue-dashboard responses. Test durations
are simulated and identified as such in comments.

## Results log (only what was actually executed)
| Date | Scope | Result | Where run |
|---|---|---|---|
| 2026-12-05 | Phase 1–2: health, model constraints, migration up/down/up | 14 passed | Linux sandbox, PostgreSQL via embedded server |
| 2026-12-05 | Auth + existing backend tests (registration, login, JWT, roles, profile, encoded Alembic URL regression) | 31 passed, 1 existing deprecation warning | Windows workspace, local PostgreSQL `queueless_test` |
| 2026-12-06 | Full backend suite including business and service API tests | 40 passed, 1 existing deprecation warning | Windows workspace, local PostgreSQL `queueless_test` |
| 2026-12-06 | Full backend suite including all queue state, API, and 50-thread concurrency tests | 105 passed, 1 existing deprecation warning | Windows workspace, local PostgreSQL `queueless_test` |
| 2026-12-06 | Realtime WebSocket tests (multicast, invalid token, room isolation, disconnect cleanup) | 3 passed, 1 existing deprecation warning | Windows workspace, local PostgreSQL `queueless_test` |
| 2026-12-06 | Full backend suite including realtime WebSocket tests | 108 passed, 1 existing deprecation warning | Windows workspace, local PostgreSQL `queueless_test` |
| 2026-12-06 | Prediction unit/service/response tests and full backend suite | 123 passed, 1 existing deprecation warning | Windows workspace, local PostgreSQL `queueless_test` |
| 2026-12-06 | CORS origin policy/preflight plus health smoke | 7 passed, 1 existing deprecation warning | Windows workspace |
| 2026-12-06 | Flutter analysis and auth/language widget tests | `flutter analyze`: no issues; `flutter test`: 4 passed | Windows workspace |
| 2026-12-06 | Full backend suite after CORS middleware | 129 passed, 1 existing deprecation warning | Windows workspace, local PostgreSQL `queueless_test` |
| 2026-12-12 | P7 backend business response tests (`queue_id`) | blocked: 9 setup errors because PostgreSQL service was stopped; Windows denied service start | Windows workspace |
| 2026-12-12 | CORS policy tests | 6 passed, 1 existing deprecation warning | Windows workspace |
| 2026-12-12 | Flutter P7 analysis, widget tests, web build | `flutter analyze`: no issues; `flutter test`: 13 passed; web build succeeded | Windows workspace |
| 2026-12-12 | Flutter P8 owner profile/queue widget tests | `flutter analyze`: no issues; `flutter test`: 22 passed; web build succeeded | Windows workspace, includes 412×915 dashboard/profile tests |
| 2026-12-12 | P8 business API tests | blocked: 11 fixture setup errors; PostgreSQL connection timed out. Python compile and OpenAPI route checks passed | Windows workspace |
| 2026-12-05 | Manual: uvicorn start, GET /health, GET /docs | health OK, docs 200 | Linux sandbox |

## Planned
Manual Chrome-to-API auth and pgAdmin check · Android phone test script.
