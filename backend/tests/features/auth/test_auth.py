from datetime import datetime, timedelta, timezone
from uuid import uuid4

import jwt
import pytest
from fastapi import HTTPException
from fastapi.testclient import TestClient

from app.core.config import settings
from app.core.database import get_db
from app.features.auth.deps import require_roles
from app.features.auth.models import User, UserRole
from app.main import app


@pytest.fixture
def client(db):
    def override_get_db():
        yield db

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.pop(get_db, None)


def registration_payload(**overrides):
    payload = {
        "email": f"{uuid4().hex}@Example.com",
        "password": "QueueLess123",
        "full_name": "Test Customer",
    }
    payload.update(overrides)
    return payload


def register_and_login(client, **overrides):
    payload = registration_payload(**overrides)
    registered = client.post("/api/v1/auth/register", json=payload)
    assert registered.status_code == 201
    logged_in = client.post(
        "/api/v1/auth/login",
        json={"email": payload["email"], "password": payload["password"]},
    )
    assert logged_in.status_code == 200
    return payload, logged_in.json()


def test_register_normalizes_email_and_stores_argon2_hash(client, db):
    payload = registration_payload()

    response = client.post("/api/v1/auth/register", json=payload)

    assert response.status_code == 201
    assert response.json()["email"] == payload["email"].lower()
    assert "password_hash" not in response.json()
    user = db.query(User).filter_by(email=payload["email"].lower()).one()
    assert user.password_hash.startswith("$argon2id$")


def test_registration_allows_business_owner_role(client):
    response = client.post(
        "/api/v1/auth/register",
        json=registration_payload(role="BUSINESS_OWNER"),
    )

    assert response.status_code == 201
    assert response.json()["role"] == "BUSINESS_OWNER"


def test_duplicate_email_is_rejected(client):
    payload = registration_payload(email="Same.Email@example.com")

    first = client.post("/api/v1/auth/register", json=payload)
    duplicate = client.post(
        "/api/v1/auth/register",
        json={**payload, "email": "same.email@EXAMPLE.com"},
    )

    assert first.status_code == 201
    assert duplicate.status_code == 409


@pytest.mark.parametrize(
    "password",
    ["short1", "12345678", "password"],
)
def test_weak_or_short_password_is_rejected(client, password):
    response = client.post(
        "/api/v1/auth/register",
        json=registration_payload(password=password),
    )

    assert response.status_code == 422


def test_wrong_password_is_rejected(client):
    payload = registration_payload()
    assert client.post("/api/v1/auth/register", json=payload).status_code == 201

    response = client.post(
        "/api/v1/auth/login",
        json={"email": payload["email"], "password": "WrongPassword123"},
    )

    assert response.status_code == 401


def test_unknown_email_is_rejected(client):
    response = client.post(
        "/api/v1/auth/login",
        json={"email": f"{uuid4().hex}@example.com", "password": "QueueLess123"},
    )

    assert response.status_code == 401


def test_login_returns_access_token_and_user(client):
    payload = registration_payload()
    assert client.post("/api/v1/auth/register", json=payload).status_code == 201

    response = client.post(
        "/api/v1/auth/login",
        json={"email": payload["email"], "password": payload["password"]},
    )

    assert response.status_code == 200
    assert response.json()["access_token"]
    assert response.json()["token_type"] == "bearer"
    assert response.json()["user"]["email"] == payload["email"].lower()


def test_current_user_requires_a_token(client):
    response = client.get("/api/v1/users/me")

    assert response.status_code == 401


def test_invalid_token_is_rejected(client):
    response = client.get(
        "/api/v1/users/me",
        headers={"Authorization": "Bearer not-a-valid-jwt"},
    )

    assert response.status_code == 401


def test_expired_token_is_rejected(client):
    token = jwt.encode(
        {
            "sub": str(uuid4()),
            "exp": datetime.now(timezone.utc) - timedelta(seconds=1),
        },
        settings.JWT_SECRET,
        algorithm=settings.JWT_ALGORITHM,
    )

    response = client.get(
        "/api/v1/users/me",
        headers={"Authorization": f"Bearer {token}"},
    )

    assert response.status_code == 401


def test_admin_role_cannot_be_registered(client):
    response = client.post(
        "/api/v1/auth/register",
        json=registration_payload(role="ADMIN"),
    )

    assert response.status_code == 422


def test_role_dependency_allows_only_database_role():
    user = User(
        email="owner@example.com",
        password_hash="unused",
        full_name="Business Owner",
        role=UserRole.BUSINESS_OWNER,
    )

    assert require_roles(UserRole.BUSINESS_OWNER)(current_user=user) is user
    with pytest.raises(HTTPException) as error:
        require_roles(UserRole.CUSTOMER)(current_user=user)
    assert error.value.status_code == 403


def test_profile_language_can_be_patched(client, db):
    payload, login_response = register_and_login(client)
    token = login_response["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    current_user = client.get("/api/v1/users/me", headers=headers)
    assert current_user.status_code == 200
    assert current_user.json()["email"] == payload["email"].lower()

    response = client.patch(
        "/api/v1/users/me",
        headers=headers,
        json={"language": "ur"},
    )

    assert response.status_code == 200
    assert response.json()["language"] == "ur"
    user = db.query(User).filter_by(email=payload["email"].lower()).one()
    assert user.language == "ur"


def test_inactive_user_cannot_use_an_access_token(client, db):
    payload, login_response = register_and_login(client)
    user = db.query(User).filter_by(email=payload["email"].lower()).one()
    user.is_active = False
    db.commit()

    response = client.get(
        "/api/v1/users/me",
        headers={"Authorization": f"Bearer {login_response['access_token']}"},
    )

    assert response.status_code == 401
