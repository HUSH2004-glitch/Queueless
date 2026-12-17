from datetime import datetime, timedelta, timezone

import pytest
from fastapi.testclient import TestClient

from app.core.database import get_db
from app.core.security import create_access_token
from app.features.auth.models import User, UserRole
from app.features.feedback.models import TicketFeedback
from app.features.queues.models import (
    ServiceRecord,
    Ticket,
    TicketStatus,
)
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


def add_ticket(db, queue, session, service, customer, sequence, status, joined_at):
    ticket = Ticket(
        queue_id=queue.id,
        session_id=session.id,
        service_id=service.id,
        customer_id=customer.id,
        sequence_no=sequence,
        status=status,
        joined_at=joined_at,
    )
    db.add(ticket)
    db.flush()
    return ticket


def add_service_record(
    db,
    ticket,
    service,
    queue,
    ended_at,
    duration_sec,
    waited_sec,
):
    db.add(
        ServiceRecord(
            ticket_id=ticket.id,
            service_id=service.id,
            queue_id=queue.id,
            started_at=ended_at - timedelta(seconds=duration_sec),
            ended_at=ended_at,
            duration_sec=duration_sec,
            waited_sec=waited_sec,
        )
    )


def test_stats_match_known_dataset_aggregates(client, db):
    business, service, queue, session = make_business(db)
    customer = make_user(db, UserRole.CUSTOMER)
    owner = db.get(User, business.owner_id)
    start = datetime(2026, 1, 1, tzinfo=timezone.utc)
    end = start + timedelta(days=1)

    completed_a = add_ticket(
        db, queue, session, service, customer, 1, TicketStatus.COMPLETED,
        start + timedelta(hours=8),
    )
    completed_b = add_ticket(
        db, queue, session, service, customer, 2, TicketStatus.COMPLETED,
        start + timedelta(hours=9),
    )
    add_ticket(
        db, queue, session, service, customer, 3, TicketStatus.CANCELLED,
        start + timedelta(hours=10),
    )
    add_ticket(
        db, queue, session, service, customer, 4, TicketStatus.NO_SHOW,
        start + timedelta(hours=11),
    )
    add_service_record(
        db, completed_a, service, queue, start + timedelta(hours=9),
        duration_sec=600, waited_sec=1200,
    )
    add_service_record(
        db, completed_b, service, queue, start + timedelta(hours=10),
        duration_sec=1200, waited_sec=600,
    )
    # The half-open end boundary excludes this ticket and its service record.
    boundary_ticket = add_ticket(
        db, queue, session, service, customer, 5, TicketStatus.COMPLETED, end,
    )
    add_service_record(
        db, boundary_ticket, service, queue, end,
        duration_sec=3600, waited_sec=3600,
    )
    db.add_all(
        [
            TicketFeedback(
                ticket_id=completed_a.id,
                rating=5,
                wait_accuracy=4,
                created_at=start + timedelta(hours=9, minutes=10),
            ),
            TicketFeedback(
                ticket_id=completed_b.id,
                rating=3,
                wait_accuracy=3,
                created_at=start + timedelta(hours=10, minutes=10),
            ),
        ]
    )
    db.flush()

    response = client.get(
        f"/api/v1/businesses/{business.id}/stats",
        headers=headers_for(owner),
        params={"from": start.isoformat(), "to": end.isoformat()},
    )

    assert response.status_code == 200
    stats = response.json()
    # Two served: waits (20+10)/2 = 15 min; service (10+20)/2 = 15 min.
    # Four joined tickets: one cancellation and one no-show = 25% each.
    # Feedback ratings (5+3)/2 = 4; completed service ended at UTC hours 9, 10.
    assert stats["customers_served"] == 2
    assert stats["avg_wait_min"] == 15
    assert stats["avg_service_min"] == 15
    assert stats["cancellation_rate"] == 25
    assert stats["no_show_rate"] == 25
    assert stats["avg_rating"] == 4
    assert stats["top_services"] == [
        {
            "service_id": str(service.id),
            "service_name": service.name,
            "customers_served": 2,
        }
    ]
    hourly = {item["hour"]: item["customers_served"] for item in stats["hourly_distribution"]}
    assert len(hourly) == 24
    assert hourly[9] == 1
    assert hourly[10] == 1
    assert sum(hourly.values()) == 2


def test_stats_return_zero_values_for_empty_interval(client, db):
    business, _, _, _ = make_business(db)
    owner = db.get(User, business.owner_id)
    start = datetime(2026, 1, 1, tzinfo=timezone.utc)
    response = client.get(
        f"/api/v1/businesses/{business.id}/stats",
        headers=headers_for(owner),
        params={
            "from": start.isoformat(),
            "to": (start + timedelta(days=1)).isoformat(),
        },
    )

    assert response.status_code == 200
    stats = response.json()
    assert stats["customers_served"] == 0
    assert stats["avg_wait_min"] == 0
    assert stats["avg_service_min"] == 0
    assert stats["cancellation_rate"] == 0
    assert stats["no_show_rate"] == 0
    assert stats["top_services"] == []
    assert stats["avg_rating"] == 0
    assert len(stats["hourly_distribution"]) == 24
    assert all(item["customers_served"] == 0 for item in stats["hourly_distribution"])


def test_stats_require_business_owner_access(client, db):
    business, _, _, _ = make_business(db)
    customer = make_user(db, UserRole.CUSTOMER)
    other_owner = make_user(db, UserRole.BUSINESS_OWNER)
    start = datetime(2026, 1, 1, tzinfo=timezone.utc)
    params = {
        "from": start.isoformat(),
        "to": (start + timedelta(days=1)).isoformat(),
    }

    customer_response = client.get(
        f"/api/v1/businesses/{business.id}/stats",
        headers=headers_for(customer),
        params=params,
    )
    other_owner_response = client.get(
        f"/api/v1/businesses/{business.id}/stats",
        headers=headers_for(other_owner),
        params=params,
    )

    assert customer_response.status_code == 403
    assert other_owner_response.status_code == 403


@pytest.mark.parametrize(
    "from_value,to_value",
    [
        ("2026-01-01T00:00:00", "2026-01-02T00:00:00Z"),
        ("2026-01-02T00:00:00Z", "2026-01-01T00:00:00Z"),
    ],
)
def test_stats_reject_invalid_intervals(client, db, from_value, to_value):
    business, _, _, _ = make_business(db)
    owner = db.get(User, business.owner_id)

    response = client.get(
        f"/api/v1/businesses/{business.id}/stats",
        headers=headers_for(owner),
        params={"from": from_value, "to": to_value},
    )

    assert response.status_code == 422
