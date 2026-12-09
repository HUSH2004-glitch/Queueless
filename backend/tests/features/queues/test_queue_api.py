import pytest
from fastapi.testclient import TestClient
from sqlalchemy import select

from app.core.database import get_db
from app.core.security import create_access_token
from app.features.auth.models import User, UserRole
from app.features.businesses.models import Business
from app.features.queues.models import (
    Queue,
    QueueEvent,
    QueueSession,
    QueueStatus,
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


def open_queue_fixture(db):
    business, service, queue, session = make_business(db)
    queue.status = QueueStatus.OPEN
    db.flush()
    owner = db.get(User, business.owner_id)
    return business, service, queue, session, owner


def test_open_queue_creates_session_and_records_event(client, db):
    owner = make_user(db, role=UserRole.BUSINESS_OWNER)
    business = Business(
        owner_id=owner.id,
        name="Queue Open Test",
        category="BARBER",
    )
    db.add(business)
    db.flush()
    queue = Queue(business_id=business.id, status=QueueStatus.CLOSED)
    db.add(queue)
    db.flush()

    response = client.post(
        f"/api/v1/queues/{queue.id}/open",
        headers=headers_for(owner),
    )

    assert response.status_code == 200
    assert response.json()["status"] == "OPEN"
    assert response.json()["version"] == 1
    session = db.scalar(
        select(QueueSession).where(QueueSession.queue_id == queue.id)
    )
    assert session is not None
    assert session.next_sequence == 1
    assert db.scalar(
        select(QueueEvent.id).where(
            QueueEvent.queue_id == queue.id,
            QueueEvent.event_type == "QUEUE_OPENED",
        )
    ) is not None


@pytest.mark.parametrize(
    "queue_status",
    [QueueStatus.CLOSED, QueueStatus.PAUSED],
)
def test_customer_cannot_join_closed_or_paused_queue(client, db, queue_status):
    _, service, queue, _, _ = open_queue_fixture(db)
    queue.status = queue_status
    customer = make_user(db, role=UserRole.CUSTOMER)

    response = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=headers_for(customer),
        json={"service_id": str(service.id)},
    )

    assert response.status_code == 409


def test_customer_can_join_once_and_position_is_derived(client, db):
    _, service, queue, session, _ = open_queue_fixture(db)
    customer = make_user(db, role=UserRole.CUSTOMER)
    request = {
        "service_id": str(service.id),
    }

    first = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=headers_for(customer),
        json=request,
    )
    duplicate = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=headers_for(customer),
        json=request,
    )

    assert first.status_code == 201
    assert first.json()["sequence_no"] == 1
    assert first.json()["ahead"] == 0
    assert first.json()["position"] == 1
    assert duplicate.status_code == 409
    db.refresh(session)
    assert session.next_sequence == 2
    assert db.scalar(select(Queue.version).where(Queue.id == queue.id)) == 1


def test_customer_cancels_own_ticket_and_can_rejoin(client, db):
    _, service, queue, _, _ = open_queue_fixture(db)
    customer = make_user(db, role=UserRole.CUSTOMER)
    headers = headers_for(customer)
    payload = {"service_id": str(service.id)}
    first = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=headers,
        json=payload,
    )

    cancelled = client.post(
        f"/api/v1/tickets/{first.json()['id']}/cancel",
        headers=headers,
    )
    second = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=headers,
        json=payload,
    )

    assert cancelled.status_code == 200
    assert cancelled.json()["status"] == "CANCELLED"
    assert cancelled.json()["position"] is None
    assert second.status_code == 201
    assert second.json()["sequence_no"] == 2
    assert second.json()["position"] == 1


def test_customer_cannot_cancel_another_customers_ticket(client, db):
    _, service, queue, _, _ = open_queue_fixture(db)
    ticket_owner = make_user(db, role=UserRole.CUSTOMER)
    other_customer = make_user(db, role=UserRole.CUSTOMER)
    ticket = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=headers_for(ticket_owner),
        json={"service_id": str(service.id)},
    )

    response = client.post(
        f"/api/v1/tickets/{ticket.json()['id']}/cancel",
        headers=headers_for(other_customer),
    )

    assert response.status_code == 403


def test_owner_can_add_walk_in_ticket(client, db):
    _, service, queue, _, owner = open_queue_fixture(db)

    response = client.post(
        f"/api/v1/queues/{queue.id}/walk-in",
        headers=headers_for(owner),
        json={"name": "Walk-in Customer", "service_id": str(service.id)},
    )

    assert response.status_code == 201
    assert response.json()["customer_id"] is None
    assert response.json()["walkin_name"] == "Walk-in Customer"
    assert response.json()["sequence_no"] == 1


def test_call_next_selects_lowest_waiting_and_blocks_second_call(
    client, db
):
    _, service, queue, _, owner = open_queue_fixture(db)
    customers = [
        make_user(db, role=UserRole.CUSTOMER),
        make_user(db, role=UserRole.CUSTOMER),
    ]
    tickets = [
        client.post(
            f"/api/v1/queues/{queue.id}/join",
            headers=headers_for(customer),
            json={"service_id": str(service.id)},
        ).json()
        for customer in customers
    ]

    called = client.post(
        f"/api/v1/queues/{queue.id}/call-next",
        headers=headers_for(owner),
    )
    blocked = client.post(
        f"/api/v1/queues/{queue.id}/call-next",
        headers=headers_for(owner),
    )
    no_show = client.post(
        f"/api/v1/tickets/{tickets[0]['id']}/no-show",
        headers=headers_for(owner),
    )
    called_next = client.post(
        f"/api/v1/queues/{queue.id}/call-next",
        headers=headers_for(owner),
    )

    assert called.status_code == 200
    assert called.json()["id"] == tickets[0]["id"]
    assert called.json()["status"] == "CALLED"
    assert blocked.status_code == 409
    assert no_show.status_code == 200
    assert called_next.status_code == 200
    assert called_next.json()["id"] == tickets[1]["id"]


def test_complete_creates_service_record_with_measured_durations(client, db):
    _, service, queue, _, owner = open_queue_fixture(db)
    customer = make_user(db, role=UserRole.CUSTOMER)
    joined = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=headers_for(customer),
        json={"service_id": str(service.id)},
    )
    ticket_id = joined.json()["id"]
    called = client.post(
        f"/api/v1/queues/{queue.id}/call-next",
        headers=headers_for(owner),
    )
    serving = client.post(
        f"/api/v1/tickets/{ticket_id}/serve",
        headers=headers_for(owner),
    )
    completed = client.post(
        f"/api/v1/tickets/{ticket_id}/complete",
        headers=headers_for(owner),
    )

    assert called.status_code == 200
    assert serving.status_code == 200
    assert completed.status_code == 200
    assert completed.json()["status"] == "COMPLETED"
    record = db.scalar(
        select(ServiceRecord).where(ServiceRecord.ticket_id == ticket_id)
    )
    assert record is not None
    assert record.duration_sec == int(
        (record.ended_at - record.started_at).total_seconds()
    )
    assert record.waited_sec == int(
        (record.started_at - db.get(Ticket, ticket_id).joined_at).total_seconds()
    )


def test_close_expires_waiting_and_called_tickets(client, db):
    _, service, queue, session, owner = open_queue_fixture(db)
    customers = [
        make_user(db, role=UserRole.CUSTOMER),
        make_user(db, role=UserRole.CUSTOMER),
    ]
    tickets = [
        client.post(
            f"/api/v1/queues/{queue.id}/join",
            headers=headers_for(customer),
            json={"service_id": str(service.id)},
        ).json()
        for customer in customers
    ]
    client.post(
        f"/api/v1/queues/{queue.id}/call-next",
        headers=headers_for(owner),
    )
    paused = client.post(
        f"/api/v1/queues/{queue.id}/pause",
        headers=headers_for(owner),
    )
    closed = client.post(
        f"/api/v1/queues/{queue.id}/close",
        headers=headers_for(owner),
    )

    assert paused.status_code == 200
    assert closed.status_code == 200
    assert closed.json()["status"] == "CLOSED"
    assert all(
        db.get(Ticket, ticket["id"]).status == TicketStatus.EXPIRED
        for ticket in tickets
    )
    db.refresh(session)
    assert session.closed_at is not None


def test_queue_cannot_reopen_until_serving_ticket_is_completed(client, db):
    _, service, queue, _, owner = open_queue_fixture(db)
    customer = make_user(db, role=UserRole.CUSTOMER)
    joined = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=headers_for(customer),
        json={"service_id": str(service.id)},
    )
    ticket_id = joined.json()["id"]
    client.post(
        f"/api/v1/queues/{queue.id}/call-next",
        headers=headers_for(owner),
    )
    client.post(
        f"/api/v1/tickets/{ticket_id}/serve",
        headers=headers_for(owner),
    )
    client.post(
        f"/api/v1/queues/{queue.id}/close",
        headers=headers_for(owner),
    )

    blocked = client.post(
        f"/api/v1/queues/{queue.id}/open",
        headers=headers_for(owner),
    )
    completed = client.post(
        f"/api/v1/tickets/{ticket_id}/complete",
        headers=headers_for(owner),
    )
    reopened = client.post(
        f"/api/v1/queues/{queue.id}/open",
        headers=headers_for(owner),
    )

    assert blocked.status_code == 409
    assert completed.status_code == 200
    assert reopened.status_code == 200


def test_queue_controls_require_owning_business_owner(client, db):
    _, _, queue, _, _ = open_queue_fixture(db)
    other_owner = make_user(db, role=UserRole.BUSINESS_OWNER)

    response = client.post(
        f"/api/v1/queues/{queue.id}/pause",
        headers=headers_for(other_owner),
    )

    assert response.status_code == 403


def test_ticket_reads_include_me_and_owner_queue_snapshot(client, db):
    # These customer tickets are simulated test data for the response contract.
    business, service, queue, _, owner = open_queue_fixture(db)
    customer = make_user(db, role=UserRole.CUSTOMER)
    joined = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=headers_for(customer),
        json={"service_id": str(service.id)},
    )
    ticket_id = joined.json()["id"]
    second_customer = make_user(db, role=UserRole.CUSTOMER)
    second_joined = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=headers_for(second_customer),
        json={"service_id": str(service.id)},
    )
    my_tickets = client.get(
        "/api/v1/tickets/me",
        headers=headers_for(customer),
    )
    own_ticket = client.get(
        f"/api/v1/tickets/{ticket_id}",
        headers=headers_for(customer),
    )
    dashboard = client.get(
        f"/api/v1/businesses/{business.id}/queue",
        headers=headers_for(owner),
    )
    another_customer = make_user(db, role=UserRole.CUSTOMER)
    forbidden_ticket = client.get(
        f"/api/v1/tickets/{ticket_id}",
        headers=headers_for(another_customer),
    )

    assert my_tickets.status_code == 200
    assert len(my_tickets.json()) == 1
    assert my_tickets.json()[0]["position"] == 1
    assert my_tickets.json()[0]["eta"]["estimate_min"] == 0
    assert own_ticket.status_code == 200
    assert second_joined.status_code == 201
    assert second_joined.json()["eta"]["estimate_min"] == 25
    assert second_joined.json()["eta"]["min_min"] == 18.75
    assert second_joined.json()["eta"]["max_min"] == 31.25
    assert second_joined.json()["eta"]["confidence"] == "low"
    assert dashboard.status_code == 200
    assert dashboard.json()["waiting_count"] == 2
    assert dashboard.json()["tickets"][0]["id"] == ticket_id
    assert dashboard.json()["tickets"][1]["eta"]["estimate_min"] == 25
    assert forbidden_ticket.status_code == 403


def test_inactive_or_wrong_business_service_cannot_be_joined(client, db):
    _, service, queue, _, _ = open_queue_fixture(db)
    customer = make_user(db, role=UserRole.CUSTOMER)
    service.is_active = False
    db.flush()

    response = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=headers_for(customer),
        json={"service_id": str(service.id)},
    )

    assert response.status_code == 404


def test_ticket_action_from_invalid_state_returns_409(client, db):
    _, service, queue, _, owner = open_queue_fixture(db)
    customer = make_user(db, role=UserRole.CUSTOMER)
    joined = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=headers_for(customer),
        json={"service_id": str(service.id)},
    )

    response = client.post(
        f"/api/v1/tickets/{joined.json()['id']}/complete",
        headers=headers_for(owner),
    )

    assert response.status_code == 409
