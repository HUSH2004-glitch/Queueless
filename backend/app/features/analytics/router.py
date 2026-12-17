"""Owner-only business analytics endpoint."""
from datetime import datetime

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.features.analytics.schemas import BusinessStatsRead
from app.features.analytics.service import get_business_stats
from app.features.businesses.deps import get_owned_business
from app.features.businesses.models import Business

router = APIRouter(tags=["analytics"])


@router.get("/businesses/{business_id}/stats", response_model=BusinessStatsRead)
def get_business_statistics(
    business: Business = Depends(get_owned_business),
    db: Session = Depends(get_db),
    start: datetime = Query(alias="from"),
    end: datetime = Query(alias="to"),
) -> BusinessStatsRead:
    return get_business_stats(db, business, start, end)
