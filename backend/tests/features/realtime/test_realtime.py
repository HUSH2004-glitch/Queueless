import pytest
from fastapi.testclient import TestClient
from starlette.websockets import WebSocketDisconnect

from app.core.database import get_db
from app.core.security import create_access_token
from app.features.auth.models import User, UserRole
from app.features.queues.models import QueueStatus
from app.features.realtime.manager import manager
from app.main import app
from tests.helpers import make_business, make_ticket, make_user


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


def make_open_queue_with_tickets(db, ticket_count=1):
    business, service, queue, session = make_business(db)
    owner = db.get(User, business.owner_id)
    customers = [
        make_user(db, role=UserRole.CUSTOMER)
        for _ in range(ticket_count)
    ]
    queue.status = QueueStatus.OPEN
    queue.version = ticket_count
    session.next_sequence = ticket_count + 1
    tickets = [
        make_ticket(db, queue, session, service, sequence, customer=customer)
        for sequence, customer in enumerate(customers, start=1)
    ]
    db.flush()
    return queue, owner, tickets


def test_same_queue_clients_receive_called_event_and_disconnect_cleanup(client, db):
    queue, owner, tickets = make_open_queue_with_tickets(db)
    token = create_access_token(owner.id)
    socket_path = f"/ws/queues/{queue.id}?token={token}"

    with client.websocket_connect(socket_path) as first:
        first_snapshot = first.receive_json()
        with client.websocket_connect(socket_path) as second:
            second_snapshot = second.receive_json()
            assert first_snapshot["type"] == "snapshot"
            assert second_snapshot["snapshot"] == first_snapshot["snapshot"]
            assert manager.connection_count(queue.id) == 2

            response = client.post(
                f"/api/v1/queues/{queue.id}/call-next",
                headers=headers_for(owner),
            )
            first_event = first.receive_json()
            second_event = second.receive_json()

            assert response.status_code == 200
            assert response.json()["id"] == str(tickets[0].id)
            assert first_event == second_event
            assert first_event["type"] == "called"
            assert first_event["queue_version"] == 2
            assert first_event["snapshot"] == {
                "status": "OPEN",
                "now_serving": 1,
                "waiting_count": 0,
                "version": 2,
            }
            assert "customer_id" not in first_event["snapshot"]
            assert "walkin_name" not in first_event["snapshot"]

    assert manager.connection_count(queue.id) == 0


def test_invalid_token_is_rejected(client, db):
    queue, _, _ = make_open_queue_with_tickets(db)

    with pytest.raises(WebSocketDisconnect) as disconnected:
        with client.websocket_connect(
            f"/ws/queues/{queue.id}?token=invalid-token"
        ):
            pass

    assert disconnected.value.code == 1008
    assert manager.connection_count(queue.id) == 0


def test_updates_are_isolated_to_the_subscribed_queue(client, db):
    first_queue, first_owner, _ = make_open_queue_with_tickets(db, ticket_count=2)
    second_queue, second_owner, _ = make_open_queue_with_tickets(db)
    token = create_access_token(second_owner.id)

    with client.websocket_connect(
        f"/ws/queues/{second_queue.id}?token={token}"
    ) as socket:
        socket.receive_json()

        first_response = client.post(
            f"/api/v1/queues/{first_queue.id}/call-next",
            headers=headers_for(first_owner),
        )
        second_response = client.post(
            f"/api/v1/queues/{second_queue.id}/call-next",
            headers=headers_for(second_owner),
        )
        received = socket.receive_json()

        assert first_response.status_code == 200
        assert second_response.status_code == 200
        assert received["type"] == "called"
        assert received["queue_version"] == 2
        assert received["snapshot"]["waiting_count"] == 0

    assert manager.connection_count(second_queue.id) == 0

