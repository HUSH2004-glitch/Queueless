"""FastAPI entry point."""
import logging

from fastapi import Depends, FastAPI
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import get_db
from app.features.auth.router import router as auth_router
from app.features.businesses.router import router as businesses_router
from app.features.queues.router import router as queues_router

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s"
)
logger = logging.getLogger("queueless")

app = FastAPI(title="QueueLess API", version="0.1.0")
app.include_router(auth_router, prefix="/api/v1")
app.include_router(businesses_router, prefix="/api/v1")
app.include_router(queues_router, prefix="/api/v1")


@app.get("/health", tags=["health"])
def health(db: Session = Depends(get_db)) -> dict:
    """Report that the API is up and the database answers `SELECT 1`."""
    db.execute(text("SELECT 1"))
    return {"status": "ok", "env": settings.ENV, "database": "connected"}
