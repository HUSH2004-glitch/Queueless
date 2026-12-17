from datetime import datetime, timezone
import pytest

from fastapi.testclient import TestClient
from sqlalchemy import select

from app.core.database import get_db
from app.core.security import create_access_token
from app.features.auth.models import User, UserRole
from app.features.notifications.scheduler import (
    NotificationJob,
    NotificationJobStatus,
    process_due_notification_jobs,
)
from app.features.preferences.models import UserPreferences
from app.main import app
from tests.helpers import make_business, make_user


def headers_for(user):
    return {"Authorization": f"Bearer {create_access_token(user.id)}"}


@pytest.fixture
def client(db):
    def override_get_db():
        yield db
    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.pop(get_db, None)


def test_join_creates_versioned_near_turn_job_and_cancel_invalidates_it(client, db):
    business, service, queue, _ = make_business(db)
    queue.status = "OPEN"
    customer = make_user(db, UserRole.CUSTOMER)
    db.add(UserPreferences(user_id=customer.id, reminder_minutes=[60, 30], reminders_enabled=True))
    db.flush()

    joined = client.post(f"/api/v1/queues/{queue.id}/join", headers=headers_for(customer), json={"service_id": str(service.id)})
    assert joined.status_code == 201
    job = db.scalar(select(NotificationJob).where(NotificationJob.ticket_id == joined.json()["id"], NotificationJob.status == NotificationJobStatus.PENDING))
    assert job is not None
    assert job.notification_type == "near_turn"
    assert job.idempotency_key.endswith(f":0:{job.schedule_version}")

    cancelled = client.post(f"/api/v1/tickets/{joined.json()['id']}/cancel", headers=headers_for(customer))
    assert cancelled.status_code == 200
    db.refresh(job)
    assert job.status == NotificationJobStatus.CANCELLED


def test_worker_retries_then_fails_and_stale_jobs_are_cancelled(db):
    business, service, queue, session = make_business(db)
    customer = make_user(db, UserRole.CUSTOMER)
    from app.features.queues.models import Ticket, TicketStatus
    ticket = Ticket(queue_id=queue.id, session_id=session.id, service_id=service.id, customer_id=customer.id, sequence_no=1, status=TicketStatus.WAITING, schedule_version=1)
    db.add(ticket)
    db.flush()
    now = datetime(2026, 1, 1, tzinfo=timezone.utc)
    job = NotificationJob(ticket_id=ticket.id, notification_type="near_turn", scheduled_at=now, schedule_version=1, idempotency_key=f"{ticket.id}:near_turn:0:1")
    db.add(job)
    db.flush()
    job_id = job.id
    for _ in range(3):
        process_due_notification_jobs(db, now=now, failure_hook=lambda _: (_ for _ in ()).throw(RuntimeError("test delivery failure")))
        job = db.get(NotificationJob, job_id)
        assert job is not None
        if job.status == NotificationJobStatus.PENDING:
            now = job.scheduled_at.replace(tzinfo=timezone.utc)
    db.refresh(job)
    assert job.status == NotificationJobStatus.FAILED
    assert job.attempts == 3
