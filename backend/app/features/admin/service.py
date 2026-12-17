"""Administrative report triage, assignment, replies, and audit history."""
from datetime import datetime, timezone
from uuid import UUID

from fastapi import HTTPException, status
from sqlalchemy import func, or_, select
from sqlalchemy.orm import Session

from app.features.admin.models import AuditLog
from app.features.admin.schemas import AdminReportMessageCreate, AdminReportUpdate
from app.features.auth.models import User, UserRole
from app.features.businesses.models import Business
from app.features.queues.models import Queue, Ticket, TicketStatus
from app.features.notifications.models import Notification
from app.features.notifications.service import (
    NotificationType,
    commit_and_publish_notifications,
    create_notification,
)
from app.features.reports.models import Report, ReportMessage
from app.features.reports.schemas import (
    ReportCategory,
    ReportMessageRead,
    ReportPage,
    ReportRead,
    ReportStatus,
)
from app.features.reports.service import read_report_for_admin

_VALID_TRANSITIONS: dict[str, set[str]] = {
    "OPEN": {"IN_REVIEW", "RESOLVED", "REJECTED"},
    "IN_REVIEW": {"OPEN", "RESOLVED", "REJECTED"},
    "RESOLVED": {"IN_REVIEW"},
    "REJECTED": {"IN_REVIEW"},
}
_CLOSED_STATUSES = {"RESOLVED", "REJECTED"}


def get_admin_overview(db: Session) -> dict[str, int | list[dict[str, object]]]:
    """Return current operational counts and the latest audit entries."""
    return {
        "users": db.scalar(select(func.count()).select_from(User)) or 0,
        "businesses": db.scalar(select(func.count()).select_from(Business)) or 0,
        "active_queues": db.scalar(select(func.count()).select_from(Queue).where(Queue.status != "CLOSED")) or 0,
        "open_reports": db.scalar(select(func.count()).select_from(Report).where(Report.status.in_(["OPEN", "IN_REVIEW"]))) or 0,
        "tickets_today": db.scalar(select(func.count()).select_from(Ticket).where(func.date(Ticket.created_at) == func.current_date())) or 0,
        "latest_audit": [
            {
                "id": str(entry.id), "action": entry.action,
                "target_type": entry.target_type, "reason": entry.reason,
                "created_at": entry.created_at.isoformat(),
            }
            for entry in db.scalars(select(AuditLog).order_by(AuditLog.created_at.desc()).limit(8)).all()
        ],
    }


def list_admin_users(db: Session, *, search: str | None, limit: int, offset: int) -> dict[str, object]:
    statement = select(User)
    query = search.strip() if search else ""
    if query:
        term = f"%{query}%"
        statement = statement.where(or_(User.email.ilike(term), User.full_name.ilike(term)))
    items = db.scalars(statement.order_by(User.created_at.desc()).limit(limit).offset(offset)).all()
    return {"items": [_user_payload(user) for user in items], "total": db.scalar(select(func.count()).select_from(statement.subquery())) or 0}


def _user_payload(user: User) -> dict[str, object]:
    return {"id": str(user.id), "full_name": user.full_name, "email": user.email, "role": user.role.value, "is_active": user.is_active, "suspended_at": user.suspended_at.isoformat() if user.suspended_at else None, "suspended_reason": user.suspended_reason}


def set_user_suspension(db: Session, *, actor: User, user_id: UUID, suspended: bool, reason: str) -> dict[str, object]:
    user = db.scalar(select(User).where(User.id == user_id).with_for_update())
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")
    if user.id == actor.id or user.role == UserRole.ADMIN:
        raise HTTPException(status_code=403, detail="This user cannot be changed")
    user.is_active = not suspended
    user.suspended_at = datetime.now(timezone.utc) if suspended else None
    user.suspended_reason = reason if suspended else None
    db.add(AuditLog(actor_id=actor.id, action="USER_SUSPENDED" if suspended else "USER_REACTIVATED", target_type="user", target_id=user.id, reason=reason, details={"suspended": suspended}))
    db.commit()
    db.refresh(user)
    return _user_payload(user)


def list_admin_businesses(db: Session, *, search: str | None, limit: int, offset: int) -> dict[str, object]:
    statement = select(Business)
    query = search.strip() if search else ""
    if query:
        statement = statement.where(Business.name.ilike(f"%{query}%"))
    items = db.scalars(statement.order_by(Business.created_at.desc()).limit(limit).offset(offset)).all()
    return {"items": [_business_payload(item) for item in items], "total": db.scalar(select(func.count()).select_from(statement.subquery())) or 0}


def _business_payload(business: Business) -> dict[str, object]:
    return {"id": str(business.id), "name": business.name, "category": business.category.value, "address": business.address, "owner_id": str(business.owner_id), "is_active": business.is_active, "is_verified": business.is_verified, "suspended_at": business.suspended_at.isoformat() if business.suspended_at else None, "suspended_reason": business.suspended_reason}


def update_business_admin(db: Session, *, actor: User, business_id: UUID, suspended: bool | None = None, verified: bool | None = None, reason: str = "Admin update") -> dict[str, object]:
    business = db.scalar(select(Business).where(Business.id == business_id).with_for_update())
    if business is None:
        raise HTTPException(status_code=404, detail="Business not found")
    if suspended is not None:
        business.is_active = not suspended
        business.suspended_at = datetime.now(timezone.utc) if suspended else None
        business.suspended_reason = reason if suspended else None
    if verified is not None:
        business.is_verified = verified
    db.add(AuditLog(actor_id=actor.id, action="BUSINESS_UPDATED", target_type="business", target_id=business.id, reason=reason, details={"suspended": suspended, "verified": verified}))
    db.commit()
    db.refresh(business)
    return _business_payload(business)


def list_audit_logs(db: Session, *, limit: int, offset: int) -> list[dict[str, object]]:
    return [{"id": str(item.id), "action": item.action, "target_type": item.target_type, "target_id": str(item.target_id), "reason": item.reason, "created_at": item.created_at.isoformat()} for item in db.scalars(select(AuditLog).order_by(AuditLog.created_at.desc()).limit(limit).offset(offset)).all()]


def _require_admin(admin: User) -> None:
    if admin.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Admin access is required",
        )


def list_reports_for_admin(
    db: Session,
    *,
    report_status: ReportStatus | None,
    category: ReportCategory | None,
    search: str | None,
    limit: int,
    offset: int,
) -> ReportPage:
    """Filter and paginate reports for an authenticated admin."""
    statement = select(Report).join(User, User.id == Report.reporter_id)
    count_statement = (
        select(func.count())
        .select_from(Report)
        .join(User, User.id == Report.reporter_id)
    )
    filters = []
    if report_status is not None:
        filters.append(Report.status == report_status)
    if category is not None:
        filters.append(Report.category == category)
    query = search.strip() if search else ""
    if query:
        term = f"%{query}%"
        filters.append(
            or_(
                Report.subject.ilike(term),
                Report.description.ilike(term),
                User.email.ilike(term),
                User.full_name.ilike(term),
            )
        )
    if filters:
        statement = statement.where(*filters)
        count_statement = count_statement.where(*filters)

    reports = db.scalars(
        statement.order_by(Report.created_at.desc(), Report.id.desc())
        .limit(limit)
        .offset(offset)
    ).all()
    total = db.scalar(count_statement)
    return ReportPage(
        items=[ReportRead.model_validate(report) for report in reports],
        total=total or 0,
        limit=limit,
        offset=offset,
    )


def update_report_as_admin(
    db: Session,
    report_id: UUID,
    admin: User,
    request: AdminReportUpdate,
) -> ReportRead:
    """Apply a valid status/assignee change, notify the reporter, and audit it."""
    _require_admin(admin)
    report = db.scalar(
        select(Report).where(Report.id == report_id).with_for_update()
    )
    if report is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Report not found",
        )

    old_status = report.status
    status_changed = request.status is not None and request.status != old_status
    if status_changed and request.status not in _VALID_TRANSITIONS[old_status]:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail={
                "code": "INVALID_REPORT_STATUS_TRANSITION",
                "message": f"Cannot move a report from {old_status} to {request.status}",
            },
        )

    if "assigned_admin_id" in request.model_fields_set:
        if request.assigned_admin_id is not None:
            assigned_admin = db.scalar(
                select(User).where(
                    User.id == request.assigned_admin_id,
                    User.role == UserRole.ADMIN,
                    User.is_active.is_(True),
                    User.suspended_at.is_(None),
                )
            )
            if assigned_admin is None:
                raise HTTPException(
                    status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
                    detail="Assigned user must be an active admin",
                )
        report.assigned_admin_id = request.assigned_admin_id

    notifications: list[Notification] = []
    now = datetime.now(timezone.utc)
    if status_changed:
        report.status = request.status
        report.resolved_at = now if request.status in _CLOSED_STATUSES else None
        notifications.append(
            create_notification(
                db,
                report.reporter_id,
                NotificationType.REPORT_STATUS_UPDATED,
                {
                    "report_id": str(report.id),
                    "status": report.status,
                },
            )
        )

    report.updated_at = now
    changes: dict[str, object] = {}
    if request.status is not None:
        changes["status"] = {"from": old_status, "to": report.status}
    if "assigned_admin_id" in request.model_fields_set:
        changes["assigned_admin_id"] = (
            str(report.assigned_admin_id)
            if report.assigned_admin_id is not None
            else None
        )

    if status_changed:
        reason = f"Report status changed from {old_status} to {report.status}"
    elif "assigned_admin_id" in request.model_fields_set:
        reason = "Admin assignment changed"
    else:
        reason = "Report update"
    db.add(
        AuditLog(
            actor_id=admin.id,
            action="REPORT_UPDATED",
            target_type="report",
            target_id=report.id,
            reason=reason,
            details=changes,
        )
    )
    commit_and_publish_notifications(db, notifications)
    db.refresh(report)
    return read_report_for_admin(db, report.id)


def add_admin_report_message(
    db: Session,
    report_id: UUID,
    admin: User,
    request: AdminReportMessageCreate,
) -> ReportMessageRead:
    """Add an audited admin reply or internal note to a report."""
    _require_admin(admin)
    report = db.scalar(
        select(Report).where(Report.id == report_id).with_for_update()
    )
    if report is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Report not found",
        )

    message = ReportMessage(
        report_id=report.id,
        author_id=admin.id,
        body=request.body,
        is_internal_note=request.is_internal_note,
    )
    report.updated_at = datetime.now(timezone.utc)
    db.add(message)
    db.flush()
    db.add(
        AuditLog(
            actor_id=admin.id,
            action="REPORT_MESSAGE_ADDED",
            target_type="report",
            target_id=report.id,
            reason=(
                "Internal note added"
                if message.is_internal_note
                else "Admin reply added"
            ),
            details={
                "message_id": str(message.id),
                "is_internal_note": message.is_internal_note,
            },
        )
    )

    notifications: list[Notification] = []
    if not message.is_internal_note:
        notifications.append(
            create_notification(
                db,
                report.reporter_id,
                NotificationType.REPORT_MESSAGE,
                {"report_id": str(report.id), "subject": report.subject},
            )
        )
    commit_and_publish_notifications(db, notifications)
    db.refresh(message)
    return ReportMessageRead.model_validate(message)


def get_admin_report(db: Session, report_id: UUID) -> ReportRead:
    """Return a report and all messages, including internal notes, to admins."""
    return read_report_for_admin(db, report_id)
