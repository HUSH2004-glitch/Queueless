from uuid import uuid4

import pytest
from sqlalchemy import text
from sqlalchemy.exc import DBAPIError, IntegrityError

from app.features.admin.models import AuditLog
from app.features.auth.models import User, UserRole
from app.features.businesses.models import Business, BusinessCategory
from app.features.reports.models import Report, ReportMessage
from tests.helpers import make_business, make_ticket, make_user


def _insert_report(db, **overrides):
    reporter = make_user(db)
    values = {
        "reporter_id": reporter.id,
        "category": "COMPLAINT",
        "subject": "Service issue",
        "description": "A detailed report",
    }
    values.update(overrides)
    return Report(**values)


@pytest.mark.parametrize(
    ("field", "value"),
    [("category", "OTHER"), ("status", "CLOSED")],
)
def test_report_category_and_status_checks_are_enforced(db, field, value):
    report = _insert_report(db, **{field: value})

    with pytest.raises(IntegrityError):
        with db.begin_nested():
            db.add(report)
            db.flush()


def test_report_referenced_rows_are_restricted_from_deletion(db):
    owner = make_user(db, role=UserRole.BUSINESS_OWNER)
    business = Business(
        owner_id=owner.id,
        name="Reported business",
        category=BusinessCategory.BARBER,
    )
    db.add(business)
    db.flush()

    _, service, queue, session = make_business(db)
    ticket = make_ticket(db, queue, session, service, 1, walkin="Walk-in")
    reporter = make_user(db)
    author = make_user(db)
    admin = make_user(db, role=UserRole.ADMIN)
    report = Report(
        reporter_id=reporter.id,
        category="COMPLAINT",
        subject="Service issue",
        description="A detailed report",
        related_business_id=business.id,
        related_ticket_id=ticket.id,
        assigned_admin_id=admin.id,
    )
    db.add(report)
    db.flush()
    db.add(
        ReportMessage(
            report_id=report.id,
            author_id=author.id,
            body="We are reviewing this",
        )
    )
    db.add(
        AuditLog(
            actor_id=admin.id,
            action="REPORT_ASSIGNED",
            target_type="report",
            target_id=report.id,
            reason="Initial triage",
        )
    )
    db.flush()

    for statement, values in [
        ("DELETE FROM users WHERE id = :id", {"id": reporter.id}),
        ("DELETE FROM users WHERE id = :id", {"id": author.id}),
        ("DELETE FROM users WHERE id = :id", {"id": admin.id}),
        ("DELETE FROM businesses WHERE id = :id", {"id": business.id}),
        ("DELETE FROM tickets WHERE id = :id", {"id": ticket.id}),
        ("DELETE FROM reports WHERE id = :id", {"id": report.id}),
    ]:
        with pytest.raises(IntegrityError):
            with db.begin_nested():
                db.execute(text(statement), values)

def test_audit_log_rejects_update_and_delete(db):
    actor = make_user(db, role=UserRole.ADMIN)
    log = AuditLog(
        actor_id=actor.id,
        action="BUSINESS_SUSPENDED",
        target_type="business",
        target_id=uuid4(),
        reason="Policy violation",
    )
    db.add(log)
    db.flush()

    for statement in (
        "UPDATE audit_logs SET action = 'CHANGED' WHERE id = :id",
        "DELETE FROM audit_logs WHERE id = :id",
        "TRUNCATE audit_logs",
    ):
        with pytest.raises(DBAPIError):
            with db.begin_nested():
                db.execute(
                    text(statement),
                    {"id": log.id} if ":id" in statement else {},
                )
