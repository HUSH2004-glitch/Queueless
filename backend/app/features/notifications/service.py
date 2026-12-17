"""Create and manage persisted user notifications."""
from datetime import datetime, timezone
from enum import Enum
from uuid import UUID

from fastapi import HTTPException, status
from sqlalchemy import func, select, update
from sqlalchemy.orm import Session

from app.features.notifications.models import Notification
from app.features.notifications.schemas import NotificationRead
from app.features.realtime.publisher import publish_user_notification


class NotificationType(str, Enum):
    TICKET_JOINED = "ticket_joined"
    PEOPLE_AHEAD_2 = "people_ahead_2"
    PEOPLE_AHEAD_1 = "people_ahead_1"
    YOUR_TURN = "your_turn"
    TICKET_CANCELLED = "ticket_cancelled"
    TICKET_EXPIRED = "ticket_expired"
    REPORT_CREATED = "report_created"
    REPORT_MESSAGE = "report_message"
    REPORT_STATUS_UPDATED = "report_status_updated"
    REMINDER = "reminder"
    NEAR_TURN = "near_turn"


_COPY_KEYS: dict[NotificationType, tuple[str, str]] = {
    NotificationType.TICKET_JOINED: (
        "notificationTicketJoinedTitle",
        "notificationTicketJoinedBody",
    ),
    NotificationType.PEOPLE_AHEAD_2: (
        "notificationPeopleAheadTitle",
        "notificationPeopleAheadBody",
    ),
    NotificationType.PEOPLE_AHEAD_1: (
        "notificationPeopleAheadTitle",
        "notificationPeopleAheadBody",
    ),
    NotificationType.YOUR_TURN: (
        "notificationYourTurnTitle",
        "notificationYourTurnBody",
    ),
    NotificationType.TICKET_CANCELLED: (
        "notificationTicketCancelledTitle",
        "notificationTicketCancelledBody",
    ),
    NotificationType.TICKET_EXPIRED: (
        "notificationTicketExpiredTitle",
        "notificationTicketExpiredBody",
    ),
    NotificationType.REPORT_CREATED: (
        "notificationReportCreatedTitle",
        "notificationReportCreatedBody",
    ),
    NotificationType.REPORT_MESSAGE: (
        "notificationReportMessageTitle",
        "notificationReportMessageBody",
    ),
    NotificationType.REPORT_STATUS_UPDATED: (
        "notificationReportStatusTitle",
        "notificationReportStatusBody",
    ),
    NotificationType.REMINDER: (
        "notificationReminderTitle",
        "notificationReminderBody",
    ),
    NotificationType.NEAR_TURN: (
        "notificationNearTurnTitle",
        "notificationNearTurnBody",
    ),
}


def create_notification(
    db: Session,
    user_id: UUID,
    notification_type: NotificationType,
    params: dict[str, object],
) -> Notification:
    """Stage a localization-key notification in the caller's transaction."""
    title_key, body_key = _COPY_KEYS[notification_type]
    notification = Notification(
        user_id=user_id,
        type=notification_type.value,
        title_key=title_key,
        body_key=body_key,
        params=params,
    )
    db.add(notification)
    db.flush()
    return notification


def commit_and_publish_notifications(
    db: Session,
    notifications: list[Notification],
) -> None:
    """Commit staged work, then publish each persisted notification to its user."""
    messages: list[tuple[UUID, dict[str, object]]] = []
    for notification in notifications:
        db.refresh(notification)
        messages.append(
            (
                notification.user_id,
                NotificationRead.model_validate(notification).model_dump(
                    mode="json"
                ),
            )
        )
    db.commit()
    for user_id, message in messages:
        publish_user_notification(user_id, message)


def list_notifications(
    db: Session,
    user_id: UUID,
    limit: int,
    offset: int,
) -> tuple[list[Notification], int]:
    """Return one newest-first page and its total count for this user."""
    items = list(
        db.scalars(
            select(Notification)
            .where(Notification.user_id == user_id)
            .order_by(Notification.created_at.desc(), Notification.id.desc())
            .limit(limit)
            .offset(offset)
        )
    )
    total = db.scalar(
        select(func.count())
        .select_from(Notification)
        .where(Notification.user_id == user_id)
    )
    return items, total or 0


def get_unread_count(db: Session, user_id: UUID) -> int:
    return (
        db.scalar(
            select(func.count())
            .select_from(Notification)
            .where(
                Notification.user_id == user_id,
                Notification.read_at.is_(None),
            )
        )
        or 0
    )


def mark_notification_read(
    db: Session,
    user_id: UUID,
    notification_id: UUID,
) -> Notification:
    notification = db.scalar(
        select(Notification).where(
            Notification.id == notification_id,
            Notification.user_id == user_id,
        )
    )
    if notification is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Notification not found",
        )
    if notification.read_at is None:
        notification.read_at = datetime.now(timezone.utc)
        db.commit()
        db.refresh(notification)
    return notification


def mark_all_notifications_read(db: Session, user_id: UUID) -> int:
    result = db.execute(
        update(Notification)
        .where(
            Notification.user_id == user_id,
            Notification.read_at.is_(None),
        )
        .values(read_at=datetime.now(timezone.utc))
    )
    marked_read = result.rowcount or 0
    db.commit()
    return marked_read
