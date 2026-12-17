# QueueLess Developer Guide (Windows 10)

# PART 1 – Install tools (one time)
1. **Python 3.12** from python.org. Tick "Add python.exe to PATH". Check: `python --version`.
2. **Git** (git-scm.com). Check: `git --version`.
3. **PostgreSQL server + pgAdmin.** pgAdmin is only the window to look at a database; the *server* must also be installed. Open pgAdmin → Servers → if you can expand "PostgreSQL xx" and connect with your password, the server exists. If not, install PostgreSQL from the EDB installer (it includes pgAdmin). Remember the `postgres` password and port (5432).
4. **VS Code** extensions: Python, Pylance, Flutter, Dart.
5. **Flutter SDK** + **Android Studio** (for Android SDK and emulator) – later, on Flutter day. Run `flutter doctor`.

# PART 2 – Create the databases (pgAdmin)
Right-click Databases → Create → Database: `queueless` (development) and again `queueless_test` (tests). Never run tests on `queueless`.

# PART 3 – Get the code and run the backend
```powershell
cd path\to\queueless
git init
cd backend
python -m venv .venv
.venv\Scripts\Activate.ps1
```
If PowerShell blocks activation: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`, or use `cmd` and `.venv\Scripts\activate.bat`.
```powershell
pip install -r requirements.txt
copy .env.example .env
```
Edit `.env`: set `DATABASE_URL=postgresql+psycopg://postgres:YOURPASSWORD@localhost:5432/queueless` (special characters in the password must be URL-encoded, e.g. `@` → `%40`).
```powershell
alembic upgrade head
```
Expected: `Running upgrade -> 0001, initial schema`.
In pgAdmin: queueless → Schemas → public → Tables (right-click → Refresh): users, businesses, services, queues, queue_sessions, tickets, queue_events, service_records, alembic_version.
```powershell
uvicorn app.main:app --reload
```
Open http://127.0.0.1:8000/health → `{"status":"ok","env":"dev","database":"connected"}` and http://127.0.0.1:8000/docs (interactive API page).

# PART 4 – Run the tests
```powershell
$env:TEST_DATABASE_URL="postgresql+psycopg://postgres:YOURPASSWORD@localhost:5432/queueless_test"
python -m pytest -q
```
If the password contains reserved URL characters, URL-encode them in this test
connection string too (for example, `@` as `%40`).
The last verified full backend baseline before P8 was `129 passed` (one
existing Starlette/httpx `TestClient` deprecation warning may appear). P8 adds
two business endpoint tests; rerun them and the full suite when PostgreSQL is
available.
Common errors: `password authentication failed` → wrong password in URL; `database "queueless_test" does not exist` → create it in pgAdmin; `connection refused` → PostgreSQL service not running (Services app → postgresql-x64-xx → Start); `No module named app` → you are not inside the `backend` folder.

## Verify the Flutter auth app
Keep the backend running in its own PowerShell window. By default, CORS permits
Flutter's local Chrome origin. For a deployed web client, set
`CORS_ORIGINS` in `backend/.env` to comma-separated exact origins, for example
`https://app.example.com`; do not use a broad wildcard in production.

In another PowerShell window:
```powershell
Set-Location path\to\queueless\mobile
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```
In the app, register either a Customer or Business owner, sign in, and confirm
the customer Discover screen or owner dashboard opens. While signed in, switch to Urdu and back;
the layout direction should change and `PATCH /users/me` saves the preference.
Confirm the user's `language` value in pgAdmin. Reloading the app should restore
the session by calling `GET /users/me`. Web token storage uses browser
preferences; use HTTPS in deployment and treat browser tokens accordingly.

## Verify owner profile and queue management
Start PostgreSQL and the backend against the development `queueless` database.
Use two isolated browser profiles because both app windows share the same
origin and browser storage: regular Chrome for the owner and an Incognito
window (or a second Chrome profile) for the customer.

In the owner window, register/sign in as BUSINESS_OWNER. Create the business,
add an active service, then switch to Queue and tap Open. In the customer
window, register/sign in as CUSTOMER, discover that business, choose the
service, and join. Back in the owner window, tap Call next. The customer
ticket and owner dashboard should update without
pull-to-refresh. The ticket and dashboard show a connection indicator; when
reconnecting, a localized banner appears and the app refreshes its data after
the socket recovers.

Also verify that Pause changes the status chip and enables Resume, Close
requires confirmation, Start serving appears for a CALLED ticket, Complete
requires confirmation for a SERVING ticket, and No-show requires confirmation
for a CALLED ticket. In Business, edit profile fields, add/edit a service, and
deactivate it; confirm the inactive service remains listed for the owner but
is absent from the public service list. No migration is required.

## Verify customer discovery and tickets
Start PostgreSQL from Windows Services (`postgresql-x64-18`) if it is stopped,
then run the backend against the development `queueless` database. In `/docs`,
register/login as a business owner, create a business and active service, then
open its queue. Run the Flutter app in Chrome using the command above and
register/login as a CUSTOMER.

In Discover, search the business or filter by category, open its detail, select
the service, and join the OPEN queue. Open My tickets and inspect the ticket's
sequence, position/ahead, status, and ETA. Before cancelling, use pgAdmin to
confirm the row in `tickets` (and its `queue_id`, `service_id`, and `sequence_no`);
then cancel in the app, confirm the dialog, and verify status becomes
`CANCELLED`. Pull down on Discover and My tickets when you want a manual
refresh; ticket status and ETA also refresh from queue WebSocket events.

## Verify the business and service API
After starting the backend, open `http://127.0.0.1:8000/docs`. Log in with a
`BUSINESS_OWNER` account and authorize Swagger with the returned access token.
Create a business with `name` and `category`; confirm the response has
`queue_status: "CLOSED"`. In pgAdmin, check that the corresponding `businesses`
and `queues` rows exist. Add a service with `expected_duration_min` greater than
zero, then deactivate it with `PATCH /api/v1/services/{service_id}` and
`{"is_active": false}`. The public service list should no longer include it.

## Verify the queue engine
In `/docs`, authorize as the business owner and call `POST /api/v1/queues/{queue_id}/open`.
Authorize as a customer and call `POST /api/v1/queues/{queue_id}/join` with the
service id. Join a second customer, then call `call-next`, `serve`, and `complete`
as the owner. Check `GET /api/v1/tickets/me`, the owner queue dashboard, and the
`tickets`, `queue_events`, and `service_records` tables in pgAdmin. Ticket
`position` and `ahead` are calculated in responses and are not database columns.
The concurrency test commits setup data so 50 worker connections can see it,
then deletes only those test rows in cleanup.

After two customers join, inspect the second join response and the owner queue
dashboard. With no completed history and a 25-minute configured service
duration, the second ticket should show a 25-minute estimate, 18.75–31.25 range,
and low confidence. Complete tickets to add measured history, then observe the
estimate update from the service records.

## Verify real-time queue updates
Swagger does not provide a WebSocket client. Keep the server running, log in
through `/docs`, and copy the owner's `access_token` and queue id. In a second
PowerShell terminal, set those values and connect:

```powershell
$accessToken = "PASTE_ACCESS_TOKEN"
$queueId = "PASTE_QUEUE_UUID"
$socket = [System.Net.WebSockets.ClientWebSocket]::new()
$uri = [Uri]::new("ws://127.0.0.1:8000/ws/queues/$queueId`?token=$accessToken")
$socket.ConnectAsync($uri, [Threading.CancellationToken]::None).GetAwaiter().GetResult()
$buffer = New-Object byte[] 4096
$segment = [ArraySegment[byte]]::new($buffer)

foreach ($messageNumber in 1..2) {
    $result = $socket.ReceiveAsync($segment, [Threading.CancellationToken]::None).GetAwaiter().GetResult()
    [System.Text.Encoding]::UTF8.GetString($buffer, 0, $result.Count)
}
$socket.Dispose()
```

The first message is a public `snapshot`. While the command waits for the
second message, call `POST /api/v1/queues/{queue_id}/call-next` in Swagger. The
second message should have `type: "called"` and a higher `queue_version`.
Snapshots contain queue status, now-serving number, waiting count, and version,
not customer details. An invalid token should be rejected before the WebSocket
is accepted; automated tests cover that and queue-room isolation.

## Verify Flutter real-time updates (P9)
Use the owner and customer browser profiles from the owner-flow instructions.
Start the backend on the port you use locally (the API base URL must match it).
For example, if the backend is at `http://127.0.0.1:8123`, run Flutter with:

```powershell
Set-Location path\to\queueless\mobile
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8123/api/v1
```

Sign in as the owner in one profile and the customer in the other. Open the
owner's queue, open it if needed, then join as the customer. Keep the customer's
ticket detail visible and tap **Call next** in the owner profile. The ticket
should change to Called without refreshing either page. The owner's dashboard
should also reflect its refreshed queue state.

To check recovery, stop the backend process briefly. The ticket/dashboard
should show the localized “Reconnecting…” banner. Restart the backend at the
same port; after reconnecting, the app must perform an HTTP refresh and show
current state. A short-lived `Offline`/`Reconnecting…` state while the backend
is stopped is expected. Confirm network frames in Chrome DevTools if the
behavior does not occur: the WebSocket request targets `/ws/queues/{queue_id}`
and carries the access token as its query parameter.

## Verify accessibility preferences and Urdu (P11)
The account-level preferences require reviewing and applying
`backend/migrations/versions/61c8dfd70184_add_accessibility_preferences.py`
before starting the updated backend. It adds `users.accessibility_preferences`
as non-null JSONB with `{}` as the server default; it does not alter existing
user data. Apply only after approving the generated migration, first to the
development database and then to `queueless_test`:

```powershell
Set-Location path\to\queueless\backend
alembic upgrade head
$env:DATABASE_URL = "postgresql+psycopg://postgres:YOURPASSWORD@localhost:5432/queueless_test"
alembic upgrade head
```

Alembic reads `DATABASE_URL`; tests separately use `TEST_DATABASE_URL`.
Close this terminal or restore the development `DATABASE_URL` before starting
the app against `queueless`.

In pgAdmin, refresh `public.users` and confirm `accessibility_preferences`
exists. Run `python -m pytest -q` from `backend` to verify profile persistence
and validation. Then run the app in Chrome as a signed-in user and open
Profile → Accessibility settings. Try 200% text, high contrast, large buttons,
and each announcement option; save and reload to confirm the settings persist.
At 200% text, check the ticket detail and owner queue dashboard at 412×915.
Confirm queue/ticket labels with a screen reader, and verify that the "Your
turn is next" announcement occurs once when the owner calls the ticket. Set
the app to Urdu and repeat on the settings, ticket, and queue screens; check
right-to-left alignment, clipped labels, dialog actions, and touch targets.

## Create the initial administrator (Windows)

After applying the current Alembic migrations to the development database,
open PowerShell in the `backend` folder, activate the project's virtual
environment if needed, and run:

```powershell
Set-Location path\to\queueless\backend
.\.venv\Scripts\Activate.ps1
python -m scripts.create_admin
```

Enter the admin email when prompted, then enter and confirm the password.
Password input is hidden by the terminal and is never printed by the script.
Use 8–128 characters with at least one letter and one number. The script uses
the database URL from `backend/.env`, stores only an Argon2 hash, and refuses
an email address that already exists.

# PART 5 – Working with the AI agent (every phase)
**Setup once:** keep `plan.md` and `docs/` in the repo. Tell the agent in every new session:
> "Read plan.md and docs/ first. Inspect the repo and git status. Continue from 'EXACT NEXT TASK'. Locked stack: do not change it. Explain every file (purpose, classes, functions, parameters, returns, data flow). Write tests. Give complete files with paths. Update plan.md at the end."

**The loop for every prompt:**
1. Send ONE phase prompt (not several).
2. Read the explanation before running anything. Ask "why" for anything unclear.
3. Create/paste files exactly at the stated paths.
4. Install new packages (`pip install …`, add to requirements.txt).
5. If the database changed: `alembic revision --autogenerate -m "message"` → open the generated file and read it → `alembic upgrade head` → check tables in pgAdmin.
6. Run tests: `python -m pytest -q`. Do not continue while red.
7. Run the server and try the feature in /docs (backend) or the app (Flutter).
8. On an error: copy the FULL traceback to the AI; ask for cause + smallest fix + regression test.
9. `git add . ; git commit -m "phase: what you did"`.
10. Ask the AI to update plan.md; commit again.

**Prompt order for v1 (use these instead of the original order):**
| # | Say to the AI | You verify |
|---|---|---|
| 1 | Phase 3: auth + business + services API with tests | register/login in /docs; token works; customer cannot create service |
| 2 | Queue engine (open/pause/join/call next/complete/skip/cancel/walk-in) + 50-concurrent-join test | pgAdmin shows tickets 1..N, no duplicates |
| 3 | P4: backend WebSocket room manager, JWT validation, snapshots, post-commit events | PowerShell client receives a `called` event |
| 4 | P5: ETA prediction using EWMA, range, and confidence | hand-calculated tests; ticket returns an estimate range |
| 5 | P6: Flutter foundation/auth (theme, EN/UR, router, Riverpod, Dio, secure storage) | app runs in Chrome (`flutter run -d chrome`) |
| 6 | P7: Flutter customer discovery, business detail, join, and ticket screen | join from Chrome, see in pgAdmin |
| 7 | P8: Flutter business dashboard, queue controls, walk-in, and services | run two Chrome windows: owner + customer |
| 8 | P9: Flutter WebSocket integration | owner taps Call next → customer screen updates without refresh |
| 9 | Accessibility mode + Urdu polish + basic stats | text scale 2.0 usable |
| 10 | Deployment + APK (Part 6) | works on Pixel 6 |
| 11 (v2) | Docker Compose → Redis → Celery → FCM, one at a time | |

# PART 6 – Deploy and APK
Suggested free setup (verify each service's current free terms first):
- **Database:** a free hosted PostgreSQL (e.g. Neon). Put its connection string in the host's environment variables; run `alembic upgrade head` once against it.
- **Backend:** a free web host that runs Python (e.g. Render). Start command: `uvicorn app.main:app --host 0.0.0.0 --port $PORT`. Free instances sleep when idle, so the first request after a pause is slow – open the app once before a demo.
- **Fallback for demo day:** run uvicorn on your laptop and expose it with a free Cloudflare Tunnel (gives an HTTPS URL).
- **APK:** `flutter build apk --release` → file `build\app\outputs\flutter-apk\app-release.apk` → send to the phone → allow "install unknown apps" for that file manager. Release builds block plain `http://`, so the API URL must be HTTPS.
- **Flutter Web:** `flutter build web` → upload `build/web` to a free static host (Cloudflare Pages / Firebase Hosting / GitHub Pages); allow its URL in the backend CORS list.
- **Emulator note:** the Android emulator reaches your PC at `http://10.0.2.2:8000`; Chrome uses `http://127.0.0.1:8000`.

# PART 7 – Later (v2): Docker, Redis, Celery
Learn them one at a time after v1 works: (1) Docker Compose with only PostgreSQL, (2) add Redis, (3) Celery worker sending notification jobs, (4) Celery Beat, (5) FCM. Each is one phase with its own tests; v1 code does not need rewriting.

## Verify v1 reminders

Reminder delivery is intentionally in-process and only reaches an app that is
open and connected. In Profile, enable **Reminders** and select one or more
times. Join a queue, then inspect `notification_jobs` in pgAdmin; queue
mutations cancel old PENDING rows and create rows with a new `schedule_version`.
The worker checks due rows every 30 seconds. FCM, Celery, and Redis are not
required or used in v1.

# PART 8 – Concepts in plain words
- **Walk-in ticket:** a person standing in the shop without the app. Staff taps "Add walk-in", types "Ali", and Ali gets a numbered ticket in the same line. Without it the app-line and real line would differ and app users would always jump ahead.
- **Queue session:** one working day of the queue. Open in the morning → session starts, numbers begin at 1. Close in the evening → session ends, leftover tickets expire. Next day = new session, numbering restarts, daily stats stay separate.
