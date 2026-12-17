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
The code is written so v2 plugs in: queue events go through one
`publish_queue_event()` function (in-process now, Redis later). Notifications
are stored in the inbox and pushed through a user-scoped in-process WebSocket
after the queue transaction commits; the database remains the source of truth.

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
HTTP polling asks a REST endpoint for data on a timer; WebSockets keep one
connection open so the server can push state changes immediately. A client
connects to `/ws/queues/{queue_id}?token=...`. The server validates the JWT and
reloads the active user before accepting the socket, joins the room keyed by
queue id, and sends a public snapshot.

After a queue REST service commits its transaction, the router calls the single
`publish_queue_event()` function. The synchronous route uses
`anyio.from_thread.run()` to hand the event to the async `ConnectionManager`.
Events are `{event_id, queue_version, type, snapshot}`; the snapshot contains
only queue `status`, the `now_serving` sequence number, `waiting_count`, and
`version`—never a customer's identity or ticket details. Clients ignore versions
they have already applied and refresh their REST data after reconnecting. The
Flutter app shares one authenticated socket per queue, drops events whose
`queue_version` is not newer than its locally observed version, and
invalidates the ticket/dashboard REST providers for newer events. A reconnect
always triggers an HTTP refresh so missed events cannot leave stale data. The
ticket detail and owner dashboard show a connection indicator; while retries
are in progress they show a localized reconnecting banner. Reconnect delay
doubles from 300 ms up to 8 seconds.

The v1 manager is in-process and maintains separate rooms per queue. In v2,
`publish_queue_event()` is the replacement seam for Redis Pub/Sub, allowing
multiple API workers to share updates.

Notifications use a separate `/ws/notifications?token=...` endpoint. The
server validates the token, reloads the active user, and subscribes the socket
only to that user's room. Queue mutations insert localization keys and JSON
parameters in the same transaction as the corresponding queue/ticket change.
After commit, the publisher sends the persisted notification to its recipient;
an offline client can retrieve it later from the paginated inbox. The v1
publisher is in-process; FCM and scheduled delivery remain v2.

## 6. ETA
ETA is the estimated minutes until a WAITING ticket starts service:

1. Select the active tickets in the same session with a smaller sequence number.
2. Estimate each preceding ticket's service duration from the 50 most recent
   `service_records` for that service, processed oldest-to-newest. With no
   records, use the service's owner-configured `expected_duration_min`.
3. If a preceding ticket is SERVING, subtract its elapsed service time from its
   expected duration and clamp the remainder at zero.
4. Sum the remaining/expected durations. Sum each duration's lower and upper
   range bounds as a conservative total range.

Worked simulated queue: a ticket currently being served is expected to take
25 minutes and has already taken 7, leaving `max(25 - 7, 0) = 18` minutes.
One other active ticket ahead is expected to take 23 minutes. The target
ticket's ETA is therefore `18 + 23 = 41` minutes.

EWMA uses `new = alpha * observed + (1 - alpha) * previous`, with
`EWMA_ALPHA` defaulting to `0.3`. For simulated history, starting at 20 minutes
and observing 30 minutes gives `0.3 * 30 + 0.7 * 20 = 23` minutes.

For fewer than five samples, a service range is estimate ±25%; with at least
five samples it is estimate ± the sample standard deviation. For simulated
samples `[10, 20, 30, 40, 50]`, the EWMA is 32.269 minutes and sample SD is
`sqrt(250) ≈ 15.81`, producing a rounded range of 16.46–48.08 minutes.
Confidence uses the least-supported contributing service: low for fewer than
5 samples, medium for 5–20, high for more than 20. A ticket already CALLED or
SERVING has zero ETA to start service; terminal tickets have no ETA.

The API returns `{estimate_min, min_min, max_min, confidence, updated_at}`
nested as `eta` on ticket responses and tickets in the owner queue dashboard.
`updated_at` is the UTC time the estimate was calculated.

## 7. Security
Argon2 password hashes · JWT · role read from DB · ownership checks in services · opaque QR ref · secrets only in `.env` · CORS restricted · HTTPS in deployment.

## 8. Bilingual UI
Flutter gen-l10n with `app_en.arb` and `app_ur.arb`; RTL automatic for Urdu; Urdu-capable font bundled; user's `language` stored in `users.language`.

## 9. Flutter foundation and authentication
The mobile app is composed in `mobile/lib/app.dart`: Riverpod supplies auth,
language, and router state; GoRouter sends unauthenticated users to login and
routes CUSTOMER accounts into the Discover/My tickets/Profile shell and
BUSINESS_OWNER accounts to the Queue/Business shell. Those client-side
redirects are navigation only. Backend dependencies reload the user and
enforce authorization from PostgreSQL.

Auth screens call the auth controller, which delegates to the feature's
repository. The repository uses the shared Dio client for `/auth/register`,
`/auth/login`, and `/users/me`. Dio's request interceptor reads the access
token and adds `Authorization: Bearer ...`; response failures map to typed,
localized messages. Native platforms store the token with
`flutter_secure_storage`; web stores it with `shared_preferences`, which is
convenient for this development app but is not equivalent to native secure
storage.

Login flow: login form validates locally → auth controller calls repository →
Dio sends `POST /api/v1/auth/login` → FastAPI verifies the password and returns
a JWT plus public profile → repository stores the JWT → auth provider publishes
the user → GoRouter redirects using the database-backed role. A later protected
request attaches that JWT, and the backend verifies it and loads the user again.
Registration creates the account and returns to login; it does not pretend a
token was issued.

File responsibilities: `core/config/env.dart` defines the compile-time API URL;
`core/network/api_client.dart` owns Dio, requests, and the bearer interceptor;
`api_exception.dart` maps transport/status failures to localized categories;
`core/storage/token_storage.dart` provides token read/write/delete with
platform-specific storage. `features/auth/data/user_profile.dart` maps the
public API user, while `auth_repository.dart` implements session restore,
register, login, language update, and logout. `auth_provider.dart` exposes
those actions and the current user as an async Riverpod provider.

`core/router/app_router.dart` refreshes redirects when auth state changes;
`core/l10n/language_provider.dart` loads and changes the locale and calls the
profile update when signed in. `app.dart` composes locale, router, generated
localizations, and `core/theme/app_theme.dart`. Auth presentation screens own
form validation and user feedback; `features/home/presentation/customer_shell.dart`
and `owner_shell.dart` provide the respective app navigation. Shared loading,
error, empty, primary-button, and language-switch widgets live under
`shared/widgets/`.

Public business responses include the business's queue UUID and status; the
client needs that UUID to call `POST /api/v1/queues/{queue_id}/join`. This
adds no persistence and does not expose customer data.

English and Urdu strings live in ARB resources and Flutter generates the
localization classes. Selecting a language while signed in sends
`PATCH /api/v1/users/me` before applying the new locale; the response updates
the user state. Urdu's locale selects RTL layout and the bundled Noto Naskh
Arabic font (SIL Open Font License).

Backend CORS origins are configured as a comma-separated
`CORS_ORIGINS` value. The development default permits numeric ports on
`http://localhost` and `http://127.0.0.1`; production should list only the
deployed HTTPS origins.

## 10. Flutter customer discovery and ticket flow
`features/discovery/data/` maps public business and service responses and
provides a repository for name/category search and business details.
`businessSearchProvider` and `businessDetailsProvider` expose those operations
to the presentation screens. Discovery refresh re-fetches the list; detail
loads business metadata and active services together. The public business
response includes `queue_id` (read from the existing one-queue-per-business
row) because the join endpoint is addressed by queue ID.

From discovery, the customer opens a business, selects one of its active
services, and joins only when its `queue_status` is OPEN. The ticket repository
posts `{service_id}` to `/queues/{queue_id}/join`; the backend derives the
customer from the JWT, validates service/queue state, creates the ticket
transactionally, and returns sequence, status, position/ahead, and ETA. The
app opens that ticket's detail route.

The ticket repository loads history from `/tickets/me`, a ticket from
`/tickets/{ticket_id}`, and cancellation via `/tickets/{ticket_id}/cancel`.
The server authorizes customer ownership; the app asks for confirmation before
cancelling and refreshes the ticket/history after success. ETA is the backend's
estimate/range/confidence and position remains derived rather than stored.
HTTP pull-to-refresh remains available for discovery and ticket history.
Ticket detail also listens to its queue WebSocket: newer queue versions
invalidate ticket details and history, and reconnecting forces an HTTP refresh.

The customer `ShellRoute` supplies Discover, My tickets, and Profile navigation.
The profile displays the signed-in user and shares the existing server-backed
language switch and logout. The auth role redirect keeps owner accounts out of
customer routes; backend authentication and authorization remain authoritative.

## 11. Flutter owner business and queue management
The owner shell loads `GET /businesses/mine` after sign-in. It returns an empty
list until the owner creates their single business and includes inactive owned
businesses so they can still be managed. The profile form creates with
`POST /businesses` or updates through `PATCH /businesses/{business_id}`.
Services are loaded from the owner-only `/businesses/{business_id}/services/manage`
route, which includes inactive rows; create/update/deactivate uses the existing
service endpoints. Deactivation changes `is_active`, never deletes a row.

The queue tab loads `GET /businesses/{business_id}/queue`. It renders queue
status, the called/serving ticket, the first WAITING ticket, the waiting list,
and counts. Queue buttons call the existing open/pause/resume/close and
call-next routes; ticket buttons call serve/complete/no-show. Adding a walk-in
opens a name/service dialog and posts to `/queues/{queue_id}/walk-in`.
Confirmation is required before closing a queue, completing a ticket,
marking a no-show, or deactivating a service. Queue state is refreshed over HTTP after mutations and by pull-to-refresh.
The owner dashboard also subscribes to its queue WebSocket, ignores duplicate
or older versions, and reloads the dashboard after newer events or reconnects.
Customers viewing a ticket in that queue receive the same public event and
reload their ticket details without manual refresh.

The owner shell has two bottom tabs (Queue, Business). Forms and dashboard
content scroll vertically; action buttons use a two-column, 56-pixel minimum
touch target layout. The widget suite sets the dashboard and profile tests to
412×915 logical pixels, matching the target Pixel 6 viewport.

## 12. Accessibility preferences and design system
Accessibility controls belong in the shared design system because text scaling,
contrast, and touch-target size affect every route and reusable control, not
just one screen. Keeping them in `core/theme/app_theme.dart` and the app-level
`MediaQuery` gives customer, owner, dialogs, and future screens consistent
behavior. Ticket and queue screens add localized semantic labels for their
important values and actions; the global theme keeps normal tap targets at
least 48 dp and raises primary buttons to 56 dp in large-button mode.

The authenticated profile stores `accessibility_preferences` as JSONB on
`users`; `PATCH /api/v1/users/me` validates and updates the complete preference
object, and `GET /api/v1/users/me` plus login return it. The allowed text
scales are 1.0, 1.25, 1.5, 1.75, and 2.0. High contrast and large buttons
default off. Optional speech defaults off; `once` announces the localized
"Your turn is next" message after the ticket changes from WAITING to CALLED.
Urdu speech selects `ur-PK`; unavailable device speech is surfaced to the user.

The client data flow is settings screen → auth provider → profile repository →
`PATCH /users/me` → FastAPI schema validation → profile service → PostgreSQL
JSONB → response profile → app-level theme/text scaler. Ticket speech is
triggered only by the observed WAITING-to-CALLED state transition. The related
Alembic revision is `61c8dfd70184`; it adds a non-null JSONB column with an
empty-object default. It has been applied to the development and test
databases; backend integration tests passed against the migrated test database.

## 13. Notifications, feedback, and analytics

The `notifications` table stores a user id, event type, localization keys,
parameters, and read/created timestamps. Queue service functions stage these
rows before their existing commit, so notification history cannot diverge from
the queue/ticket mutation. After commit, `publish_user_notification()` sends
the saved row to that user's notification WebSocket room.

The `feedback` table has one row per ticket and is written only when the ticket
customer submits feedback after completion. Ownership, ticket status, uniqueness,
and rating ranges are enforced by the service/schema and database constraints.

The owner analytics endpoint uses SQL aggregates over service records, ticket
statuses, and feedback. Its interval is timezone-aware and half-open, and
hourly buckets are UTC. Empty intervals return zeros and 24 empty hourly
buckets rather than fabricated values.

Reminder scheduling is v1 in-process. `notification_jobs` stores versioned
reminders; queue mutations recalculate waiting-ticket ETAs, increment
`tickets.schedule_version`, cancel stale PENDING jobs, and insert new jobs
using a unique `ticket:type:minutes:version` key. The FastAPI lifespan starts a
30-second worker that claims due rows with `FOR UPDATE SKIP LOCKED`, checks the
ticket is still WAITING and the version still matches, then writes the normal
in-app notification and publishes it to the user WebSocket. Delivery retries
three times with backoff and then records FAILED. Terminal tickets are never
delivered. This is not push notification delivery: reminders reach the user
only while the app is open and connected. Celery can later call the same
`process_due_notification_jobs` function; FCM remains v2-4.
