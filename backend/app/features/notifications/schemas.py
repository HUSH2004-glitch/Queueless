"""Request and response models for persisted user notifications."""
from datetime import datetime
from typing import Any
from uuid import UUID

from pydantic import BaseModel, ConfigDict


class NotificationRead(BaseModel):
    """A language-neutral notification; clients translate its keys."""

    model_config = ConfigDict(from_attributes=True)

    id: UUID
    user_id: UUID
    type: str
    title_key: str
    body_key: str
    params: dict[str, Any]
    read_at: datetime | None
    created_at: datetime


class NotificationPage(BaseModel):
    """One bounded page of notifications, newest first."""

    items: list[NotificationRead]
    total: int
    limit: int
    offset: int


class UnreadCountRead(BaseModel):
    unread_count: int


class MarkAllReadResult(BaseModel):
    marked_read: int
