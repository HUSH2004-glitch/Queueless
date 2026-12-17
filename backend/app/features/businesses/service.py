"""Business and service rules, including public search and ownership-safe updates."""
import math
from uuid import UUID

from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.features.auth.models import User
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
from app.features.queues.models import Queue, QueueStatus

EARTH_RADIUS_KM = 6371.0088


def haversine_distance_km(
    latitude_a: float,
    longitude_a: float,
    latitude_b: float,
    longitude_b: float,
) -> float:
    """Return the great-circle distance between two latitude/longitude points."""
    lat_a, lat_b = math.radians(latitude_a), math.radians(latitude_b)
    delta_lat = math.radians(latitude_b - latitude_a)
    delta_lng = math.radians(longitude_b - longitude_a)
    haversine = (
        math.sin(delta_lat / 2) ** 2
        + math.cos(lat_a) * math.cos(lat_b) * math.sin(delta_lng / 2) ** 2
    )
    return 2 * EARTH_RADIUS_KM * math.asin(math.sqrt(min(1.0, haversine)))


def _business_response(
    business: Business,
    queue_id: UUID | None,
    queue_status: QueueStatus | None,
    distance_km: float | None = None,
) -> BusinessRead:
    response = BusinessRead.model_validate(business)
    return response.model_copy(
        update={
            "queue_id": queue_id,
            "queue_status": queue_status,
            "distance_km": distance_km,
        }
    )


def create_business(
    db: Session,
    owner: User,
    request: BusinessCreate,
) -> BusinessRead:
    """Create one business and its initially closed queue in one transaction."""
    db.scalar(select(User.id).where(User.id == owner.id).with_for_update())
    existing = db.scalar(
        select(Business.id).where(Business.owner_id == owner.id)
    )
    if existing is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="A business owner may create only one business",
        )

    business = Business(owner_id=owner.id, **request.model_dump())
    db.add(business)
    db.flush()
    queue = Queue(business_id=business.id, status=QueueStatus.CLOSED)
    db.add(queue)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        if db.scalar(
            select(Business.id).where(Business.owner_id == owner.id)
        ) is not None:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="A business owner may create only one business",
            )
        raise
    db.refresh(business)
    return _business_response(business, queue.id, queue.status)


def list_owned_businesses(db: Session, owner: User) -> list[BusinessRead]:
    """Return all businesses owned by the authenticated owner, including inactive ones."""
    rows = db.execute(
        select(Business, Queue.id, Queue.status)
        .outerjoin(Queue, Queue.business_id == Business.id)
        .where(Business.owner_id == owner.id)
        .order_by(Business.name)
    ).all()
    return [
        _business_response(business, queue_id, queue_status)
        for business, queue_id, queue_status in rows
    ]


def search_businesses(
    db: Session,
    filters: BusinessSearchParams,
) -> list[BusinessRead]:
    """Return active businesses filtered by name/category and optional location."""
    statement = (
        select(Business, Queue.id, Queue.status)
        .outerjoin(Queue, Queue.business_id == Business.id)
        .where(
            Business.is_active.is_(True),
            Business.suspended_at.is_(None),
        )
    )
    if filters.q:
        statement = statement.where(Business.name.ilike(f"%{filters.q}%"))
    if filters.category is not None:
        statement = statement.where(Business.category == filters.category)

    rows = db.execute(statement.order_by(Business.name)).all()
    results: list[BusinessRead] = []
    for business, queue_id, queue_status in rows:
        distance = None
        if (
            filters.lat is not None
            and filters.lng is not None
            and business.latitude is not None
            and business.longitude is not None
        ):
            distance = haversine_distance_km(
                filters.lat,
                filters.lng,
                business.latitude,
                business.longitude,
            )
        results.append(_business_response(business, queue_id, queue_status, distance))
    return results


def get_public_business(db: Session, business_id: UUID) -> BusinessRead:
    """Load one active business for its public detail endpoint."""
    row = db.execute(
        select(Business, Queue.id, Queue.status)
        .outerjoin(Queue, Queue.business_id == Business.id)
        .where(Business.id == business_id, Business.is_active.is_(True))
    ).one_or_none()
    if row is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Business not found",
        )
    business, queue_id, queue_status = row
    return _business_response(business, queue_id, queue_status)


def update_business(
    db: Session,
    business: Business,
    changes: BusinessUpdate,
) -> BusinessRead:
    """Apply the explicitly supplied changes to an owned business."""
    updated_latitude = (
        changes.latitude
        if "latitude" in changes.model_fields_set
        else business.latitude
    )
    updated_longitude = (
        changes.longitude
        if "longitude" in changes.model_fields_set
        else business.longitude
    )
    if (updated_latitude is None) != (updated_longitude is None):
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="Latitude and longitude must be provided or cleared together",
        )

    for field in changes.model_fields_set:
        setattr(business, field, getattr(changes, field))
    db.commit()
    db.refresh(business)
    queue = db.execute(
        select(Queue.id, Queue.status).where(Queue.business_id == business.id)
    )
    queue_row = queue.one_or_none()
    queue_id, queue_status = queue_row if queue_row is not None else (None, None)
    return _business_response(business, queue_id, queue_status)


def create_service(
    db: Session,
    business: Business,
    request: ServiceCreate,
) -> ServiceRead:
    """Create a service for an owned business."""
    duplicate = db.scalar(
        select(Service.id).where(
            Service.business_id == business.id,
            Service.name == request.name,
        )
    )
    if duplicate is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="A service with this name already exists",
        )

    service = Service(
        business_id=business.id,
        name=request.name,
        expected_duration_min=request.expected_duration_min,
    )
    db.add(service)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        if db.scalar(
            select(Service.id).where(
                Service.business_id == business.id,
                Service.name == request.name,
            )
        ) is not None:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="A service with this name already exists",
            )
        raise
    db.refresh(service)
    return ServiceRead.model_validate(service)


def list_public_services(db: Session, business_id: UUID) -> list[ServiceRead]:
    """List active services only when their parent business is publicly active."""
    business = db.get(Business, business_id)
    if business is None or not business.is_active:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Business not found",
        )
    services = db.scalars(
        select(Service)
        .where(Service.business_id == business_id, Service.is_active.is_(True))
        .order_by(Service.name)
    ).all()
    return [ServiceRead.model_validate(service) for service in services]


def list_owned_services(db: Session, business: Business) -> list[ServiceRead]:
    """Return active and inactive services for the owning business."""
    services = db.scalars(
        select(Service)
        .where(Service.business_id == business.id)
        .order_by(Service.name)
    ).all()
    return [ServiceRead.model_validate(service) for service in services]


def update_service(
    db: Session,
    service: Service,
    changes: ServiceUpdate,
) -> ServiceRead:
    """Update an owned service; deactivation preserves historical references."""
    for field in changes.model_fields_set:
        setattr(service, field, getattr(changes, field))
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        if (
            "name" in changes.model_fields_set
            and db.scalar(
                select(Service.id).where(
                    Service.business_id == service.business_id,
                    Service.name == changes.name,
                    Service.id != service.id,
                )
            )
            is not None
        ):
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="A service with this name already exists",
            )
        raise
    db.refresh(service)
    return ServiceRead.model_validate(service)
