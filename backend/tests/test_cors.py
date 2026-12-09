import pytest
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.testclient import TestClient

from app.core.cors import cors_origin_options
from app.main import app as api_app


def test_api_app_installs_cors_middleware():
    assert any(
        middleware.cls is CORSMiddleware for middleware in api_app.user_middleware
    )


@pytest.fixture
def cors_client():
    app = FastAPI()
    app.add_middleware(
        CORSMiddleware,
        **cors_origin_options(
            "http://localhost:*,http://127.0.0.1:*,https://app.example.com"
        ),
    )

    @app.post("/resource")
    def resource():
        return {"ok": True}

    return TestClient(app)


@pytest.mark.parametrize(
    "origin",
    [
        "http://localhost:5173",
        "http://127.0.0.1:8000",
        "https://app.example.com",
    ],
)
def test_cors_preflight_allows_configured_origins(cors_client, origin):
    response = cors_client.options(
        "/resource",
        headers={
            "Origin": origin,
            "Access-Control-Request-Method": "POST",
            "Access-Control-Request-Headers": "authorization,content-type",
        },
    )

    assert response.status_code == 200
    assert response.headers["access-control-allow-origin"] == origin


def test_cors_preflight_rejects_unconfigured_origin(cors_client):
    response = cors_client.options(
        "/resource",
        headers={
            "Origin": "https://untrusted.example",
            "Access-Control-Request-Method": "POST",
        },
    )

    assert response.status_code == 400
    assert "access-control-allow-origin" not in response.headers


def test_cors_rejects_wildcards_outside_the_port():
    with pytest.raises(ValueError, match="only for origin ports"):
        cors_origin_options("https://*.example.com")
