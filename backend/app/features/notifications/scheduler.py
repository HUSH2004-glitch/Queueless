"""In-process reminder scheduling and delivery.

The public functions are intentionally small and synchronous. A future Celery
worker can call ``process_due_notification_jobs`` without changing scheduling
or idempotency rules.
"""
from datetime import datetime, timedelta, timezone
from enum import Enum
from typing import Callable
import uuid

from sqlalchemy import DateTime, Enum as SqlEnum, ForeignKey, Index, Integer, String, Text, func, select, update
from sqlalchemy.orm import Mapped, Session, mapped_column

from app.core.database import Base
from app.features.notifications.service import NotificationType, create_notification
from app.features.notifications.schemas import NotificationRead
from app.features.preferences.models import UserPreferences
from app.features.queues.models import ACTIVE_TICKET_STATUSES, Ticket, TicketStatus
from app.features.prediction.service import estimate_ticket_etas
from app.features.realtime.publisher import publish_user_notification


class NotificationJobStatus(str, Enum):
    PENDING = "PENDING"
    SENT = "SENT"
    CANCELLED = "CANCELLED"
    FAILED = "FAILED"


class NotificationJob(Base):
    """A versioned reminder delivery record owned by one ticket."""

    __tablename__ = "notification_jobs"
    __table_args__ = (Index("ix_notification_jobs_status_scheduled_at", "status", "scheduled_at"),)

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    ticket_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("tickets.id", ondelete="CASCADE"), nullable=False, index=True)
    notification_type: Mapped[str] = mapped_column(String(40), nullable=False)
    scheduled_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False, index=True)
    status: Mapped[NotificationJobStatus] = mapped_column(SqlEnum(NotificationJobStatus, native_enum=False, length=12), nullable=False, default=NotificationJobStatus.PENDING, server_default="PENDING")
    schedule_version: Mapped[int] = mapped_column(Integer, nullable=False)
    attempts: Mapped[int] = mapped_column(Integer, nullable=False, default=0, server_default="0")
    idempotency_key: Mapped[str] = mapped_column(String(180), nullable=False, unique=True)
    last_error: Mapped[str | None] = mapped_column(Text)
    sent_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False, server_default=func.now())


def schedule_queue_reminders(db: Session, queue_id: uuid.UUID, now: datetime | None = None) -> None:
    """Recompute all active-ticket reminders after a queue mutation."""
    current = now or datetime.now(timezone.utc)
    all_tickets = db.scalars(select(Ticket).where(Ticket.queue_id == queue_id).order_by(Ticket.sequence_no)).all()
    if not all_tickets:
        return
    ticket_ids = [ticket.id for ticket in all_tickets]
    db.execute(update(NotificationJob).where(NotificationJob.ticket_id.in_(ticket_ids), NotificationJob.status == NotificationJobStatus.PENDING).values(status=NotificationJobStatus.CANCELLED))
    tickets = [ticket for ticket in all_tickets if ticket.status in ACTIVE_TICKET_STATUSES]
    if not tickets:
        return
    for ticket in tickets:
        ticket.schedule_version += 1
    db.flush()
    waiting = [ticket for ticket in tickets if ticket.status == TicketStatus.WAITING and ticket.customer_id is not None]
    if not waiting:
        return
    estimates = estimate_ticket_etas(db, waiting, now=current)
    preferences = {prefs.user_id: prefs for prefs in db.scalars(select(UserPreferences).where(UserPreferences.user_id.in_([ticket.customer_id for ticket in waiting]))).all()}
    for ticket in waiting:
        prefs = preferences.get(ticket.customer_id)
        reminder_minutes = [60, 30] if prefs is None else prefs.reminder_minutes
        reminders_enabled = True if prefs is None else prefs.reminders_enabled
        if not reminders_enabled:
            continue
        eta = estimates.get(ticket.id)
        if eta is None:
            continue
        minutes = sorted(set(reminder_minutes), reverse=True)
        immediate = eta.estimate_min <= min(minutes)
        if immediate:
            _insert_job(db, ticket, NotificationType.NEAR_TURN, 0, current)
            continue
        for reminder_minutes in minutes:
            scheduled_at = current + timedelta(minutes=eta.estimate_min - reminder_minutes)
            if scheduled_at <= current:
                _insert_job(db, ticket, NotificationType.NEAR_TURN, 0, current)
                break
            _insert_job(db, ticket, NotificationType.REMINDER, reminder_minutes, scheduled_at)


def _insert_job(db: Session, ticket: Ticket, notification_type: NotificationType, minutes: int, scheduled_at: datetime) -> None:
    db.add(NotificationJob(ticket_id=ticket.id, notification_type=notification_type.value, scheduled_at=scheduled_at, schedule_version=ticket.schedule_version, idempotency_key=f"{ticket.id}:{notification_type.value}:{minutes}:{ticket.schedule_version}"))


def process_due_notification_jobs(db: Session, now: datetime | None = None, batch_size: int = 100, failure_hook: Callable[[NotificationJob], None] | None = None) -> int:
    """Claim and deliver one due batch; row locks make two workers send once."""
    current = now or datetime.now(timezone.utc)
    jobs = db.scalars(select(NotificationJob).where(NotificationJob.status == NotificationJobStatus.PENDING, NotificationJob.scheduled_at <= current).order_by(NotificationJob.scheduled_at, NotificationJob.id).limit(batch_size).with_for_update(skip_locked=True)).all()
    sent = 0
    for job in jobs:
        ticket = db.get(Ticket, job.ticket_id)
        if ticket is None or ticket.status != TicketStatus.WAITING or ticket.schedule_version != job.schedule_version or ticket.customer_id is None:
            job.status = NotificationJobStatus.CANCELLED
            continue
        try:
            with db.begin_nested():
                if failure_hook is not None:
                    failure_hook(job)
                notification_type = NotificationType(job.notification_type)
                params = {"ticket_id": str(ticket.id), "queue_id": str(ticket.queue_id), "ticket_number": ticket.sequence_no}
                if notification_type == NotificationType.REMINDER:
                    params["reminder_minutes"] = int(job.idempotency_key.split(":")[-2])
                notification = create_notification(db, ticket.customer_id, notification_type, params)
                db.flush()
                message = NotificationRead.model_validate(notification).model_dump(mode="json")
                job.status = NotificationJobStatus.SENT
                job.sent_at = current
            db.commit()
            publish_user_notification(ticket.customer_id, message)
            sent += 1
        except Exception as error:
            job = db.get(NotificationJob, job.id)
            if job is None:
                continue
            job.attempts += 1
            job.last_error = str(error)[:2000]
            if job.attempts >= 3:
                job.status = NotificationJobStatus.FAILED
            else:
                job.scheduled_at = current + timedelta(seconds=30 * (2 ** job.attempts))
            db.commit()
    return sent
