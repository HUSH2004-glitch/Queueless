"""Ownership dependencies for private business and service operations."""
from uuid import UUID

from fastapi import Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.features.auth.deps import get_current_user
from app.features.auth.models import User, UserRole
from app.features.businesses.models import Business, Service


def get_owned_business(
    business_id: UUID,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> Business:
    """Load a business and require its active business owner to own it."""
    business = db.get(Business, business_id)
    if business is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Business not found",
        )
    if (
        current_user.role != UserRole.BUSINESS_OWNER
        or business.owner_id != current_user.id
    ):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You do not own this business",
        )
    return business


def get_owned_service(
    service_id: UUID,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> Service:
    """Load a service and require ownership of its parent business."""
    service = db.get(Service, service_id)
    if service is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Service not found",
        )
    get_owned_business(service.business_id, db, current_user)
    return service
