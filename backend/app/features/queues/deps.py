"""Owner and business-scoped queue dependencies."""
from uuid import UUID

from fastapi import Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.features.auth.deps import get_current_user
from app.features.auth.models import User, UserRole
from app.features.businesses.models import Business
from app.features.queues.models import Queue


def _require_business_owner(business: Business, user: User) -> None:
    if user.role != UserRole.BUSINESS_OWNER or business.owner_id != user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You do not own this business",
        )


def get_owned_queue(
    queue_id: UUID,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> Queue:
    """Load a queue and require its owning business owner."""
    queue = db.scalar(
        select(Queue).where(Queue.id == queue_id).with_for_update()
    )
    if queue is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Queue not found",
        )
    business = db.get(Business, queue.business_id)
    if business is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Business not found",
        )
    _require_business_owner(business, current_user)
    return queue


def get_owned_business_queue(
    business_id: UUID,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> Queue:
    """Load a business queue and require the business owner."""
    business = db.get(Business, business_id)
    if business is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Business not found",
        )
    _require_business_owner(business, current_user)
    queue = db.scalar(select(Queue).where(Queue.business_id == business_id))
    if queue is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Queue not found",
        )
    return queue
