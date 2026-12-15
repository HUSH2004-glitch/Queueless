# QueueLess – plan.md (living handover document)
Last updated: 2026-12-12, after the P8 Flutter owner features phase.

## 1. Overview & goals
Virtual waiting room: customers join queues remotely, businesses run them from a phone. Working product, bilingual (English/Urdu), accessible, honest ETA range, real-time updates. Total cost: 0.

## 2. LOCKED stack (do not change without owner approval)
Flutter Mobile (Android first) + Flutter Web · FastAPI · PostgreSQL + SQLAlchemy + Alembic · WebSockets · Redis + Celery (v2) · FCM (v2) · Docker Compose (v2) · Git/GitHub.
v1 MVP intentionally WITHOUT Redis/Celery/Docker (owner decision D-018).
Dev environment: Windows 10, VS Code + AI agent, PostgreSQL + pgAdmin, personal Pixel 6 (APK install, no dev mode needed).

## 3. Roles
CUSTOMER, BUSINESS_OWNER, STAFF, ADMIN (seeded manually).

## 4. Implemented
- backend/app/core/config.py, database.py · models (users, businesses, services, queues, queue_sessions, tickets, queue_events, service_records) · enums
- Alembic migration 0001 `initial schema`
- GET /health
- Auth: registration/login, Argon2 password hashing, JWT bearer authentication, DB-backed roles, and current-user profile endpoints
- Businesses/services: owner-only creation and updates, public active-business search/detail, Haversine distance, service deactivation, and automatic CLOSED queue creation
- Queue engine: ticket state machine, row-locked queue/session mutations, ticket lifecycle, derived positions, queue dashboard, event/version tracking, and 50-way sequence allocation
- Real-time: JWT-authenticated `/ws/queues/{queue_id}`, public initial snapshots, versioned post-commit queue events, per-queue in-process rooms, and disconnect cleanup
- Prediction: pure EWMA/range helpers, recent service-record duration estimates, cold-start defaults, remaining-serving-time ETA, confidence, and nested ticket/dashboard response fields
- CORS: configurable exact origins plus numeric-port wildcards for local `localhost` and `127.0.0.1`
- Flutter foundation/auth: Dio client and bearer interceptor, native/web token storage, Riverpod auth and language providers, role-based GoRouter redirects, English/Urdu screens, RTL and bundled Noto Naskh Arabic
- Customer Flutter features: public business search/category filter/details/services/queue status, join flow, ticket history/details/ETA/position/cancel confirmation, and Discover/My tickets/Profile bottom navigation
- Business responses now include the existing queue ID so customers can call the queue join endpoint; no schema or migration change
- Owner Flutter features: business profile create/edit and service add/edit/deactivate; queue dashboard with status, active/next tickets, waiting list/count, queue controls, ticket actions, and walk-in dialog
- Added owner-only `GET /businesses/mine` and `GET /businesses/{business_id}/services/manage` so the app restores owned businesses and can retain deactivated services; no schema or migration change
- 6 CORS tests passed; 129 backend tests passed before P7. The P7 database-backed business test run was blocked because PostgreSQL service `postgresql-x64-18` was stopped and this session could not start it
- 22 Flutter widget tests passed in the full suite; owner profile/dashboard include 412×915 viewport tests. `flutter analyze` reported no issues; Flutter web build succeeded
- Backend Python compilation and OpenAPI route checks passed; P8 database tests were blocked by PostgreSQL connection timeouts

## 5. In progress
Owner manually verifies the owner/customer flows in isolated Chrome profiles against PostgreSQL; inspect the created tickets in pgAdmin.

## 6. Not implemented
Flutter WebSocket updates (P9), in-app notifications, analytics, deployment, Redis/Celery/Docker/FCM.

## 7. Known bugs / issues
None known. Warning in tests: Starlette says "install httpx2" (harmless deprecation).

## 8. Key decisions
See docs/decisions.md (D-001…D-021). Approved: walk-in tickets, queue_sessions, bilingual UI, phased Redis/Celery/Docker.

## 9. Dependencies
Pinned in backend/requirements.txt (fastapi 0.165.2, anyio 4.16.0, SQLAlchemy 2.1.10, psycopg 3.3.9, alembic 1.20.1, …). Prediction alpha is `EWMA_ALPHA` (default 0.3). Auth libs (PyJWT, pwdlib[argon2]) added in Phase 3. Flutter uses go_router 18.1.5, flutter_riverpod 3.5.0, dio 5.11.1, flutter_secure_storage 11.2.0, shared_preferences 2.5.6, web_socket_channel 3.0.3, and intl 0.20.3, resolved with Flutter 3.47.4 / Dart 3.13.3.

## 10. Environment
backend/.env (never committed): DATABASE_URL, JWT_SECRET, ENV, CORS_ORIGINS. Test DB: TEST_DATABASE_URL (db name must end `_test`).

## 11. How to run
docs/dev-guide.md Part 1–4.

## 12. Current phase
P8 Flutter business profile, service management, and queue dashboard/actions implemented and widget-tested. No migration was needed; head remains 0001.

## 13. EXACT NEXT TASK
1. Start PostgreSQL service `postgresql-x64-18`, rerun the business tests, then manually verify customer join and owner call-next in separate Chrome profiles; inspect ticket rows in pgAdmin.
2. Then implement P9 Flutter WebSocket updates so ticket and owner dashboards update without pull-to-refresh.

## 14. Notes
- UTC in DB; UI shows Asia/Karachi.
- Position derived, never stored. Sequence number allocated under `SELECT … FOR UPDATE` on the queue row.
- No hardcoded UI strings in Flutter (EN/UR via gen-l10n).
- New session: read this file, inspect repo, `git status`, compare, continue from item 13.

## 15. Open questions
1. Confirm solo + deadline Mon 14 Dec.
2. What was the rest of "yess but I want…" (walk-in/sessions)? Resolved by explanation in chat? Owner to confirm.
