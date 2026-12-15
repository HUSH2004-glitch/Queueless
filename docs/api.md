# API (REST base /api/v1; JSON; Bearer JWT)

## Implemented
- GET /health – API + DB check (tested)
- POST /auth/register – create a CUSTOMER or BUSINESS_OWNER account; email is stored lower-case
- POST /auth/login – verify credentials and return `access_token`, `token_type`, and the public `user`
- GET /users/me – return the authenticated user's public profile
- PATCH /users/me – update `full_name`, `phone`, and/or `language` (`en` or `ur`)
- POST /businesses – BUSINESS_OWNER only; create the owner's one business and its CLOSED queue
- GET /businesses/mine – BUSINESS_OWNER only; list the owner's business, including inactive businesses
- GET /businesses – public active-business search by `q` and `category`; optional `lat` and `lng` add `distance_km`
- GET /businesses/{business_id} – public details for an active business, including its `queue_id` and `queue_status` so customers can join the queue
- PATCH /businesses/{business_id} – owner-only business updates
- POST /businesses/{business_id}/services – owner-only service creation
- GET /businesses/{business_id}/services – public list of active services
- GET /businesses/{business_id}/services/manage – owner-only list including inactive services
- PATCH /services/{service_id} – owning business owner may edit or deactivate a service
- POST /queues/{queue_id}/open|pause|resume|close – owner-only queue controls
- POST /queues/{queue_id}/join – customer joins an open queue for an active service
- POST /queues/{queue_id}/walk-in – owner adds a named walk-in
- POST /queues/{queue_id}/call-next – owner calls the lowest-sequence waiting ticket
- POST /tickets/{ticket_id}/serve|complete|no-show|cancel – ticket lifecycle operations
- GET /tickets/me; GET /tickets/{ticket_id}
- GET /businesses/{business_id}/queue – owner dashboard with current/recent session tickets and counts
- Ticket responses and dashboard ticket entries include an `eta` estimate
- WS /ws/queues/{queue_id}?token={access_token} – authenticated live queue snapshot and updates

REST routes are mounted under `/api/v1`; the WebSocket route is mounted at the
root path shown above. Registration rejects passwords shorter than eight
characters or without both a letter and a number. ADMIN and STAFF
accounts cannot be self-registered. User responses never include password hashes.
Use Swagger's **Authorize** button with the login response's access token to call
the protected profile routes. Tokens are signed with the configured JWT secret
and expire after `ACCESS_TOKEN_MINUTES`.

## CORS
The API reads comma-separated origins from `CORS_ORIGINS`. The development
default is `http://localhost:*,http://127.0.0.1:*`; the wildcard is supported
only for numeric ports. Configure exact deployed HTTPS origins in production.
The middleware permits credentials, application methods, and headers so the
Flutter web client can send JSON and Bearer authorization headers.

Authentication lifecycle: registration validates the public request and hashes the
password with Argon2 before storing the user row. Login normalizes the email,
compares the submitted password with the stored hash, and signs a time-limited
JWT whose subject is the user's id. A protected request sends that token as a
Bearer credential; the API verifies its signature and expiry, reloads the user
from the database, rejects missing or inactive users, and only then returns or
updates that user's profile. Authorization roles are read from the database, not
from client-supplied token fields.

Business creation is limited to one business per BUSINESS_OWNER and creates its
queue in the same transaction. Public discovery excludes inactive businesses.
The optional `lat` and `lng` query parameters must be supplied together; distances
use the Haversine formula. Service durations use `expected_duration_min` and must
be greater than zero. Deactivate services with `is_active: false`; services are
never deleted, and inactive services are omitted from the public list.
The owner app uses `/businesses/mine` to restore the profile after sign-in and
the `/services/manage` route to retain visibility of deactivated services.
Both routes enforce BUSINESS_OWNER ownership on the server.

## v2: refresh tokens, notifications, devices (FCM), analytics, feedback, password reset.

Queue operations require the queue's BUSINESS_OWNER. STAFF management remains
out of scope until a business-staff migration exists. Customers can join and
cancel their own tickets; owners may cancel tickets for their business. Ticket
detail is visible only to its customer or business owner.

Queue mutations lock the queue row with `SELECT ... FOR UPDATE`, increment
`queues.version`, and write `queue_events` in the same transaction. Joining
allocates `queue_sessions.next_sequence` while holding that lock. Positions are
derived from active tickets with smaller sequence numbers; they are never stored.
Queue close expires WAITING and CALLED tickets and closes the session. A ticket
already SERVING can still be completed; the queue cannot reopen until it is.
`call-next` returns 409 while another ticket is CALLED or SERVING.

## ETA estimates
For each active ticket, `eta` estimates minutes until service starts. Example
(simulated response):
```json
{
  "estimate_min": 41.0,
  "min_min": 36.0,
  "max_min": 46.0,
  "confidence": "medium",
  "updated_at": "2026-12-06T12:00:00Z"
}
```
Expected service durations use EWMA over up to 50 recent completed
`service_records`; if there are none, the service's `expected_duration_min` is
used. The default EWMA alpha is 0.3 (`EWMA_ALPHA` setting). A serving ticket's
elapsed time is subtracted from its expected duration. Each duration range is
estimated as ±25% with fewer than five samples, otherwise ± one sample standard
deviation; per-ticket bounds are summed conservatively. Confidence is low below
5 samples, medium for 5–20, and high above 20, using the least-supported
service estimate in the ticket's queue-ahead calculation. CALLED/SERVING
tickets have zero ETA to start service; terminal tickets have `eta: null`.

## WebSocket delivery
HTTP polling repeatedly requests REST endpoints and returns only when each
request completes. A WebSocket remains open: after validating the query-string
JWT and confirming the account is active, the server sends a public snapshot,
then pushes updates after queue mutations commit. Any active authenticated user
may subscribe; event snapshots never include customer ids, names, or ticket
details.

Each message has this shape:
```json
{
  "event_id": "UUID",
  "queue_version": 12,
  "type": "called",
  "snapshot": {
    "status": "OPEN",
    "now_serving": 7,
    "waiting_count": 3,
    "version": 12
  }
}
```
The initial message uses `type: "snapshot"`. Update types include `opened`,
`paused`, `resumed`, `closed`, `joined`, `walk_in`, `called`, `serving`,
`completed`, `no_show`, and `cancelled`. Clients can ignore versions they
already applied; after reconnect they should refresh the relevant REST data.

Auth errors: 401 for missing/invalid credentials, 403 for disallowed roles, 409
for an existing email or invalid queue/ticket state, and 422 for invalid request
data. FastAPI returns the standard `detail` response body.
