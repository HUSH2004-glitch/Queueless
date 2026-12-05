# API (base /api/v1 from the auth phase; JSON; Bearer JWT)

## Implemented
- GET /health – API + DB check (tested)
- POST /auth/register – create a CUSTOMER or BUSINESS_OWNER account; email is stored lower-case
- POST /auth/login – verify credentials and return `access_token`, `token_type`, and the public `user`
- GET /users/me – return the authenticated user's public profile
- PATCH /users/me – update `full_name`, `phone`, and/or `language` (`en` or `ur`)
- POST /businesses – BUSINESS_OWNER only; create the owner's one business and its CLOSED queue
- GET /businesses – public active-business search by `q` and `category`; optional `lat` and `lng` add `distance_km`
- GET /businesses/{business_id} – public details for an active business
- PATCH /businesses/{business_id} – owner-only business updates
- POST /businesses/{business_id}/services – owner-only service creation
- GET /businesses/{business_id}/services – public list of active services
- PATCH /services/{service_id} – owning business owner may edit or deactivate a service
- POST /queues/{queue_id}/open|pause|resume|close – owner-only queue controls
- POST /queues/{queue_id}/join – customer joins an open queue for an active service
- POST /queues/{queue_id}/walk-in – owner adds a named walk-in
- POST /queues/{queue_id}/call-next – owner calls the lowest-sequence waiting ticket
- POST /tickets/{ticket_id}/serve|complete|no-show|cancel – ticket lifecycle operations
- GET /tickets/me; GET /tickets/{ticket_id}
- GET /businesses/{business_id}/queue – owner dashboard with current/recent session tickets and counts

All routes are mounted under `/api/v1`. Registration rejects passwords shorter
than eight characters or without both a letter and a number. ADMIN and STAFF
accounts cannot be self-registered. User responses never include password hashes.
Use Swagger's **Authorize** button with the login response's access token to call
the protected profile routes. Tokens are signed with the configured JWT secret
and expire after `ACCESS_TOKEN_MINUTES`.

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

## v1 planned (in build order)
- ETA: planned for the prediction phase
- WebSocket: /ws/queues/{id}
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

Auth errors: 401 for missing/invalid credentials, 403 for disallowed roles, 409
for an existing email or invalid queue/ticket state, and 422 for invalid request
data. FastAPI returns the standard `detail` response body.
