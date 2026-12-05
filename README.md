# QueueLess – The Virtual Waiting Room

Mobile-first virtual queue app: customers join a business's queue from their phone; the business runs the queue from its phone.

**Locked stack:** Flutter (Android + Web) · FastAPI · PostgreSQL + SQLAlchemy + Alembic · WebSockets · FCM · (later: Redis, Celery, Docker Compose) · Git/GitHub
**Version 1 (MVP) deliberately excludes Redis, Celery, Docker** – added in v2 (owner decision, D-018).

## Quick start (Windows 10, PowerShell)
Full guide: `docs/dev-guide.md`.
```powershell
cd backend
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
copy .env.example .env        # then edit DATABASE_URL with your pgAdmin password
alembic upgrade head          # creates all tables
uvicorn app.main:app --reload # http://127.0.0.1:8000/docs
```
Tests: `$env:TEST_DATABASE_URL="postgresql+psycopg://postgres:PASSWORD@localhost:5432/queueless_test"; python -m pytest -q`

## Docs
plan.md (living status) · docs/dev-guide.md · architecture · database · api · testing · decisions · schedule
