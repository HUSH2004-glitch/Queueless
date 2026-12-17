"""Reporter-facing report rules and persistence."""
from datetime import datetime, timedelta, timezone
from uuid import UUID

from fastapi import HTTPException, status
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.features.auth.models import User, UserRole
from app.features.businesses.models import Business
from app.features.notifications.models import Notification
from app.features.notifications.schemas import NotificationRead
from app.features.notifications.service import (
    NotificationType,
    commit_and_publish_notifications,
    create_notification,
)
from app.features.queues.models import Queue, Ticket
from app.features.reports.models import Report, ReportMessage
from app.features.reports.schemas import (
    ReportCreate,
    ReportMessageRead,
    ReportPage,
    ReportRead,
    ReporterMessageCreate,
)

REPORTS_PER_HOUR = 5


def _report_read(
    db: Session,
    report: Report,
    *,
    include_internal_notes: bool = False,
) -> ReportRead:
    statement = select(ReportMessage).where(
        ReportMessage.report_id == report.id
    )
    if not include_internal_notes:
        statement = statement.where(ReportMessage.is_internal_note.is_(False))
    messages = db.scalars(
        statement.order_by(ReportMessage.created_at, ReportMessage.id)
    ).all()
    result = ReportRead.model_validate(report)
    return result.model_copy(
        update={
            "messages": [
                ReportMessageRead.model_validate(message)
                for message in messages
            ]
        }
    )


def list_reporter_reports(
    db: Session,
    reporter_id: UUID,
    limit: int,
    offset: int,
) -> ReportPage:
    """Return a newest-first page containing only the caller's reports."""
    statement = select(Report).where(Report.reporter_id == reporter_id)
    items = db.scalars(
        statement.order_by(Report.created_at.desc(), Report.id.desc())
        .limit(limit)
        .offset(offset)
    ).all()
    messages_by_report: dict[UUID, list[ReportMessageRead]] = {}
    if items:
        messages = db.scalars(
            select(ReportMessage)
            .where(
                ReportMessage.report_id.in_([report.id for report in items]),
                ReportMessage.is_internal_note.is_(False),
            )
            .order_by(ReportMessage.created_at, ReportMessage.id)
        ).all()
        for message in messages:
            messages_by_report.setdefault(message.report_id, []).append(
                ReportMessageRead.model_validate(message)
            )
    total = db.scalar(
        select(func.count())
        .select_from(Report)
        .where(Report.reporter_id == reporter_id)
    )
    return ReportPage(
        items=[
            ReportRead.model_validate(report).model_copy(
                update={"messages": messages_by_report.get(report.id, [])}
            )
            for report in items
        ],
        total=total or 0,
        limit=limit,
        offset=offset,
    )


def get_report_for_reporter(
    db: Session,
    report_id: UUID,
    reporter_id: UUID,
) -> ReportRead:
    """Load one report and only its public messages for its reporter."""
    report = db.scalar(
        select(Report).where(
            Report.id == report_id,
            Report.reporter_id == reporter_id,
        )
    )
    if report is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Report not found",
        )
    return _report_read(db, report)


def _validate_related_ids(db: Session, request: ReportCreate) -> None:
    if (
        request.related_business_id is not None
        and db.get(Business, request.related_business_id) is None
    ):
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
            detail="Related business does not exist",
        )
    if request.related_ticket_id is None:
        return

    ticket = db.get(Ticket, request.related_ticket_id)
    if ticket is None:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
            detail="Related ticket does not exist",
        )
    if request.related_business_id is not None:
        ticket_business_id = db.scalar(
            select(Queue.business_id).where(Queue.id == ticket.queue_id)
        )
        if ticket_business_id != request.related_business_id:
            raise HTTPException(
                status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
                detail="Related ticket does not belong to related business",
            )


def create_report(
    db: Session,
    reporter: User,
    request: ReportCreate,
) -> ReportRead:
    """Create a report with a per-user hourly limit and notify every admin."""
    if reporter.role not in (UserRole.CUSTOMER, UserRole.BUSINESS_OWNER):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only customers and business owners may submit reports",
        )

    db.scalar(
        select(User.id)
        .where(User.id == reporter.id)
        .with_for_update()
    )
    now = datetime.now(timezone.utc)
    recent_count = db.scalar(
        select(func.count())
        .select_from(Report)
        .where(
            Report.reporter_id == reporter.id,
            Report.created_at >= now - timedelta(hours=1),
        )
    )
    if (recent_count or 0) >= REPORTS_PER_HOUR:
        raise HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail={
                "code": "REPORT_RATE_LIMIT",
                "message": "You may submit at most five reports per hour",
            },
        )

    _validate_related_ids(db, request)
    report = Report(
        reporter_id=reporter.id,
        category=request.category,
        subject=request.subject,
        description=request.description,
        related_business_id=request.related_business_id,
        related_ticket_id=request.related_ticket_id,
    )
    db.add(report)
    db.flush()

    admins = db.scalars(
        select(User).where(User.role == UserRole.ADMIN)
    ).all()
    notifications: list[Notification] = [
        create_notification(
            db,
            admin.id,
            NotificationType.REPORT_CREATED,
            {"report_id": str(report.id), "subject": report.subject},
        )
        for admin in admins
    ]
    commit_and_publish_notifications(db, notifications)
    db.refresh(report)
    return _report_read(db, report)


def add_reporter_message(
    db: Session,
    report_id: UUID,
    reporter: User,
    request: ReporterMessageCreate,
) -> ReportRead:
    """Allow a reporter to reply only while a report is actionable."""
    report = db.scalar(
        select(Report).where(
            Report.id == report_id,
            Report.reporter_id == reporter.id,
        )
    )
    if report is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Report not found",
        )
    if report.status not in ("OPEN", "IN_REVIEW"):
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Replies are closed for this report",
        )

    message = ReportMessage(
        report_id=report.id,
        author_id=reporter.id,
        body=request.body,
        is_internal_note=False,
    )
    report.updated_at = datetime.now(timezone.utc)
    db.add(message)
    db.commit()
    db.refresh(report)
    return _report_read(db, report)


def read_report_for_admin(
    db: Session,
    report_id: UUID,
) -> ReportRead:
    """Load a report with its public messages and internal admin notes."""
    report = db.get(Report, report_id)
    if report is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Report not found",
        )
    return _report_read(db, report, include_internal_notes=True)
