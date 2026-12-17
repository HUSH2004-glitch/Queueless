from app.core.errors import error_payload


def test_error_payload_never_uses_english_detail() -> None:
    payload = error_payload("Business not found", status_code=404)
    assert payload == {
        "code": "ERROR_BUSINESS_NOT_FOUND",
        "detail": "ERROR_BUSINESS_NOT_FOUND",
        "params": {},
    }


def test_error_payload_preserves_stable_code_and_params() -> None:
    payload = error_payload(
        {"code": "ACCOUNT_SUSPENDED", "message": "ignored", "params": {"x": 1}},
        status_code=403,
    )
    assert payload == {
        "code": "ACCOUNT_SUSPENDED",
        "detail": "ACCOUNT_SUSPENDED",
        "params": {"x": 1},
    }
