# API (REST base /api/v1; JSON; Bearer JWT)

## Implemented
- GET /health – API + DB check (tested)
- POST /auth/register – create a CUSTOMER or BUSINESS_OWNER account; email is stored lower-case
- POST /auth/login – verify credentials and return `access_token`, `token_type`, and the public `user`
- GET /users/me – return the authenticated user's public profile
- PATCH /users/me – update `full_name` (2–120 chars), `phone` (7–32 chars or null), `language` (`en` or `ur`), and/or `accessibility_preferences`; `role`, `email`, and `is_active` are forbidden (`422`)
- POST /users/me/change-password – verify `current_password` (`400` if wrong) and store `new_password` (same complexity rule as registration) using Argon2
- GET /users/me/preferences – return the authenticated user's display, accessibility, and voice preferences (creates defaults on first access)
- PUT /users/me/preferences – validate and replace `theme` (`light|dark|system`), `minimal_mode`, `text_scale` (`1.0`–`2.0`), `high_contrast`, `large_buttons`, `reduce_motion`, `voice_enabled`, and `voice_frequency` (`once|every_change|off`)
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
- GET /notifications?limit=&offset= – authenticated user's newest-first inbox page
- GET /notifications/unread-count – authenticated user's unread count
- POST /notifications/{notification_id}/read – mark only the caller's notification read
- POST /notifications/read-all – mark all of the caller's unread notifications read
- POST /tickets/{ticket_id}/feedback – ticket customer submits one rating after completion
- GET /businesses/{business_id}/stats?from=&to= – owner-only SQL aggregates for a timezone-aware interval
- WS /ws/queues/{queue_id}?token={access_token} – authenticated live queue snapshot and updates
- WS /ws/notifications?token={access_token} – live notifications for the authenticated user only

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

## Reports and admin triage

Reporter endpoints accept CUSTOMER and BUSINESS_OWNER credentials:

- `POST /reports` creates a report and returns `201`. Required JSON fields are
  `category` (`COMPLAINT|QUERY|BUG|SUGGESTION`), `subject` (1–120 characters),
  and `description` (1–2,000 characters). `related_business_id` and
  `related_ticket_id` are optional UUIDs. A supplied related ID must exist; if
  both are supplied, the ticket must belong to that business. A report may be
  linked to any existing business or ticket.
- `GET /reports/mine?limit=&offset=` lists only the caller's reports.
- `GET /reports/{report_id}` returns the caller's report and public messages.
  Internal admin notes are never included; another reporter's ID returns 404.
- `POST /reports/{report_id}/messages` adds a reporter reply (1–2,000
  characters) while the report is `OPEN` or `IN_REVIEW`. Replies on
  `RESOLVED` or `REJECTED` reports return 409. Reporter payloads cannot set
  `is_internal_note`.

Each user may create at most five reports in any rolling hour. The sixth
request returns 429 with `detail.code: "REPORT_RATE_LIMIT"`. New reports create
persisted `report_created` notifications for every admin.

Admin endpoints require an ADMIN credential:

- `GET /admin/reports?status=&category=&search=&limit=&offset=` filters and
  paginates reports. `search` matches subject, description, reporter email, or
  reporter name. Defaults are 20 items; `limit` is 1–100.
- `GET /admin/reports/{report_id}` returns the full conversation, including
  internal notes.
- `PATCH /admin/reports/{report_id}` accepts `status` and/or
  `assigned_admin_id`. Assignment may be cleared with `null`, or set to an
  active, unsuspended admin. Each admin change adds an audit log record.
- `POST /admin/reports/{report_id}/messages` accepts `body` (1–2,000
  characters) and optional `is_internal_note` (default `false`). Every admin
  message is audited; internal notes are not sent to the reporter.

Valid status changes are `OPEN → IN_REVIEW|RESOLVED|REJECTED`,
`IN_REVIEW → OPEN|RESOLVED|REJECTED`, and `RESOLVED|REJECTED → IN_REVIEW`.
Reopening a closed report clears `resolved_at`. A status change not in this
graph returns 409. Status changes and public admin replies create persisted
notifications for the reporter; their localization keys are
`notificationReportStatusTitle` / `notificationReportStatusBody` and
`notificationReportMessageTitle` / `notificationReportMessageBody`.
New-report notifications use
`notificationReportCreatedTitle` / `notificationReportCreatedBody`. Their
parameters include `report_id`, and where applicable `subject` and `status`.
All three key pairs have English and Urdu ARB entries.

## Notifications, feedback, and analytics

Notifications are persisted as localization keys plus JSON `params`; the API
does not store rendered English or Urdu text. Queue mutations stage relevant
notification rows in the same transaction as the ticket/queue change. After
commit, the in-process publisher sends each row only to that user's
`/ws/notifications` room. Offline users still see the persisted item on their
next inbox request. Queue events create notifications for ticket join, changes
to exactly two or one person ahead, the ticket being called, business-initiated
cancellation, and ticket expiration when the business closes the queue.

The inbox is newest first. `limit` is 1–100 (default 20), and `offset` is
non-negative (default 0); the page includes `total`, `limit`, and `offset`.
Reading another user's notification returns 404, so its existence is not
disclosed. `POST /notifications/read-all` returns `{ "marked_read": n }`.

Feedback is accepted once per ticket, only from that ticket's CUSTOMER after
the status is COMPLETED. `rating` and `wait_accuracy` are integers from 1 to 5;
`comment` is optional and limited to 500 characters. A non-customer or another
customer receives 403, an incomplete or already-rated ticket receives 409,
and invalid values receive 422.

Analytics requires timezone-aware `from` and `to` values with `to > from`; the
query interval is half-open (`[from, to)`). `customers_served`, average wait,
average service duration, top services, and hourly distribution are aggregated
from service records ended within the interval. Average rating is aggregated
from feedback created in the interval. Cancellation and no-show rates are
percentages of tickets joined within the interval. The hourly distribution
uses UTC hours 0–23. A valid interval with no records returns zero-valued
metrics, an empty `top_services`, and 24 zero hourly buckets.

The following remain v2: refresh tokens, device registration/FCM delivery,
password reset, and scheduled notification jobs.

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

Notification delivery uses a separate user-scoped socket:
`/ws/notifications?token={access_token}`. After validating the JWT and
reloading the active user, the server joins only that user's in-process room.
Messages have this envelope:

```json
{
  "event_id": "UUID",
  "type": "notification",
  "notification": {
    "id": "UUID",
    "user_id": "UUID",
    "type": "your_turn",
    "title_key": "notificationYourTurnTitle",
    "body_key": "notificationYourTurnBody",
    "params": {"ticket_number": 7},
    "read_at": null,
    "created_at": "2026-12-17T12:00:00Z"
  }
}
```

The socket is a live-delivery optimization; the committed database row is the
source of truth and can be retrieved through the inbox endpoints.

Auth errors: 401 for missing/invalid credentials, 403 for disallowed roles, 409
for an existing email or invalid queue/ticket state, and 422 for invalid request
data. FastAPI returns the standard `detail` response body.

## Reminder preferences

`GET /api/v1/users/me/preferences` and `PUT /api/v1/users/me/preferences` include
`reminders_enabled` and `reminder_minutes`. Allowed minutes are 5, 10, 15, 30,
45, 60, 90, and 120; values must be unique and non-empty. Reminder jobs are
internal worker records. The notification inbox and user WebSocket remain the
delivery/read APIs.
