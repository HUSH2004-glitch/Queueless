"""Public business discovery and owner-only business/service management routes."""
from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.features.auth.deps import require_roles
from app.features.auth.models import User, UserRole
from app.features.businesses.deps import get_owned_business, get_owned_service
from app.features.businesses.models import Business, Service
from app.features.businesses.schemas import (
    BusinessCreate,
    BusinessRead,
    BusinessSearchParams,
    BusinessUpdate,
    ServiceCreate,
    ServiceRead,
    ServiceUpdate,
)
from app.features.businesses.service import (
    create_business,
    create_service,
    get_public_business,
    list_owned_businesses,
    list_owned_services,
    list_public_services,
    search_businesses,
    update_business,
    update_service,
)

router = APIRouter(tags=["businesses", "services"])


@router.post(
    "/businesses",
    response_model=BusinessRead,
    status_code=status.HTTP_201_CREATED,
)
def post_business(
    request: BusinessCreate,
    owner: Annotated[User, Depends(require_roles(UserRole.BUSINESS_OWNER))],
    db: Session = Depends(get_db),
) -> BusinessRead:
    """Create the authenticated owner's business and closed queue."""
    return create_business(db, owner, request)


@router.get("/businesses/mine", response_model=list[BusinessRead])
def get_owned_businesses(
    owner: Annotated[User, Depends(require_roles(UserRole.BUSINESS_OWNER))],
    db: Session = Depends(get_db),
) -> list[BusinessRead]:
    """Return businesses managed by the authenticated owner."""
    return list_owned_businesses(db, owner)


@router.get("/businesses", response_model=list[BusinessRead])
def get_businesses(
    filters: Annotated[BusinessSearchParams, Depends()],
    db: Session = Depends(get_db),
) -> list[BusinessRead]:
    """Search active businesses; optional coordinates add Haversine distance."""
    return search_businesses(db, filters)


@router.get("/businesses/{business_id}", response_model=BusinessRead)
def get_business(business_id: UUID, db: Session = Depends(get_db)) -> BusinessRead:
    """Return the public details of an active business."""
    return get_public_business(db, business_id)


@router.patch("/businesses/{business_id}", response_model=BusinessRead)
def patch_business(
    changes: BusinessUpdate,
    business: Business = Depends(get_owned_business),
    db: Session = Depends(get_db),
) -> BusinessRead:
    """Update a business only when the authenticated user owns it."""
    return update_business(db, business, changes)


@router.post(
    "/businesses/{business_id}/services",
    response_model=ServiceRead,
    status_code=status.HTTP_201_CREATED,
)
def post_service(
    request: ServiceCreate,
    business: Business = Depends(get_owned_business),
    db: Session = Depends(get_db),
) -> ServiceRead:
    """Add a service to a business owned by the authenticated user."""
    return create_service(db, business, request)


@router.get(
    "/businesses/{business_id}/services",
    response_model=list[ServiceRead],
)
def get_services(
    business_id: UUID,
    db: Session = Depends(get_db),
) -> list[ServiceRead]:
    """List active services for an active business."""
    return list_public_services(db, business_id)


@router.get(
    "/businesses/{business_id}/services/manage",
    response_model=list[ServiceRead],
)
def get_managed_services(
    business: Business = Depends(get_owned_business),
    db: Session = Depends(get_db),
) -> list[ServiceRead]:
    """Return all services, including deactivated ones, to their owner."""
    return list_owned_services(db, business)


@router.patch("/services/{service_id}", response_model=ServiceRead)
def patch_service(
    changes: ServiceUpdate,
    service: Service = Depends(get_owned_service),
    db: Session = Depends(get_db),
) -> ServiceRead:
    """Update or deactivate a service only when its business is owned."""
    return update_service(db, service, changes)
