from uuid import UUID, uuid4

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import func, select

from app.core.database import get_db
from app.core.security import create_access_token
from app.features.admin.models import AuditLog
from app.features.auth.models import User, UserRole
from app.features.notifications.models import Notification
from app.features.queues.models import Ticket
from app.features.reports.models import Report, ReportMessage
from app.main import app
from tests.helpers import make_business, make_user


@pytest.fixture
def client(db):
    def override_get_db():
        yield db

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.pop(get_db, None)


def headers_for(user):
    return {"Authorization": f"Bearer {create_access_token(user.id)}"}


def report_payload(**overrides):
    return {
        "category": "COMPLAINT",
        "subject": "Queue information was incorrect",
        "description": "The posted opening time did not match the queue.",
        **overrides,
    }


def submit_report(client, reporter, **overrides):
    return client.post(
        "/api/v1/reports",
        headers=headers_for(reporter),
        json=report_payload(**overrides),
    )


def test_reporter_cannot_read_another_users_report(client, db):
    reporter = make_user(db, UserRole.CUSTOMER)
    other_reporter = make_user(db, UserRole.BUSINESS_OWNER)
    created = submit_report(client, reporter)
    report_id = created.json()["id"]

    other_list = client.get(
        "/api/v1/reports/mine",
        headers=headers_for(other_reporter),
    )
    other_detail = client.get(
        f"/api/v1/reports/{report_id}",
        headers=headers_for(other_reporter),
    )

    assert created.status_code == 201
    assert other_list.status_code == 200
    assert other_list.json()["total"] == 0
    assert other_detail.status_code == 404


def test_internal_notes_are_visible_only_to_admins(client, db):
    reporter = make_user(db, UserRole.CUSTOMER)
    admin = make_user(db, UserRole.ADMIN)
    created = submit_report(client, reporter)
    report_id = created.json()["id"]

    internal = client.post(
        f"/api/v1/admin/reports/{report_id}/messages",
        headers=headers_for(admin),
        json={"body": "Check the business history", "is_internal_note": True},
    )
    admin_detail = client.get(
        f"/api/v1/admin/reports/{report_id}",
        headers=headers_for(admin),
    )
    reporter_detail = client.get(
        f"/api/v1/reports/{report_id}",
        headers=headers_for(reporter),
    )
    reporter_list = client.get(
        "/api/v1/reports/mine",
        headers=headers_for(reporter),
    )

    assert internal.status_code == 201
    assert admin_detail.status_code == 200
    assert admin_detail.json()["messages"][0]["is_internal_note"] is True
    assert reporter_detail.status_code == 200
    assert reporter_detail.json()["messages"] == []
    assert reporter_list.status_code == 200
    assert reporter_list.json()["items"][0]["messages"] == []


def test_report_creation_notifies_every_admin_only(client, db):
    reporter = make_user(db, UserRole.CUSTOMER)
    admin_a = make_user(db, UserRole.ADMIN)
    admin_b = make_user(db, UserRole.ADMIN)
    unrelated = make_user(db, UserRole.CUSTOMER)

    response = submit_report(client, reporter)

    notifications = db.scalars(select(Notification)).all()
    assert response.status_code == 201
    assert {row.user_id for row in notifications} == {admin_a.id, admin_b.id}
    assert {row.type for row in notifications} == {"report_created"}
    assert all(
        row.title_key == "notificationReportCreatedTitle"
        and row.body_key == "notificationReportCreatedBody"
        and row.params["report_id"] == response.json()["id"]
        for row in notifications
    )
    assert db.scalar(
        select(Notification.id).where(Notification.user_id == reporter.id)
    ) is None
    assert db.scalar(
        select(Notification.id).where(Notification.user_id == unrelated.id)
    ) is None


def test_admin_replies_and_status_updates_notify_reporter_and_are_audited(
    client,
    db,
):
    reporter = make_user(db, UserRole.CUSTOMER)
    admin = make_user(db, UserRole.ADMIN)
    assignee = make_user(db, UserRole.ADMIN)
    other_user = make_user(db, UserRole.CUSTOMER)
    created = submit_report(client, reporter)
    report_id = created.json()["id"]

    private_reply = client.post(
        f"/api/v1/admin/reports/{report_id}/messages",
        headers=headers_for(admin),
        json={"body": "Internal triage note", "is_internal_note": True},
    )
    public_reply = client.post(
        f"/api/v1/admin/reports/{report_id}/messages",
        headers=headers_for(admin),
        json={"body": "We are looking into this."},
    )
    updated = client.patch(
        f"/api/v1/admin/reports/{report_id}",
        headers=headers_for(admin),
        json={"status": "IN_REVIEW", "assigned_admin_id": str(assignee.id)},
    )

    assert private_reply.status_code == 201
    assert public_reply.status_code == 201
    assert updated.status_code == 200
    assert updated.json()["status"] == "IN_REVIEW"
    reporter_detail = client.get(
        f"/api/v1/reports/{report_id}",
        headers=headers_for(reporter),
    )
    assert [
        item["body"] for item in reporter_detail.json()["messages"]
    ] == ["We are looking into this."]

    reporter_notifications = db.scalars(
        select(Notification).where(Notification.user_id == reporter.id)
    ).all()
    assert [row.type for row in reporter_notifications] == [
        "report_message",
        "report_status_updated",
    ]
    assert reporter_notifications[0].params["subject"] == created.json()["subject"]
    assert reporter_notifications[1].params["status"] == "IN_REVIEW"
    assert db.scalar(
        select(Notification.id).where(Notification.user_id == other_user.id)
    ) is None
    assert db.scalar(
        select(func.count()).select_from(AuditLog).where(
            AuditLog.target_id == UUID(created.json()["id"])
        )
    ) == 3


def test_admin_status_transitions_and_reopening(client, db):
    reporter = make_user(db, UserRole.CUSTOMER)
    admin = make_user(db, UserRole.ADMIN)
    created = submit_report(client, reporter)
    report_id = created.json()["id"]
    headers = headers_for(admin)

    in_review = client.patch(
        f"/api/v1/admin/reports/{report_id}",
        headers=headers,
        json={"status": "IN_REVIEW"},
    )
    resolved = client.patch(
        f"/api/v1/admin/reports/{report_id}",
        headers=headers,
        json={"status": "RESOLVED"},
    )
    invalid_direct_reopen = client.patch(
        f"/api/v1/admin/reports/{report_id}",
        headers=headers,
        json={"status": "OPEN"},
    )
    reopened = client.patch(
        f"/api/v1/admin/reports/{report_id}",
        headers=headers,
        json={"status": "IN_REVIEW"},
    )

    assert in_review.status_code == 200
    assert resolved.status_code == 200
    assert resolved.json()["resolved_at"] is not None
    assert invalid_direct_reopen.status_code == 409
    assert reopened.status_code == 200
    assert reopened.json()["status"] == "IN_REVIEW"
    assert reopened.json()["resolved_at"] is None


def test_reporter_can_reply_until_report_is_closed(client, db):
    reporter = make_user(db, UserRole.CUSTOMER)
    admin = make_user(db, UserRole.ADMIN)
    created = submit_report(client, reporter)
    report_id = created.json()["id"]
    reporter_headers = headers_for(reporter)

    reply = client.post(
        f"/api/v1/reports/{report_id}/messages",
        headers=reporter_headers,
        json={"body": "Here is additional context."},
    )
    forged_internal = client.post(
        f"/api/v1/reports/{report_id}/messages",
        headers=reporter_headers,
        json={"body": "Hide this", "is_internal_note": True},
    )
    client.patch(
        f"/api/v1/admin/reports/{report_id}",
        headers=headers_for(admin),
        json={"status": "REJECTED"},
    )
    closed_reply = client.post(
        f"/api/v1/reports/{report_id}/messages",
        headers=reporter_headers,
        json={"body": "Can I still reply?"},
    )

    assert reply.status_code == 201
    assert forged_internal.status_code == 422
    assert closed_reply.status_code == 409


def test_admin_report_list_filters_search_and_paginates(client, db):
    reporter = make_user(db, UserRole.CUSTOMER)
    admin = make_user(db, UserRole.ADMIN)
    first = submit_report(client, reporter, subject="Need queue help")
    submit_report(client, reporter, category="BUG", subject="App crashes")
    headers = headers_for(admin)

    filtered = client.get(
        "/api/v1/admin/reports",
        headers=headers,
        params={
            "status": "OPEN",
            "category": "COMPLAINT",
            "search": "queue",
            "limit": 1,
        },
    )
    next_page = client.get(
        "/api/v1/admin/reports",
        headers=headers,
        params={"limit": 1, "offset": 1},
    )
    forbidden = client.get(
        "/api/v1/admin/reports",
        headers=headers_for(reporter),
    )

    assert first.status_code == 201
    assert filtered.status_code == 200
    assert filtered.json()["total"] == 1
    assert filtered.json()["items"][0]["id"] == first.json()["id"]
    assert filtered.json()["limit"] == 1
    assert next_page.status_code == 200
    assert len(next_page.json()["items"]) == 1
    assert forbidden.status_code == 403


def test_report_rate_limit_is_five_per_user_per_hour(client, db):
    reporter = make_user(db, UserRole.CUSTOMER)
    for _ in range(5):
        assert submit_report(client, reporter).status_code == 201

    limited = submit_report(client, reporter)

    assert limited.status_code == 429
    assert limited.json()["code"] == "REPORT_RATE_LIMIT"
    assert db.scalar(
        select(func.count()).select_from(Report).where(
            Report.reporter_id == reporter.id
        )
    ) == 5


@pytest.mark.parametrize(
    "payload",
    [
        report_payload(category="OTHER"),
        report_payload(subject=" "),
        report_payload(subject="x" * 121),
        report_payload(description=" "),
        report_payload(description="x" * 2001),
    ],
)
def test_invalid_report_payloads_are_rejected(client, db, payload):
    reporter = make_user(db, UserRole.CUSTOMER)

    response = client.post(
        "/api/v1/reports",
        headers=headers_for(reporter),
        json=payload,
    )

    assert response.status_code == 422
    assert db.scalar(select(Report.id)) is None


def test_report_may_link_any_existing_business_or_ticket(client, db):
    reporter = make_user(db, UserRole.CUSTOMER)
    business, service, queue, session = make_business(db)
    ticket = Ticket(
        queue_id=queue.id,
        session_id=session.id,
        service_id=service.id,
        walkin_name="Walk-in",
        sequence_no=1,
    )
    db.add(ticket)
    db.flush()
    _, other_service, other_queue, other_session = make_business(db)
    other_ticket = Ticket(
        queue_id=other_queue.id,
        session_id=other_session.id,
        service_id=other_service.id,
        walkin_name="Walk-in",
        sequence_no=1,
    )
    db.add(other_ticket)
    db.flush()

    linked = submit_report(
        client,
        reporter,
        related_business_id=str(business.id),
        related_ticket_id=str(ticket.id),
    )
    mismatched = submit_report(
        client,
        reporter,
        related_business_id=str(uuid4()),
    )
    mismatched_pair = submit_report(
        client,
        reporter,
        related_business_id=str(business.id),
        related_ticket_id=str(other_ticket.id),
    )

    assert linked.status_code == 201
    assert linked.json()["related_business_id"] == str(business.id)
    assert linked.json()["related_ticket_id"] == str(ticket.id)
    assert mismatched.status_code == 422
    assert mismatched_pair.status_code == 422
