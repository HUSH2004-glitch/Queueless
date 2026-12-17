"""Stable, language-neutral API error envelopes.

The client translates ``code``. ``detail`` is intentionally the code rather
than an English sentence so API responses never become the source of UI copy.
"""
import re
from typing import Any

from fastapi import HTTPException, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse


def _code_from_text(value: str) -> str:
    words = re.findall(r"[A-Za-z0-9]+", value)
    return "ERROR_" + "_".join(words).upper()[:96]


def error_payload(detail: Any, *, status_code: int) -> dict[str, Any]:
    if isinstance(detail, dict):
        code = str(detail.get("code") or "REQUEST_FAILED")
        params = detail.get("params")
        if not isinstance(params, dict):
            params = {}
        return {"code": code, "detail": code, "params": params}
    if isinstance(detail, str):
        code = _code_from_text(detail)
    else:
        code = "HTTP_ERROR_" + str(status_code)
    return {"code": code, "detail": code, "params": {}}


async def http_exception_handler(_request: Request, exc: HTTPException) -> JSONResponse:
    return JSONResponse(
        status_code=exc.status_code,
        headers=exc.headers,
        content=error_payload(exc.detail, status_code=exc.status_code),
    )


async def validation_exception_handler(
    _request: Request, exc: RequestValidationError
) -> JSONResponse:
    fields = [".".join(str(part) for part in item.get("loc", [])) for item in exc.errors()]
    return JSONResponse(
        status_code=422,
        content={
            "code": "VALIDATION_ERROR",
            "detail": "VALIDATION_ERROR",
            "params": {"fields": fields},
        },
    )
