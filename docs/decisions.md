# Architecture Decision Records

Format: decision · alternatives · why · cost.

**D-001 [SUPERSEDED by owner's locked stack] Drop Celery + Redis.** Redis and Celery are RESTORED; Celery Beat runs a periodic `dispatch_due_jobs` task that picks due rows from `notification_jobs` (still the source of truth). Redis = Celery broker + WebSocket Pub/Sub. Original reasoning kept below for the record. Notifications are rows in `notification_jobs`; a small in-process worker polls due rows with `SELECT ... FOR UPDATE SKIP LOCKED`. Alt: Celery+Redis. Celery adds 2–3 extra processes, which free hosts rarely allow, and the spec already makes Postgres the source of truth for jobs. Redis is only needed with multiple backend workers; we run one. Keep interface so Redis Pub/Sub can be added later. Cost: 0.

**D-002 Email via provider-agnostic `EmailSender`.** Resend's free tier only sends to arbitrary recipients after verifying a domain you own (a domain costs money); without one you can only email yourself. Dev: Mailpit (Docker). Demo: Gmail SMTP app password or Brevo free tier. Verify current limits before relying on them.

**D-003 WhatsApp deferred.** Production messaging is paid, needs templates/opt-in/business verification; test mode allows only a few registered recipients. Not worth semester risk. Stretch goal only.

**D-004 PyJWT instead of python-jose.** Smaller, actively maintained, sufficient for HS256 tokens.

**D-005 Sync SQLAlchemy 2.0 + psycopg 3.** FastAPI runs sync routes in a threadpool. Simpler to learn/test and easier to reason about transactions and `FOR UPDATE`. WebSocket handlers stay async. Alt: async SQLAlchemy (more complexity, same result at our scale).

**D-006 Real Postgres in tests.** SQLite lacks row locks and behaves differently on constraints.

**D-007 (PROPOSED) `queue_sessions` table.** One row per open→close period of a queue. Gives sequence numbers that reset daily, clean daily analytics, and natural "expire remaining tickets on close". Alt: reset counter on a column of `queues`. Needs approval.

**D-008 Position is derived.** ahead = count of tickets in WAITING/CALLED/SERVING in the same session with smaller sequence_no.

**D-009 Auth tokens.** Short-lived access JWT (15 min) + rotating opaque refresh token stored hashed in DB (supports logout/revocation). Flutter stores them in flutter_secure_storage.

**D-010 Free hosting for demo.** Primary: laptop + Cloudflare Tunnel. Optional: Render/Koyeb free web service + Neon Postgres. Free web services sleep when idle (cold start) and some free databases expire or pause – check current terms before relying on them. Android distributed as APK; no Play Store fee.

**D-011 (PROPOSED) Walk-in tickets.** Staff can add a ticket for a person with no account (name/phone). Essential for small businesses where not everyone has the app; otherwise remote customers would jump ahead of people physically present. `tickets.customer_id` nullable + `walkin_name`.

**D-012 Anti-abuse in MVP.** One active ticket per customer per queue; max N active tickets across queues; business can mark NO_SHOW; no-show grace timer after CALLED (configurable, default 5 min). Optional distance warning on join.

**D-013 Maps.** Show distance via Haversine from geolocator; flutter_map/OSM tiles optional (OSM tile policy forbids heavy use; fine for a demo).

**D-014 FCM on web skipped** in MVP (needs HTTPS + service worker); web dashboard uses WebSocket only.

**D-015 Nine-day MVP scope.** MUST: auth, business+services, queue engine (+walk-ins), customer & business mobile screens, WebSocket updates, simple ETA (customers ahead x EWMA duration, as a range), in-app notifications, English+Urdu, basic accessibility (large text, high contrast, Semantics), minimal feedback, backend tests for queue engine. SHOULD: FCM push, basic stats numbers. CUT: Flutter Web, WhatsApp, email, Redis/Celery, charts, ML, production hardening beyond basics. Cut items are documented as future work.

**D-015 Locked stack (owner, Dec 2026).** Flutter Mobile+Web, FastAPI, PostgreSQL/SQLAlchemy/Alembic, Redis+Celery, FCM, Docker Compose, Git/GitHub. No React, Node, Firestore-as-DB, or second backend. D-002/D-003 remain valid because email/WhatsApp are not part of the locked list (email optional, WhatsApp deferred).

**D-016 Bilingual UI.** English + Urdu using Flutter gen-l10n (ARB files) with RTL layout; Urdu font Noto Nastaliq Urdu or Noto Sans Arabic (bundled, free).

**D-017 Demo hosting.** With Redis+Celery there are 5 containers (api, db, redis, worker, beat). Free cloud tiers can't reliably run all; demo = Docker Compose on laptop + Cloudflare Tunnel for public HTTPS URL.

**D-018 Phased adoption (owner, Dec 2026).** v1 MVP excludes Redis, Celery and Docker (owner has not learned them yet and Docker previously caused problems). They remain in the locked stack and are added in v2. v1 uses local PostgreSQL + pgAdmin, in-process WebSocket manager, in-app notifications. Design keeps v2 pluggable.

**D-019 Enums as text + CHECK constraint** (`native_enum=False, create_constraint=True`) instead of PostgreSQL ENUM types: adding a status later is a simple migration.

**D-020 No `current_session_id` on queues.** The open session is the row with `closed_at IS NULL`, enforced by a partial unique index. Avoids a circular foreign key.

**D-021 Library versions** pinned in backend/requirements.txt = versions actually tested.
