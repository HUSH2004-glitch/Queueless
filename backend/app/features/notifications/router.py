"""HTTP endpoints for the authenticated user's notification inbox."""
from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.features.auth.deps import get_current_user
from app.features.auth.models import User
from app.features.notifications.schemas import (
    MarkAllReadResult,
    NotificationPage,
    NotificationRead,
    UnreadCountRead,
)
from app.features.notifications.service import (
    get_unread_count,
    list_notifications,
    mark_all_notifications_read,
    mark_notification_read,
)

router = APIRouter(tags=["notifications"])


@router.get("/notifications", response_model=NotificationPage)
def get_notifications(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
    limit: Annotated[int, Query(ge=1, le=100)] = 20,
    offset: Annotated[int, Query(ge=0)] = 0,
) -> NotificationPage:
    items, total = list_notifications(db, current_user.id, limit, offset)
    return NotificationPage(items=items, total=total, limit=limit, offset=offset)


@router.get("/notifications/unread-count", response_model=UnreadCountRead)
def get_notifications_unread_count(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> UnreadCountRead:
    return UnreadCountRead(unread_count=get_unread_count(db, current_user.id))


@router.post(
    "/notifications/{notification_id}/read",
    response_model=NotificationRead,
)
def post_notification_read(
    notification_id: UUID,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> NotificationRead:
    return mark_notification_read(db, current_user.id, notification_id)


@router.post("/notifications/read-all", response_model=MarkAllReadResult)
def post_notifications_read_all(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> MarkAllReadResult:
    return MarkAllReadResult(
        marked_read=mark_all_notifications_read(db, current_user.id)
    )
