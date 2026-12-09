"""Request and response models for queue operations and tickets."""
from datetime import datetime
from typing import TypedDict
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, field_validator

from app.features.prediction.schemas import EtaEstimate
from app.features.queues.models import QueueStatus, TicketStatus


class PublicQueueSnapshot(TypedDict):
    """Queue fields safe to send to every authenticated WebSocket client."""

    status: str
    now_serving: int | None
    waiting_count: int
    version: int


class JoinRequest(BaseModel):
    """Service selected by a registered customer joining a queue."""

    service_id: UUID


class WalkInRequest(BaseModel):
    """Customer name and service entered by a business owner for a walk-in."""

    name: str = Field(min_length=1, max_length=120)
    service_id: UUID

    @field_validator("name")
    @classmethod
    def validate_name(cls, value: str) -> str:
        value = value.strip()
        if not value:
            raise ValueError("Walk-in name cannot be blank")
        return value


class TicketRead(BaseModel):
    """Ticket details with position derived from active tickets in its session."""

    model_config = ConfigDict(from_attributes=True)

    id: UUID
    queue_id: UUID
    session_id: UUID
    service_id: UUID
    customer_id: UUID | None
    walkin_name: str | None
    sequence_no: int
    status: TicketStatus
    qr_ref: UUID
    joined_at: datetime
    called_at: datetime | None
    serving_at: datetime | None
    completed_at: datetime | None
    ahead: int = 0
    position: int | None = None
    eta: EtaEstimate | None = None


class QueueStateRead(BaseModel):
    """Queue state returned by queue-control operations."""

    id: UUID
    business_id: UUID
    status: QueueStatus
    version: int
    session_id: UUID | None


class QueueDashboard(BaseModel):
    """Owner view of the current or most recently closed queue session."""

    queue_id: UUID
    business_id: UUID
    status: QueueStatus
    version: int
    session_id: UUID | None
    now_serving: TicketRead | None
    waiting_list: list[TicketRead]
    tickets: list[TicketRead]
    waiting_count: int
    called_count: int
    serving_count: int
    total_count: int
