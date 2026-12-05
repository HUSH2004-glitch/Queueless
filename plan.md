# QueueLess – plan.md (living handover document)
Last updated: 2026-12-06, after the queue-engine backend phase.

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
- 105 backend tests passed on Windows against the real `queueless_test` PostgreSQL database; the existing Starlette/httpx deprecation warning remains

## 5. In progress
Owner manually verifies auth, business/service, and queue workflows from `/docs` and confirms the rows in pgAdmin.

## 6. Not implemented
WebSocket, ETA, Flutter app (all), notifications, analytics, deployment, Redis/Celery/Docker/FCM.

## 7. Known bugs / issues
None known. Warning in tests: Starlette says "install httpx2" (harmless deprecation).

## 8. Key decisions
See docs/decisions.md (D-001…D-021). Approved: walk-in tickets, queue_sessions, bilingual UI, phased Redis/Celery/Docker.

## 9. Dependencies
Pinned in backend/requirements.txt (fastapi 0.165.2, SQLAlchemy 2.1.10, psycopg 3.3.9, alembic 1.20.1, …). Auth libs (PyJWT, pwdlib[argon2]) added in Phase 3. Flutter packages chosen in Flutter phase.

## 10. Environment
backend/.env (never committed): DATABASE_URL, JWT_SECRET, ENV. Test DB: TEST_DATABASE_URL (db name must end `_test`).

## 11. How to run
docs/dev-guide.md Part 1–4.

## 12. Current phase
Phase 4 queue engine implemented and tested. No migration was needed; head remains 0001.

## 13. EXACT NEXT TASK
1. Owner manually verifies queue open/join/call/serve/complete/close via `/docs`; confirm ticket, event, and service-record rows in pgAdmin.
2. Then implement the backend WebSocket real-time feature.

## 14. Notes
- UTC in DB; UI shows Asia/Karachi.
- Position derived, never stored. Sequence number allocated under `SELECT … FOR UPDATE` on the queue row.
- No hardcoded UI strings in Flutter (EN/UR via gen-l10n).
- New session: read this file, inspect repo, `git status`, compare, continue from item 13.

## 15. Open questions
1. Confirm solo + deadline Mon 14 Dec.
2. What was the rest of "yess but I want…" (walk-in/sessions)? Resolved by explanation in chat? Owner to confirm.
