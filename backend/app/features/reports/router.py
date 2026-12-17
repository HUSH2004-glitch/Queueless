"""HTTP endpoints for reporter-owned reports and conversation replies."""
from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.features.auth.deps import require_roles
from app.features.auth.models import User, UserRole
from app.features.reports.schemas import (
    ReportCreate,
    ReportPage,
    ReportRead,
    ReporterMessageCreate,
)
from app.features.reports.service import (
    add_reporter_message,
    create_report,
    get_report_for_reporter,
    list_reporter_reports,
)

router = APIRouter(tags=["reports"])
_REPORTER_ROLES = (UserRole.CUSTOMER, UserRole.BUSINESS_OWNER)


@router.post(
    "/reports",
    response_model=ReportRead,
    status_code=status.HTTP_201_CREATED,
)
def post_report(
    request: ReportCreate,
    reporter: User = Depends(require_roles(*_REPORTER_ROLES)),
    db: Session = Depends(get_db),
) -> ReportRead:
    """Create a report and notify the admins in the same transaction."""
    return create_report(db, reporter, request)


@router.get("/reports/mine", response_model=ReportPage)
def get_my_reports(
    reporter: User = Depends(require_roles(*_REPORTER_ROLES)),
    db: Session = Depends(get_db),
    limit: Annotated[int, Query(ge=1, le=100)] = 20,
    offset: Annotated[int, Query(ge=0)] = 0,
) -> ReportPage:
    """Return a paginated list scoped to the authenticated reporter."""
    return list_reporter_reports(db, reporter.id, limit, offset)


@router.get("/reports/{report_id}", response_model=ReportRead)
def get_report(
    report_id: UUID,
    reporter: User = Depends(require_roles(*_REPORTER_ROLES)),
    db: Session = Depends(get_db),
) -> ReportRead:
    """Return one of the caller's reports without internal admin notes."""
    return get_report_for_reporter(db, report_id, reporter.id)


@router.post(
    "/reports/{report_id}/messages",
    response_model=ReportRead,
    status_code=status.HTTP_201_CREATED,
)
def post_report_message(
    report_id: UUID,
    request: ReporterMessageCreate,
    reporter: User = Depends(require_roles(*_REPORTER_ROLES)),
    db: Session = Depends(get_db),
) -> ReportRead:
    """Let the reporter reply while a report is OPEN or IN_REVIEW."""
    return add_reporter_message(db, report_id, reporter, request)
