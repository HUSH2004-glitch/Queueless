from decimal import Decimal
import pytest
from fastapi.testclient import TestClient
from sqlalchemy.exc import IntegrityError

from app.core.database import get_db
from app.features.auth.models import User
from app.features.preferences.models import UserPreferences
from app.main import app
from tests.features.auth.test_auth import register_and_login


@pytest.fixture
def client(db):
    def override_get_db():
        yield db

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.pop(get_db, None)


def test_preferences_require_authentication(client):
    get_res = client.get("/api/v1/users/me/preferences")
    put_res = client.put("/api/v1/users/me/preferences", json={"theme": "dark"})

    assert get_res.status_code == 401
    assert put_res.status_code == 401


def test_get_preferences_creates_defaults_if_missing(client, db):
    _, login = register_and_login(client)
    headers = {"Authorization": f"Bearer {login['access_token']}"}
    user_id = login["user"]["id"]

    assert db.get(UserPreferences, user_id) is None

    response = client.get("/api/v1/users/me/preferences", headers=headers)

    assert response.status_code == 200
    body = response.json()
    assert body["user_id"] == user_id
    assert body["theme"] == "system"
    assert body["minimal_mode"] is False
    assert body["text_scale"] == 1.0
    assert body["high_contrast"] is False
    assert body["large_buttons"] is False
    assert body["reduce_motion"] is False
    assert body["voice_enabled"] is False
    assert body["voice_frequency"] == "off"
    assert db.get(UserPreferences, user_id) is not None


def test_put_preferences_persists_and_isolates_users(client, db):
    _, login_a = register_and_login(client)
    _, login_b = register_and_login(client)
    headers_a = {"Authorization": f"Bearer {login_a['access_token']}"}
    headers_b = {"Authorization": f"Bearer {login_b['access_token']}"}

    payload = {
        "theme": "dark",
        "minimal_mode": True,
        "text_scale": 1.5,
        "high_contrast": True,
        "large_buttons": True,
        "reduce_motion": True,
        "voice_enabled": True,
        "voice_frequency": "every_change",
    }
    put_res = client.put(
        "/api/v1/users/me/preferences",
        headers=headers_a,
        json=payload,
    )
    assert put_res.status_code == 200
    body_a = put_res.json()
    for key, value in payload.items():
        assert body_a[key] == value

    # Re-read persists for user A while user B retains untouched defaults.
    get_a = client.get("/api/v1/users/me/preferences", headers=headers_a)
    get_b = client.get("/api/v1/users/me/preferences", headers=headers_b)
    assert get_a.status_code == 200
    assert get_a.json()["theme"] == "dark"
    assert get_a.json()["text_scale"] == 1.5
    assert get_b.status_code == 200
    assert get_b.json()["theme"] == "system"
    assert get_b.json()["minimal_mode"] is False
    assert get_b.json()["text_scale"] == 1.0

    # Extra user_id field cannot be injected.
    forged = client.put(
        "/api/v1/users/me/preferences",
        headers=headers_a,
        json={**payload, "user_id": login_b["user"]["id"]},
    )
    assert forged.status_code == 422


def test_reminder_preferences_validate_allowed_unique_values(client):
    _, login = register_and_login(client)
    headers = {"Authorization": f"Bearer {login['access_token']}"}
    valid = client.put(
        "/api/v1/users/me/preferences",
        headers=headers,
        json={"reminder_minutes": [15, 60], "reminders_enabled": False},
    )
    invalid = client.put(
        "/api/v1/users/me/preferences",
        headers=headers,
        json={"reminder_minutes": [7, 60]},
    )
    duplicate = client.put(
        "/api/v1/users/me/preferences",
        headers=headers,
        json={"reminder_minutes": [30, 30]},
    )
    assert valid.status_code == 200
    assert valid.json()["reminder_minutes"] == [60, 15]
    assert valid.json()["reminders_enabled"] is False
    assert invalid.status_code == 422
    assert duplicate.status_code == 422


@pytest.mark.parametrize("bad_scale", [0.99, 0.5, 2.01, 3.0])
def test_out_of_range_text_scale_returns_422(client, bad_scale):
    _, login = register_and_login(client)
    headers = {"Authorization": f"Bearer {login['access_token']}"}

    response = client.put(
        "/api/v1/users/me/preferences",
        headers=headers,
        json={"text_scale": bad_scale},
    )

    assert response.status_code == 422


@pytest.mark.parametrize(
    "payload",
    [
        {"theme": "neon"},
        {"voice_frequency": "always"},
    ],
)
def test_invalid_theme_or_voice_frequency_returns_422(client, payload):
    _, login = register_and_login(client)
    headers = {"Authorization": f"Bearer {login['access_token']}"}

    response = client.put(
        "/api/v1/users/me/preferences",
        headers=headers,
        json=payload,
    )

    assert response.status_code == 422


@pytest.mark.parametrize(
    "bad_kwargs",
    [
        {"theme": "sepia"},
        {"text_scale": Decimal("2.50")},
        {"text_scale": Decimal("0.80")},
        {"voice_frequency": "hourly"},
    ],
)
def test_database_check_constraints_enforce_preferences_ranges(client, db, bad_kwargs):
    _, login = register_and_login(client)
    user = db.get(User, login["user"]["id"])
    assert user is not None

    row = UserPreferences(user_id=user.id, **bad_kwargs)
    db.add(row)
    with pytest.raises(IntegrityError):
        db.flush()
    db.rollback()
