"""Validated API payloads for administrator report actions."""
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, model_validator

from app.features.reports.schemas import ReportMessageBody, ReportStatus


class AdminReportUpdate(BaseModel):
    """Optional report status and assignment changes."""

    model_config = ConfigDict(extra="forbid")

    status: ReportStatus | None = None
    assigned_admin_id: UUID | None = None

    @model_validator(mode="after")
    def require_update(self) -> "AdminReportUpdate":
        if not self.model_fields_set:
            raise ValueError("Provide a status or assigned_admin_id")
        if (
            self.status is None
            and "assigned_admin_id" not in self.model_fields_set
        ):
            raise ValueError("Provide a non-null status or assigned_admin_id")
        return self


class AdminReportMessageCreate(ReportMessageBody):
    """An admin message, optionally hidden from the reporter."""

    is_internal_note: bool = False


class AdminReason(BaseModel):
    reason: str = Field(min_length=1, max_length=500)


class AdminVerifyUpdate(BaseModel):
    is_verified: bool

