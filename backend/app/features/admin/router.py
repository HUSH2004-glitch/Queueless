"""Admin-only HTTP endpoints for report triage and conversation management."""
from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.features.admin.schemas import (
    AdminReason,
    AdminVerifyUpdate,
    AdminReportMessageCreate,
    AdminReportUpdate,
)
from app.features.auth.deps import require_roles
from app.features.auth.models import User, UserRole
from app.features.reports.schemas import (
    ReportCategory,
    ReportMessageRead,
    ReportPage,
    ReportRead,
    ReportStatus,
)
from app.features.admin.service import (
    add_admin_report_message,
    get_admin_report,
    list_reports_for_admin,
    update_report_as_admin,
    get_admin_overview, list_admin_users, set_user_suspension,
    list_admin_businesses, update_business_admin, list_audit_logs,
)

router = APIRouter(tags=["admin"])


@router.get("/admin/overview")
def admin_overview(admin: User = Depends(require_roles(UserRole.ADMIN)), db: Session = Depends(get_db)):
    return get_admin_overview(db)


@router.get("/admin/users")
def admin_users(search: Annotated[str | None, Query(max_length=120)] = None, limit: int = Query(50, ge=1, le=100), offset: int = Query(0, ge=0), admin: User = Depends(require_roles(UserRole.ADMIN)), db: Session = Depends(get_db)):
    return list_admin_users(db, search=search, limit=limit, offset=offset)


@router.patch("/admin/users/{user_id}")
def admin_user_action(user_id: UUID, request: AdminReason, suspended: bool = Query(...), admin: User = Depends(require_roles(UserRole.ADMIN)), db: Session = Depends(get_db)):
    return set_user_suspension(db, actor=admin, user_id=user_id, suspended=suspended, reason=request.reason)


@router.get("/admin/businesses")
def admin_businesses(search: Annotated[str | None, Query(max_length=120)] = None, limit: int = Query(50, ge=1, le=100), offset: int = Query(0, ge=0), admin: User = Depends(require_roles(UserRole.ADMIN)), db: Session = Depends(get_db)):
    return list_admin_businesses(db, search=search, limit=limit, offset=offset)


@router.patch("/admin/businesses/{business_id}")
def admin_business_action(business_id: UUID, request: AdminReason, suspended: bool | None = Query(None), admin: User = Depends(require_roles(UserRole.ADMIN)), db: Session = Depends(get_db), verified: bool | None = Query(None)):
    return update_business_admin(db, actor=admin, business_id=business_id, suspended=suspended, verified=verified, reason=request.reason)


@router.get("/admin/audit")
def admin_audit(limit: int = Query(100, ge=1, le=200), offset: int = Query(0, ge=0), admin: User = Depends(require_roles(UserRole.ADMIN)), db: Session = Depends(get_db)):
    return list_audit_logs(db, limit=limit, offset=offset)


@router.get("/admin/reports", response_model=ReportPage)
def get_admin_reports(
    admin: User = Depends(require_roles(UserRole.ADMIN)),
    db: Session = Depends(get_db),
    report_status: ReportStatus | None = Query(default=None, alias="status"),
    category: ReportCategory | None = None,
    search: Annotated[str | None, Query(max_length=120)] = None,
    limit: Annotated[int, Query(ge=1, le=100)] = 20,
    offset: Annotated[int, Query(ge=0)] = 0,
) -> ReportPage:
    """Filter and paginate reports for administrators."""
    return list_reports_for_admin(
        db,
        report_status=report_status,
        category=category,
        search=search,
        limit=limit,
        offset=offset,
    )


@router.get("/admin/reports/{report_id}", response_model=ReportRead)
def get_admin_report_detail(
    report_id: UUID,
    admin: User = Depends(require_roles(UserRole.ADMIN)),
    db: Session = Depends(get_db),
) -> ReportRead:
    """Return a report and its internal notes to administrators."""
    return get_admin_report(db, report_id)


@router.patch("/admin/reports/{report_id}", response_model=ReportRead)
def patch_admin_report(
    report_id: UUID,
    request: AdminReportUpdate,
    admin: User = Depends(require_roles(UserRole.ADMIN)),
    db: Session = Depends(get_db),
) -> ReportRead:
    """Change report status or assignment while recording an audit event."""
    return update_report_as_admin(db, report_id, admin, request)


@router.post(
    "/admin/reports/{report_id}/messages",
    response_model=ReportMessageRead,
    status_code=status.HTTP_201_CREATED,
)
def post_admin_report_message(
    report_id: UUID,
    request: AdminReportMessageCreate,
    admin: User = Depends(require_roles(UserRole.ADMIN)),
    db: Session = Depends(get_db),
) -> ReportMessageRead:
    """Add an audited public admin reply or a private internal note."""
    return add_admin_report_message(db, report_id, admin, request)
