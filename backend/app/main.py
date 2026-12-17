"""FastAPI entry point."""
import asyncio
from contextlib import asynccontextmanager
from datetime import datetime, timezone
import logging

from fastapi import Depends, FastAPI
from fastapi.exceptions import RequestValidationError
from fastapi import HTTPException
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.cors import cors_origin_options
from app.core.config import settings
from app.core.database import get_db
from app.core.database import SessionLocal
from app.core.errors import http_exception_handler, validation_exception_handler
from app.features.admin.router import router as admin_router
from app.features.analytics.router import router as analytics_router
from app.features.auth.router import router as auth_router
from app.features.businesses.router import router as businesses_router
from app.features.feedback.router import router as feedback_router
from app.features.notifications.router import router as notifications_router
from app.features.preferences.router import router as preferences_router
from app.features.queues.router import router as queues_router
from app.features.reports.router import router as reports_router
from app.features.realtime.router import router as realtime_router
from app.features.notifications.scheduler import process_due_notification_jobs

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s"
)
logger = logging.getLogger("queueless")

async def _notification_worker_loop() -> None:
    """Run the v1 worker in-process; Celery can call the same processor later."""
    while True:
        db = SessionLocal()
        try:
            process_due_notification_jobs(db, now=datetime.now(timezone.utc))
        finally:
            db.close()
        await asyncio.sleep(30)


@asynccontextmanager
async def lifespan(_app: FastAPI):
    worker = asyncio.create_task(_notification_worker_loop())
    try:
        yield
    finally:
        worker.cancel()
        await asyncio.gather(worker, return_exceptions=True)


app = FastAPI(title="QueueLess API", version="0.1.0", lifespan=lifespan)
app.add_exception_handler(HTTPException, http_exception_handler)
app.add_exception_handler(RequestValidationError, validation_exception_handler)
app.add_middleware(CORSMiddleware, **cors_origin_options(settings.CORS_ORIGINS))
app.include_router(auth_router, prefix="/api/v1")
app.include_router(admin_router, prefix="/api/v1")
app.include_router(analytics_router, prefix="/api/v1")
app.include_router(businesses_router, prefix="/api/v1")
app.include_router(feedback_router, prefix="/api/v1")
app.include_router(notifications_router, prefix="/api/v1")
app.include_router(preferences_router, prefix="/api/v1")
app.include_router(queues_router, prefix="/api/v1")
app.include_router(reports_router, prefix="/api/v1")
app.include_router(realtime_router)


@app.get("/health", tags=["health"])
def health(db: Session = Depends(get_db)) -> dict:
    """Report that the API is up and the database answers `SELECT 1`."""
    db.execute(text("SELECT 1"))
    return {"status": "ok", "env": settings.ENV, "database": "connected"}
