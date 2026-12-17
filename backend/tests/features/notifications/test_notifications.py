from datetime import datetime, timedelta, timezone

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import select

from app.core.database import get_db
from app.core.security import create_access_token
from app.features.auth.models import User, UserRole
from app.features.notifications.models import Notification
from app.features.queues.models import QueueStatus
from app.features.realtime.manager import manager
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


def test_join_and_business_actions_create_one_localized_notification_each(
    client,
    db,
):
    business, service, queue, _ = make_business(db)
    queue.status = QueueStatus.OPEN
    customer = make_user(db, UserRole.CUSTOMER)
    owner = db.get(User, business.owner_id)

    joined = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=headers_for(customer),
        json={"service_id": str(service.id)},
    )
    duplicate_join = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=headers_for(customer),
        json={"service_id": str(service.id)},
    )
    called = client.post(
        f"/api/v1/queues/{queue.id}/call-next",
        headers=headers_for(owner),
    )
    cancelled = client.post(
        f"/api/v1/tickets/{joined.json()['id']}/cancel",
        headers=headers_for(owner),
    )

    rows = db.scalars(
        select(Notification)
        .where(Notification.user_id == customer.id)
        .order_by(Notification.created_at, Notification.id)
    ).all()
    assert joined.status_code == 201
    assert duplicate_join.status_code == 409
    assert called.status_code == 200
    assert cancelled.status_code == 200
    assert len(rows) == 3
    notifications_by_type = {row.type: row for row in rows}
    assert set(notifications_by_type) == {
        "ticket_joined",
        "your_turn",
        "ticket_cancelled",
    }
    joined_notification = notifications_by_type["ticket_joined"]
    assert joined_notification.title_key == "notificationTicketJoinedTitle"
    assert joined_notification.body_key == "notificationTicketJoinedBody"
    assert joined_notification.params["ticket_number"] == 1
    assert joined_notification.params["business_name"] == business.name


def test_notification_pages_are_newest_first(client, db):
    customer = make_user(db, UserRole.CUSTOMER)
    created_at = datetime(2026, 1, 1, tzinfo=timezone.utc)
    notifications = [
        Notification(
            user_id=customer.id,
            type="ticket_joined",
            title_key="notificationTicketJoinedTitle",
            body_key="notificationTicketJoinedBody",
            params={"ticket_number": ticket_number},
            created_at=created_at + timedelta(minutes=ticket_number),
        )
        for ticket_number in (1, 2, 3)
    ]
    db.add_all(notifications)
    db.flush()

    newest_page = client.get(
        "/api/v1/notifications?limit=1&offset=0",
        headers=headers_for(customer),
    )
    next_page = client.get(
        "/api/v1/notifications?limit=1&offset=1",
        headers=headers_for(customer),
    )

    assert newest_page.status_code == 200
    assert newest_page.json()["total"] == 3
    assert newest_page.json()["items"][0]["params"]["ticket_number"] == 3
    assert next_page.json()["items"][0]["params"]["ticket_number"] == 2


def test_ahead_thresholds_are_created_once_when_tickets_complete(client, db):
    business, service, queue, _ = make_business(db)
    queue.status = QueueStatus.OPEN
    owner = db.get(User, business.owner_id)
    customers = [make_user(db, UserRole.CUSTOMER) for _ in range(4)]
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
    client.post(
        f"/api/v1/tickets/{tickets[0]['id']}/serve",
        headers=headers_for(owner),
    )
    completed = client.post(
        f"/api/v1/tickets/{tickets[0]['id']}/complete",
        headers=headers_for(owner),
    )

    ahead_two = db.scalars(
        select(Notification).where(Notification.user_id == customers[3].id)
    ).all()
    ahead_one = db.scalars(
        select(Notification).where(Notification.user_id == customers[2].id)
    ).all()
    assert completed.status_code == 200
    assert [notification.type for notification in ahead_two] == [
        "ticket_joined",
        "people_ahead_2",
    ]
    assert [notification.type for notification in ahead_one] == [
        "ticket_joined",
        "people_ahead_1",
    ]
    assert ahead_two[-1].params["ahead"] == 2
    assert ahead_one[-1].params["ahead"] == 1


def test_list_read_and_unread_count_are_scoped_to_current_user(client, db):
    customer_a = make_user(db, UserRole.CUSTOMER)
    customer_b = make_user(db, UserRole.CUSTOMER)
    notification_a = Notification(
        user_id=customer_a.id,
        type="ticket_joined",
        title_key="notificationTicketJoinedTitle",
        body_key="notificationTicketJoinedBody",
        params={"ticket_number": 4},
    )
    notification_b = Notification(
        user_id=customer_b.id,
        type="ticket_joined",
        title_key="notificationTicketJoinedTitle",
        body_key="notificationTicketJoinedBody",
        params={"ticket_number": 9},
    )
    db.add_all([notification_a, notification_b])
    db.flush()

    headers_a = headers_for(customer_a)
    headers_b = headers_for(customer_b)
    listed = client.get("/api/v1/notifications?limit=10&offset=0", headers=headers_a)
    unread = client.get("/api/v1/notifications/unread-count", headers=headers_a)
    forbidden_read = client.post(
        f"/api/v1/notifications/{notification_b.id}/read",
        headers=headers_a,
    )
    read = client.post(
        f"/api/v1/notifications/{notification_a.id}/read",
        headers=headers_a,
    )
    marked_all = client.post(
        "/api/v1/notifications/read-all",
        headers=headers_b,
    )

    assert listed.status_code == 200
    assert listed.json()["total"] == 1
    assert listed.json()["items"][0]["id"] == str(notification_a.id)
    assert unread.json() == {"unread_count": 1}
    assert forbidden_read.status_code == 404
    assert read.status_code == 200
    assert read.json()["read_at"] is not None
    assert marked_all.status_code == 200
    assert marked_all.json() == {"marked_read": 1}
    assert client.get(
        "/api/v1/notifications/unread-count",
        headers=headers_for(customer_b),
    ).json() == {"unread_count": 0}


def test_user_websocket_receives_only_notifications_in_its_room(
    client,
    db,
    monkeypatch,
):
    business, service, queue, _ = make_business(db)
    queue.status = QueueStatus.OPEN
    customer_a = make_user(db, UserRole.CUSTOMER)
    customer_b = make_user(db, UserRole.CUSTOMER)
    token_a = create_access_token(customer_a.id)
    token_b = create_access_token(customer_b.id)
    delivery_targets = []
    send_to_user = manager.send_to_user

    async def record_delivery(user_id, message):
        delivery_targets.append(user_id)
        await send_to_user(user_id, message)

    monkeypatch.setattr(manager, "send_to_user", record_delivery)

    with client.websocket_connect(f"/ws/notifications?token={token_a}") as socket_a:
        with client.websocket_connect(
            f"/ws/notifications?token={token_b}"
        ) as socket_b:
            response = client.post(
                f"/api/v1/queues/{queue.id}/join",
                headers=headers_for(customer_a),
                json={"service_id": str(service.id)},
            )
            pushed = socket_a.receive_json()

            assert response.status_code == 201
            assert pushed["type"] == "notification"
            assert pushed["notification"]["user_id"] == str(customer_a.id)
            assert manager.user_connection_count(customer_a.id) == 1
            assert manager.user_connection_count(customer_b.id) == 1
            assert delivery_targets == [customer_a.id]


def test_queue_close_notifies_each_expired_customer_once(client, db):
    business, service, queue, _ = make_business(db)
    queue.status = QueueStatus.OPEN
    owner = db.get(User, business.owner_id)
    customers = [make_user(db, UserRole.CUSTOMER) for _ in range(2)]

    ticket_ids = []
    for customer in customers:
        response = client.post(
            f"/api/v1/queues/{queue.id}/join",
            headers=headers_for(customer),
            json={"service_id": str(service.id)},
        )
        assert response.status_code == 201
        ticket_ids.append(response.json()["id"])

    closed = client.post(
        f"/api/v1/queues/{queue.id}/close",
        headers=headers_for(owner),
    )
    assert closed.status_code == 200
    for customer, ticket_id in zip(customers, ticket_ids):
        notifications = db.scalars(
            select(Notification).where(Notification.user_id == customer.id)
        ).all()
        assert [notification.type for notification in notifications] == [
            "ticket_joined",
            "ticket_expired",
        ]
        assert notifications[-1].params["ticket_id"] == ticket_id


def test_notification_websocket_rejects_bad_token(client, db):
    from starlette.websockets import WebSocketDisconnect

    with pytest.raises(WebSocketDisconnect) as disconnected:
        with client.websocket_connect("/ws/notifications?token=invalid"):
            pass

    assert disconnected.value.code == 1008
