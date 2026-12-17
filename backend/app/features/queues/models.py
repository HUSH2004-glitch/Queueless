import enum
import uuid
from datetime import datetime

from sqlalchemy import (BigInteger, CheckConstraint, DateTime, Enum, ForeignKey,
                        Index, Integer, String, UniqueConstraint, func, text)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


class QueueStatus(str, enum.Enum):
    CLOSED = "CLOSED"
    OPEN = "OPEN"
    PAUSED = "PAUSED"


class TicketStatus(str, enum.Enum):
    WAITING = "WAITING"
    CALLED = "CALLED"
    SERVING = "SERVING"
    COMPLETED = "COMPLETED"
    CANCELLED = "CANCELLED"
    NO_SHOW = "NO_SHOW"
    EXPIRED = "EXPIRED"


# A ticket in one of these statuses still occupies a place in the line.
ACTIVE_TICKET_STATUSES = (
    TicketStatus.WAITING,
    TicketStatus.CALLED,
    TicketStatus.SERVING,
)


class Queue(Base):
    """The line of a business. MVP: exactly one queue per business."""

    __tablename__ = "queues"

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    # UNIQUE = one queue per business (relaxed later for multiple counters).
    business_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("businesses.id", ondelete="RESTRICT"), unique=True
    )
    status: Mapped[QueueStatus] = mapped_column(
        Enum(QueueStatus, native_enum=False, create_constraint=True, length=10), default=QueueStatus.CLOSED
    )
    # Increases on every change. Clients use it to ignore stale/duplicate events.
    version: Mapped[int] = mapped_column(Integer, default=0)

    sessions: Mapped[list["QueueSession"]] = relationship(back_populates="queue")


class QueueSession(Base):
    """One open->close period ("a business day") of a queue."""

    __tablename__ = "queue_sessions"
    __table_args__ = (
        # At most ONE open session per queue: unique only among rows where closed_at IS NULL.
        Index("uq_one_open_session_per_queue", "queue_id", unique=True,
              postgresql_where=text("closed_at IS NULL")),
    )

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    queue_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("queues.id", ondelete="RESTRICT"), index=True
    )
    opened_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )
    closed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    # The next ticket number to hand out. Incremented under a row lock.
    next_sequence: Mapped[int] = mapped_column(Integer, default=1)

    queue: Mapped[Queue] = relationship(back_populates="sessions")


class Ticket(Base):
    """A place in the line. Position is NOT stored; it is derived from sequence_no."""

    __tablename__ = "tickets"
    __table_args__ = (
        UniqueConstraint("session_id", "sequence_no", name="uq_ticket_sequence_per_session"),
        # Either a registered customer or a typed walk-in name must exist.
        CheckConstraint("customer_id IS NOT NULL OR walkin_name IS NOT NULL",
                        name="ck_ticket_has_owner"),
        # A customer may hold only one active ticket per queue.
        Index("uq_active_ticket_per_customer", "queue_id", "customer_id", unique=True,
              postgresql_where=text(
                  "customer_id IS NOT NULL AND status IN ('WAITING','CALLED','SERVING')")),
        Index("ix_ticket_line", "session_id", "status", "sequence_no"),
    )

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    queue_id: Mapped[uuid.UUID] = mapped_column(ForeignKey("queues.id", ondelete="RESTRICT"))
    session_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("queue_sessions.id", ondelete="RESTRICT"))
    service_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("services.id", ondelete="RESTRICT"))
    # NULL for walk-in customers who have no account.
    customer_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="RESTRICT"), index=True)
    walkin_name: Mapped[str | None] = mapped_column(String(120))
    sequence_no: Mapped[int] = mapped_column(Integer)
    status: Mapped[TicketStatus] = mapped_column(
        Enum(TicketStatus, native_enum=False, create_constraint=True, length=12), default=TicketStatus.WAITING)
    # Incremented whenever the queue ETA changes so pending reminders become stale.
    schedule_version: Mapped[int] = mapped_column(Integer, nullable=False, default=0, server_default=text("0"))
    # Opaque id for QR codes (contains no personal data).
    qr_ref: Mapped[uuid.UUID] = mapped_column(unique=True, default=uuid.uuid4)
    joined_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now())
    called_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    serving_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    completed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))


class QueueEvent(Base):
    """Append-only audit log of everything that happens in a queue."""

    __tablename__ = "queue_events"

    id: Mapped[int] = mapped_column(BigInteger, primary_key=True, autoincrement=True)
    queue_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("queues.id", ondelete="RESTRICT"), index=True)
    ticket_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("tickets.id", ondelete="RESTRICT"))
    event_type: Mapped[str] = mapped_column(String(40))
    from_status: Mapped[str | None] = mapped_column(String(12))
    to_status: Mapped[str | None] = mapped_column(String(12))
    actor_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="RESTRICT"))
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now())


class ServiceRecord(Base):
    """Actual measured duration of a finished service. Feeds the ETA model."""

    __tablename__ = "service_records"

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    ticket_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("tickets.id", ondelete="RESTRICT"), unique=True)
    service_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("services.id", ondelete="RESTRICT"), index=True)
    queue_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("queues.id", ondelete="RESTRICT"), index=True)
    started_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    ended_at: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    duration_sec: Mapped[int] = mapped_column(Integer)
    waited_sec: Mapped[int] = mapped_column(Integer)
