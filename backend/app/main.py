"""FastAPI entry point."""
import logging

from fastapi import Depends, FastAPI
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.cors import cors_origin_options
from app.core.config import settings
from app.core.database import get_db
from app.features.analytics.router import router as analytics_router
from app.features.auth.router import router as auth_router
from app.features.businesses.router import router as businesses_router
from app.features.feedback.router import router as feedback_router
from app.features.notifications.router import router as notifications_router
from app.features.preferences.router import router as preferences_router
from app.features.queues.router import router as queues_router
from app.features.realtime.router import router as realtime_router

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s"
)
logger = logging.getLogger("queueless")

app = FastAPI(title="QueueLess API", version="0.1.0")
app.add_middleware(CORSMiddleware, **cors_origin_options(settings.CORS_ORIGINS))
app.include_router(auth_router, prefix="/api/v1")
app.include_router(analytics_router, prefix="/api/v1")
app.include_router(businesses_router, prefix="/api/v1")
app.include_router(feedback_router, prefix="/api/v1")
app.include_router(notifications_router, prefix="/api/v1")
app.include_router(preferences_router, prefix="/api/v1")
app.include_router(queues_router, prefix="/api/v1")
app.include_router(realtime_router)


@app.get("/health", tags=["health"])
def health(db: Session = Depends(get_db)) -> dict:
    """Report that the API is up and the database answers `SELECT 1`."""
    db.execute(text("SELECT 1"))
    return {"status": "ok", "env": settings.ENV, "database": "connected"}
