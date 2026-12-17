# QueueLess

### Join the queue from anywhere. Run it with confidence.

QueueLess is a bilingual virtual waiting-room platform for customers, business owners, and administrators. Customers can join a queue without standing in line, owners can run live queues from a focused dashboard, and admins can keep the platform healthy.

> **Current status:** v1 is built with Flutter, FastAPI, PostgreSQL, and WebSockets. Redis, Celery, FCM, and Docker are intentionally reserved for v2.

## Why QueueLess?

- **Less waiting:** join remotely and keep your place from your phone.
- **Honest estimates:** see position, estimated wait, and live status changes.
- **Three focused experiences:** customer, owner, and admin workflows in one product.
- **Built for real people:** English + Urdu, RTL layouts, dark/light themes, and an accessibility Simple mode.
- **Live by design:** queue changes stream through WebSockets so screens stay current.

## What works today

### Customers

- Discover businesses and services.
- Join, monitor, and leave queues.
- View position, estimated wait, ticket status, and reminder state.
- Receive in-app updates and submit reports.

### Business owners

- Manage a bilingual business profile and services.
- Start, pause, resume, call, complete, cancel, and mark no-shows.
- Handle walk-ins while positions remain derived from queue state.
- Operate a responsive owner deck on phone and web.

### Administrators

- Responsive admin shell: bottom navigation on phones and a navigation rail on wide screens.
- Overview metrics, users, businesses, reports, audit log, announcements, and settings.
- Verify businesses and suspend/reactivate accounts with reasons.
- Protect admin routes in the router and enforce authorization in the backend.

### Localization and accessibility

- English and natural Urdu translations with matching ARB keys.
- RTL mirroring, Urdu typography, localized dates, statuses, categories, and notifications.
- Light, dark, system, and Simple display modes.
- Simple mode provides flat high-contrast surfaces, larger touch targets, reduced motion, plain-language queue readouts, and larger text.
- Accessibility preferences work before login and synchronize after login.

## Product architecture

```text
Flutter Android + Web
          │
          ├── HTTPS REST + WebSockets
          ▼
FastAPI application
          │
          ▼
PostgreSQL
```

## Technology

| Layer | Tools |
| --- | --- |
| Client | Flutter, Riverpod, Dio, go_router, shared_preferences, flutter_tts |
| API | FastAPI, Pydantic, SQLAlchemy 2, Alembic |
| Data | PostgreSQL |
| Realtime | FastAPI WebSocket rooms with an in-process v1 design |
| Quality | Flutter widget/golden tests, backend pytest, analyzer and localization checks |

## Repository layout

```text
backend/                 FastAPI service, migrations, and backend tests
mobile/                  Flutter Android/Web application and widget tests
docs/                    Architecture, API, design, accessibility, and QA notes
plan.md                  Living implementation status and next task
```

## Run locally on Windows

### 1. Start the backend

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
# Edit .env with your local PostgreSQL connection details.
.\.venv\Scripts\alembic.exe upgrade head
.\.venv\Scripts\python.exe -m uvicorn app.main:app --reload
```

Backend URLs:

- API docs: `http://127.0.0.1:8000/docs`
- Health check: `http://127.0.0.1:8000/health`

### 2. Start Flutter

```powershell
cd ..\mobile
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

For a physical Android device, use the host machine's LAN IP instead of `127.0.0.1` and make sure the device can reach the backend.

## Test and validate

```powershell
# From backend/
.\.venv\Scripts\python.exe -m pytest -q

# From mobile/
flutter test
flutter analyze
```

Backend tests use a real PostgreSQL test database. Set `TEST_DATABASE_URL` before running them, for example:

```powershell
$env:TEST_DATABASE_URL="postgresql+psycopg://postgres:PASSWORD@localhost:5432/queueless_test"
```

The latest implementation notes and verified test results are tracked in [plan.md](plan.md) and [docs/accessibility.md](docs/accessibility.md).

## Documentation

- [Developer guide](docs/dev-guide.md) — setup, commands, and troubleshooting.
- [Architecture](docs/architecture.md) — domain rules and system boundaries.
- [API reference](docs/api.md) — endpoint contracts and authentication.
- [Design system](docs/design-system.md) — visual language and reusable components.
- [Accessibility](docs/accessibility.md) — supported behavior and test evidence.
- [Glossary](docs/glossary.md) — product terminology in English and Urdu.
- [UI test matrix](docs/ui-test-matrix.md) — screen and state coverage.
- [Implementation plan](plan.md) — current status and exact next task.

## Roadmap

### v1 — the foundation

- Customer discovery and queue journeys.
- Owner queue operations and live updates.
- Reports, admin workflows, audit logging, localization, reminders, and accessibility foundations.

### v2 — scale and reach

- Redis-backed realtime and queue infrastructure.
- Celery-compatible background workers.
- FCM push notifications when the app is closed.
- Docker Compose deployment, analytics, and production hardening.

## Contributing

1. Read [AGENTS.md](AGENTS.md), [plan.md](plan.md), and [docs/architecture.md](docs/architecture.md).
2. Keep changes inside the feature-based backend and Flutter structure.
3. Put every user-facing string in both English and Urdu ARB files.
4. Add focused tests for new states, permissions, accessibility, and RTL behavior.
5. Run the relevant backend and Flutter checks before opening a pull request.

## License and assets

This repository is under active development. Review the repository license and asset usage terms before redistributing the application or design materials.

---

**QueueLess — your place in line, without standing in line.**
