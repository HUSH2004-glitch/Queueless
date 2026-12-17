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


def test_suspended_account_login_returns_explicit_forbidden_code(client, db):
    payload = registration_payload()
    assert client.post("/api/v1/auth/register", json=payload).status_code == 201
    user = db.query(User).filter_by(email=payload["email"].lower()).one()
    user.suspended_at = datetime.now(timezone.utc)
    user.suspended_reason = "Policy review"
    db.commit()

    response = client.post(
        "/api/v1/auth/login",
        json={"email": payload["email"], "password": payload["password"]},
    )

    assert response.status_code == 403
    assert response.json()["code"] == "ACCOUNT_SUSPENDED"
    assert user.is_active is True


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


def test_accessibility_preferences_can_be_saved_to_profile(client, db):
    payload, login_response = register_and_login(client)
    headers = {"Authorization": f"Bearer {login_response['access_token']}"}
    preferences = {
        "text_scale": 2.0,
        "high_contrast": True,
        "large_buttons": True,
        "announcement_frequency": "once",
    }

    response = client.patch(
        "/api/v1/users/me",
        headers=headers,
        json={"accessibility_preferences": preferences},
    )

    assert response.status_code == 200
    assert response.json()["accessibility_preferences"] == preferences
    user = db.query(User).filter_by(email=payload["email"].lower()).one()
    assert user.accessibility_preferences == preferences


def test_unsupported_accessibility_settings_are_rejected(client):
    _, login_response = register_and_login(client)
    headers = {"Authorization": f"Bearer {login_response['access_token']}"}

    response = client.patch(
        "/api/v1/users/me",
        headers=headers,
        json={
            "accessibility_preferences": {
                "text_scale": 1.3,
                "high_contrast": False,
                "large_buttons": False,
                "announcement_frequency": "hourly",
            }
        },
    )

    assert response.status_code == 422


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


def test_patch_profile_validates_lengths_and_rejects_privileged_fields(client, db):
    payload, login_response = register_and_login(client)
    headers = {"Authorization": f"Bearer {login_response['access_token']}"}

    # Cannot change role, email, or is_active.
    for forbidden_payload in [
        {"role": "ADMIN"},
        {"email": "hijack@example.com"},
        {"is_active": False},
    ]:
        res = client.patch("/api/v1/users/me", headers=headers, json=forbidden_payload)
        assert res.status_code == 422

    # Invalid lengths for full_name / phone rejected.
    for invalid_payload in [
        {"full_name": "A"},
        {"full_name": "   "},
        {"full_name": "x" * 121},
        {"phone": "123456"},
        {"phone": "1" * 33},
    ]:
        res = client.patch("/api/v1/users/me", headers=headers, json=invalid_payload)
        assert res.status_code == 422

    # Valid update succeeds and preserves role/email/is_active.
    ok = client.patch(
        "/api/v1/users/me",
        headers=headers,
        json={"full_name": "Updated Name", "phone": "+923001234567", "language": "ur"},
    )
    assert ok.status_code == 200
    assert ok.json()["full_name"] == "Updated Name"
    assert ok.json()["phone"] == "+923001234567"
    assert ok.json()["role"] == "CUSTOMER"
    assert ok.json()["email"] == payload["email"].lower()
    assert ok.json()["is_active"] is True


def test_change_password_success_and_login_with_new_password(client, db):
    payload, login_response = register_and_login(client)
    headers = {"Authorization": f"Bearer {login_response['access_token']}"}

    res = client.post(
        "/api/v1/users/me/change-password",
        headers=headers,
        json={
            "current_password": payload["password"],
            "new_password": "NewQueuePass456",
        },
    )
    assert res.status_code == 200

    user = db.query(User).filter_by(email=payload["email"].lower()).one()
    assert user.password_hash.startswith("$argon2id$")

    old_login = client.post(
        "/api/v1/auth/login",
        json={"email": payload["email"], "password": payload["password"]},
    )
    assert old_login.status_code == 401

    new_login = client.post(
        "/api/v1/auth/login",
        json={"email": payload["email"], "password": "NewQueuePass456"},
    )
    assert new_login.status_code == 200


def test_change_password_rejects_wrong_current_and_weak_new_password(client):
    payload, login_response = register_and_login(client)
    headers = {"Authorization": f"Bearer {login_response['access_token']}"}

    wrong_current = client.post(
        "/api/v1/users/me/change-password",
        headers=headers,
        json={
            "current_password": "WrongPassword999",
            "new_password": "NewQueuePass456",
        },
    )
    assert wrong_current.status_code in (400, 401)

    for weak in ["short1", "12345678", "onlyletters"]:
        weak_res = client.post(
            "/api/v1/users/me/change-password",
            headers=headers,
            json={
                "current_password": payload["password"],
                "new_password": weak,
            },
        )
        assert weak_res.status_code == 422

    unauth = client.post(
        "/api/v1/users/me/change-password",
        json={
            "current_password": payload["password"],
            "new_password": "NewQueuePass456",
        },
    )
    assert unauth.status_code == 401
