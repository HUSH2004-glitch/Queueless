# Architecture

## 1. Big picture (v1)
```
Flutter Android app ─┐                       ┌─ PostgreSQL (pgAdmin to inspect)
                     ├─ HTTPS REST + WebSocket ─> FastAPI (one backend) ─┤
Flutter Web (Chrome) ┘                       └─ (v2: Redis + Celery workers, FCM push)
```
Flutter never talks to PostgreSQL directly. Mobile and Web use the same Flutter project, same API, same database.

## 2. Phased adoption of the locked stack
| Component | v1 MVP | v2 |
|---|---|---|
| Flutter Mobile + Web | yes | polish |
| FastAPI REST + WebSocket | yes (in-process WebSocket manager) | Redis Pub/Sub so many workers share events |
| PostgreSQL/SQLAlchemy/Alembic | yes | + more tables |
| Notifications | in-app inbox (DB) | FCM + Celery + Celery Beat reading `notification_jobs` |
| Docker Compose | no (local PostgreSQL + pgAdmin) | api, db, redis, worker, beat |
| Redis / Celery | no | yes |
The code is written so v2 plugs in: events go through one `publish_queue_event()` function (in-process now, Redis later); notification jobs are DB rows (processed by a simple loop now, Celery later).

## 3. Backend feature-based structure
Each backend feature lives in `app/features/<feature>/`: routers validate and
dispatch requests, schemas define request/response shapes, services own business
rules and database work, and dependencies provide shared feature checks.
SQLAlchemy models stay beside their feature. Shared infrastructure lives in
`app/core/` and `app/shared/`; `main.py` mounts routers under `/api/v1`.

Request flow: router → Pydantic schema validation → service → SQLAlchemy model
and database → response schema → HTTP response. Routers contain no business
rules. Authentication uses `app/core/security.py` for password hashing/JWT,
and `features/auth/deps.py` reloads the token subject from the database before
returning a protected response.

## 4. Queue engine rules
Queue: CLOSED → OPEN ⇄ PAUSED → CLOSED. Opening creates a fresh
`queue_sessions` row. Closing expires WAITING and CALLED tickets and sets the
session's `closed_at`; a SERVING ticket may finish, but the queue cannot reopen
until it is completed.

Ticket transitions (all others → HTTP 409):
WAITING→CALLED|CANCELLED|EXPIRED ·
CALLED→SERVING|NO_SHOW|CANCELLED|EXPIRED ·
SERVING→COMPLETED. Terminal: COMPLETED, CANCELLED, NO_SHOW, EXPIRED.

Every queue mutation runs in one transaction and locks its queue row with
`SELECT … FOR UPDATE` before changing tickets or session state. Join allocates
`sequence_no` from `queue_sessions.next_sequence` while holding that lock. The
database constraints are the second safety net. Each queue/ticket change writes
a `queue_events` row and increments `queues.version`.

Example: the session starts with `next_sequence = 1`. Customer A receives 1,
B receives 2, and C receives 3. If B cancels, C's response has `ahead = 1` and
`position = 2`; neither value is stored. `call-next` chooses the lowest
WAITING sequence (A). Another call is rejected while A is CALLED or SERVING.
When A is completed, cancelled, or marked NO_SHOW, the next WAITING ticket can
be called.

```text
Customers / owner
       │ join, walk-in, or queue control
       ▼
FastAPI service ── BEGIN
       │
       ├── SELECT queue ... FOR UPDATE
       ├── read active session and validate status/service
       ├── allocate next_sequence; insert/update ticket and queue_events
       ├── increment queues.version
       └── COMMIT

50 concurrent joins → serialized queue-row lock → sequence numbers 1 … 50
```

Position is derived by counting active tickets with a smaller sequence number
in the same session. It is returned as `ahead` and `position`, never persisted.
The v1 counter is owner-operated; STAFF endpoints are deferred until a
business-staff migration exists.

## 5. Real-time
`/ws/queues/{id}`: after a commit the service publishes `{event_id, queue_version, type, snapshot}`; connected clients update the UI. Clients ignore events whose version ≤ the one they have; on reconnect they refetch via HTTP.

## 6. ETA
ETA = Σ expected durations of tickets ahead (+ remaining time of the one in service). Expected duration per service = EWMA over `service_records` (alpha configurable). Output: min/max range + confidence. Cold start uses the owner's configured duration.

## 7. Security
Argon2 password hashes · JWT · role read from DB · ownership checks in services · opaque QR ref · secrets only in `.env` · CORS restricted · HTTPS in deployment.

## 8. Bilingual UI
Flutter gen-l10n with `app_en.arb` and `app_ur.arb`; RTL automatic for Urdu; Urdu-capable font bundled; user's `language` stored in `users.language`.
