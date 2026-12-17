"""Validated API payloads and responses for user reports."""
from datetime import datetime
from typing import Literal
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator


ReportCategory = Literal["COMPLAINT", "QUERY", "BUG", "SUGGESTION"]
ReportStatus = Literal["OPEN", "IN_REVIEW", "RESOLVED", "REJECTED"]


class ReportCreate(BaseModel):
    """Public fields for a new report."""

    model_config = ConfigDict(extra="forbid")

    category: ReportCategory
    subject: str = Field(min_length=1, max_length=120)
    description: str = Field(min_length=1, max_length=2000)
    related_business_id: UUID | None = None
    related_ticket_id: UUID | None = None

    @field_validator("subject", "description")
    @classmethod
    def strip_required_text(cls, value: str) -> str:
        value = value.strip()
        if not value:
            raise ValueError("Text cannot be blank")
        return value


class ReportMessageBody(BaseModel):
    """Validated message text shared by reporter and admin payloads."""

    model_config = ConfigDict(extra="forbid")

    body: str = Field(min_length=1, max_length=2000)
    @field_validator("body")
    @classmethod
    def strip_body(cls, value: str) -> str:
        value = value.strip()
        if not value:
            raise ValueError("Message cannot be blank")
        return value


class ReporterMessageCreate(ReportMessageBody):
    """A reporter reply, which can never be marked as an internal note."""


class ReportMessageRead(BaseModel):
    """A message visible to the requesting report participant."""

    model_config = ConfigDict(from_attributes=True)

    id: UUID
    report_id: UUID
    author_id: UUID
    body: str
    is_internal_note: bool
    created_at: datetime


class ReportRead(BaseModel):
    """One report with only the messages allowed for its requesting role."""

    model_config = ConfigDict(from_attributes=True)

    id: UUID
    reporter_id: UUID
    category: ReportCategory
    subject: str
    description: str
    related_business_id: UUID | None
    related_ticket_id: UUID | None
    status: ReportStatus
    assigned_admin_id: UUID | None
    created_at: datetime
    updated_at: datetime
    resolved_at: datetime | None
    messages: list[ReportMessageRead] = Field(default_factory=list)


class ReportPage(BaseModel):
    """A bounded page of reports and the total filtered result count."""

    items: list[ReportRead]
    total: int
    limit: int
    offset: int


