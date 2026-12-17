from datetime import datetime, timezone
from uuid import uuid4

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import select

from app.core.database import get_db
from app.core.security import create_access_token
from app.features.auth.models import UserRole
from app.features.businesses.models import Business
from app.features.queues.models import Queue, QueueStatus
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


def authenticated_user(db, role=UserRole.BUSINESS_OWNER):
    user = make_user(db, role=role)
    token = create_access_token(user.id)
    return user, {"Authorization": f"Bearer {token}"}


def create_business(client, headers, **overrides):
    payload = {
        "name": "Central Barber",
        "category": "BARBER",
        "latitude": 0,
        "longitude": 1,
    }
    payload.update(overrides)
    return client.post("/api/v1/businesses", headers=headers, json=payload)


def test_owner_creates_business_with_closed_queue(client, db):
    owner, headers = authenticated_user(db)

    response = create_business(client, headers)

    assert response.status_code == 201
    business_id = response.json()["id"]
    queue = db.scalar(select(Queue).where(Queue.business_id == business_id))
    assert queue is not None
    assert response.json()["queue_id"] == str(queue.id)
    assert queue.status == QueueStatus.CLOSED
    assert response.json()["queue_status"] == "CLOSED"
    assert response.json()["owner_id"] == str(owner.id)


def test_owner_can_load_business_after_sign_in(client, db):
    _, owner_headers = authenticated_user(db)
    created = create_business(client, owner_headers, name="Private Shop")
    business_id = created.json()["id"]
    client.patch(
        f"/api/v1/businesses/{business_id}",
        headers=owner_headers,
        json={"is_active": False},
    )

    owned = client.get("/api/v1/businesses/mine", headers=owner_headers)
    customer_headers = authenticated_user(db, UserRole.CUSTOMER)[1]
    denied = client.get("/api/v1/businesses/mine", headers=customer_headers)

    assert owned.status_code == 200
    assert len(owned.json()) == 1
    assert owned.json()[0]["id"] == business_id
    assert owned.json()[0]["is_active"] is False
    assert owned.json()[0]["queue_id"] == created.json()["queue_id"]
    assert denied.status_code == 403


def test_customer_cannot_create_business(client, db):
    _, headers = authenticated_user(db, UserRole.CUSTOMER)

    response = create_business(client, headers)

    assert response.status_code == 403


def test_owner_can_create_only_one_business(client, db):
    _, headers = authenticated_user(db)
    assert create_business(client, headers).status_code == 201

    duplicate = create_business(client, headers, name="Second Business")

    assert duplicate.status_code == 409


def test_other_owner_cannot_edit_business_or_its_service(client, db):
    _, owner_a_headers = authenticated_user(db)
    _, owner_b_headers = authenticated_user(db)
    business = create_business(client, owner_a_headers)
    business_id = business.json()["id"]
    service = client.post(
        f"/api/v1/businesses/{business_id}/services",
        headers=owner_a_headers,
        json={"name": "Haircut", "expected_duration_min": 25},
    )
    service_id = service.json()["id"]

    business_update = client.patch(
        f"/api/v1/businesses/{business_id}",
        headers=owner_b_headers,
        json={"name": "Not My Business"},
    )
    service_update = client.patch(
        f"/api/v1/services/{service_id}",
        headers=owner_b_headers,
        json={"name": "Not My Service"},
    )

    assert service.status_code == 201
    assert business_update.status_code == 403
    assert service_update.status_code == 403


@pytest.mark.parametrize("duration", [0, -1])
def test_nonpositive_service_duration_is_rejected(client, db, duration):
    _, headers = authenticated_user(db)
    business_id = create_business(client, headers).json()["id"]

    create_response = client.post(
        f"/api/v1/businesses/{business_id}/services",
        headers=headers,
        json={"name": "Invalid Duration", "expected_duration_min": duration},
    )
    valid_service = client.post(
        f"/api/v1/businesses/{business_id}/services",
        headers=headers,
        json={"name": "Valid Service", "expected_duration_min": 20},
    )
    update_response = client.patch(
        f"/api/v1/services/{valid_service.json()['id']}",
        headers=headers,
        json={"expected_duration_min": duration},
    )

    assert create_response.status_code == 422
    assert valid_service.status_code == 201
    assert update_response.status_code == 422


def test_public_search_filters_name_category_and_includes_distance(client, db):
    _, first_owner_headers = authenticated_user(db)
    _, second_owner_headers = authenticated_user(db)
    create_business(client, first_owner_headers)
    create_business(
        client,
        second_owner_headers,
        name="Central Clinic",
        category="CLINIC",
        latitude=None,
        longitude=None,
    )

    by_name = client.get("/api/v1/businesses", params={"q": "central"})
    by_category = client.get(
        "/api/v1/businesses",
        params={"category": "BARBER", "lat": 0, "lng": 0},
    )

    assert by_name.status_code == 200
    assert {business["name"] for business in by_name.json()} == {
        "Central Barber",
        "Central Clinic",
    }
    assert by_category.status_code == 200
    barber = by_category.json()[0]
    assert barber["category"] == "BARBER"
    assert barber["distance_km"] == pytest.approx(111.195, abs=0.01)
    assert barber["queue_status"] == "CLOSED"
    assert barber["queue_id"] is not None


def test_public_service_list_hides_deactivated_services(client, db):
    _, headers = authenticated_user(db)
    business_id = create_business(client, headers).json()["id"]
    service = client.post(
        f"/api/v1/businesses/{business_id}/services",
        headers=headers,
        json={"name": "Consultation", "expected_duration_min": 30},
    )

    deactivated = client.patch(
        f"/api/v1/services/{service.json()['id']}",
        headers=headers,
        json={"is_active": False},
    )
    public_list = client.get(f"/api/v1/businesses/{business_id}/services")

    assert deactivated.status_code == 200
    assert deactivated.json()["is_active"] is False
    assert public_list.status_code == 200
    assert public_list.json() == []


def test_owner_service_list_includes_deactivated_services(client, db):
    _, headers = authenticated_user(db)
    business_id = create_business(client, headers).json()["id"]
    service = client.post(
        f"/api/v1/businesses/{business_id}/services",
        headers=headers,
        json={"name": "Consultation", "expected_duration_min": 30},
    )
    service_id = service.json()["id"]
    client.patch(
        f"/api/v1/services/{service_id}",
        headers=headers,
        json={"is_active": False},
    )

    managed = client.get(
        f"/api/v1/businesses/{business_id}/services/manage",
        headers=headers,
    )
    customer_headers = authenticated_user(db, UserRole.CUSTOMER)[1]
    denied = client.get(
        f"/api/v1/businesses/{business_id}/services/manage",
        headers=customer_headers,
    )

    assert managed.status_code == 200
    assert managed.json() == [
        {
            "id": service_id,
            "business_id": business_id,
            "name": "Consultation",
                "name_ur": None,
            "expected_duration_min": 30,
            "is_active": False,
        }
    ]
    assert denied.status_code == 403


def test_public_lists_hide_inactive_businesses_and_unknown_details_are_404(
    client, db
):
    _, headers = authenticated_user(db)
    business = create_business(client, headers)
    business_id = business.json()["id"]
    assert client.patch(
        f"/api/v1/businesses/{business_id}",
        headers=headers,
        json={"is_active": False},
    ).status_code == 200

    public_list = client.get("/api/v1/businesses")
    unknown_business = client.get(
        f"/api/v1/businesses/{business.json()['id']}"
    )
    unknown_owned_business = client.patch(
        f"/api/v1/businesses/{uuid4()}",
        headers=headers,
        json={"name": "Missing"},
    )
    unknown_service = client.patch(
        f"/api/v1/services/{uuid4()}",
        headers=headers,
        json={"is_active": False},
    )

    assert public_list.status_code == 200
    assert all(item["id"] != business_id for item in public_list.json())
    assert unknown_business.status_code == 404
    assert unknown_owned_business.status_code == 404
    assert unknown_service.status_code == 404


def test_suspended_business_is_hidden_from_public_search(client, db):
    owner, headers = authenticated_user(db)
    created = create_business(client, headers)
    business = db.get(Business, created.json()["id"])
    business.suspended_at = datetime.now(timezone.utc)
    business.suspended_reason = "Under review"
    db.commit()

    public_list = client.get("/api/v1/businesses")
    owned_list = client.get("/api/v1/businesses/mine", headers=headers)

    assert public_list.status_code == 200
    assert created.json()["id"] not in {
        item["id"] for item in public_list.json()
    }
    assert owned_list.status_code == 200
    assert owned_list.json()[0]["owner_id"] == str(owner.id)


def test_suspended_business_queue_cannot_be_opened(client, db):
    _, headers = authenticated_user(db)
    created = create_business(client, headers)
    business = db.get(Business, created.json()["id"])
    business.suspended_at = datetime.now(timezone.utc)
    db.commit()

    response = client.post(
        f"/api/v1/queues/{created.json()['queue_id']}/open",
        headers=headers,
    )

    assert response.status_code == 403
    assert response.json()["code"] == "BUSINESS_SUSPENDED"


def test_customer_cannot_join_suspended_business_queue(client, db):
    business, service, queue, _ = make_business(db)
    queue.status = QueueStatus.OPEN
    business.suspended_at = datetime.now(timezone.utc)
    _, customer_headers = authenticated_user(db, UserRole.CUSTOMER)

    response = client.post(
        f"/api/v1/queues/{queue.id}/join",
        headers=customer_headers,
        json={"service_id": str(service.id)},
    )

    assert response.status_code == 403
    assert response.json()["code"] == "BUSINESS_SUSPENDED"
