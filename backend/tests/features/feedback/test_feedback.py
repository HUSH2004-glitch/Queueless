import pytest
from fastapi.testclient import TestClient

from app.core.database import get_db
from app.core.security import create_access_token
from app.features.auth.models import User, UserRole
from app.features.feedback.models import TicketFeedback
from app.features.queues.models import Ticket, TicketStatus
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


def feedback_payload(**overrides):
    return {
        "rating": 5,
        "wait_accuracy": 4,
        "comment": "The wait estimate was close.",
        **overrides,
    }


def make_completed_ticket(db, customer, sequence_no=1):
    _, service, queue, session = make_business(db)
    ticket = Ticket(
        queue_id=queue.id,
        session_id=session.id,
        service_id=service.id,
        customer_id=customer.id,
        sequence_no=sequence_no,
        status=TicketStatus.COMPLETED,
    )
    db.add(ticket)
    db.flush()
    return ticket


def test_customer_can_submit_feedback_for_completed_ticket(client, db):
    customer = make_user(db, UserRole.CUSTOMER)
    ticket = make_completed_ticket(db, customer)

    response = client.post(
        f"/api/v1/tickets/{ticket.id}/feedback",
        headers=headers_for(customer),
        json=feedback_payload(),
    )

    assert response.status_code == 201
    assert response.json()["ticket_id"] == str(ticket.id)
    assert response.json()["rating"] == 5
    assert db.query(TicketFeedback).filter_by(ticket_id=ticket.id).count() == 1


def test_feedback_is_rejected_before_ticket_completion(client, db):
    customer = make_user(db, UserRole.CUSTOMER)
    business, service, queue, session = make_business(db)
    ticket = Ticket(
        queue_id=queue.id,
        session_id=session.id,
        service_id=service.id,
        customer_id=customer.id,
        sequence_no=1,
        status=TicketStatus.WAITING,
    )
    db.add(ticket)
    db.flush()

    response = client.post(
        f"/api/v1/tickets/{ticket.id}/feedback",
        headers=headers_for(customer),
        json=feedback_payload(),
    )

    assert response.status_code == 409
    assert db.query(TicketFeedback).filter_by(ticket_id=ticket.id).count() == 0


def test_only_the_ticket_customer_may_submit_feedback(client, db):
    customer = make_user(db, UserRole.CUSTOMER)
    other_customer = make_user(db, UserRole.CUSTOMER)
    owner = make_user(db, UserRole.BUSINESS_OWNER)
    ticket = make_completed_ticket(db, customer)

    other_customer_response = client.post(
        f"/api/v1/tickets/{ticket.id}/feedback",
        headers=headers_for(other_customer),
        json=feedback_payload(),
    )
    owner_response = client.post(
        f"/api/v1/tickets/{ticket.id}/feedback",
        headers=headers_for(owner),
        json=feedback_payload(),
    )

    assert other_customer_response.status_code == 403
    assert owner_response.status_code == 403
    assert db.query(TicketFeedback).filter_by(ticket_id=ticket.id).count() == 0


def test_feedback_can_be_submitted_only_once(client, db):
    customer = make_user(db, UserRole.CUSTOMER)
    ticket = make_completed_ticket(db, customer)
    headers = headers_for(customer)

    first = client.post(
        f"/api/v1/tickets/{ticket.id}/feedback",
        headers=headers,
        json=feedback_payload(),
    )
    duplicate = client.post(
        f"/api/v1/tickets/{ticket.id}/feedback",
        headers=headers,
        json=feedback_payload(rating=3),
    )

    assert first.status_code == 201
    assert duplicate.status_code == 409
    assert db.query(TicketFeedback).filter_by(ticket_id=ticket.id).count() == 1


@pytest.mark.parametrize(
    "payload",
    [
        feedback_payload(rating=0),
        feedback_payload(wait_accuracy=6),
        feedback_payload(comment="x" * 501),
    ],
)
def test_invalid_feedback_values_return_422(client, db, payload):
    customer = make_user(db, UserRole.CUSTOMER)
    ticket = make_completed_ticket(db, customer)

    response = client.post(
        f"/api/v1/tickets/{ticket.id}/feedback",
        headers=headers_for(customer),
        json=payload,
    )

    assert response.status_code == 422
    assert db.query(TicketFeedback).filter_by(ticket_id=ticket.id).count() == 0
