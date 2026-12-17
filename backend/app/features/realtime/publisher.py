"""Publish committed queue changes to the in-process WebSocket manager."""
from uuid import UUID, uuid4

import anyio

from app.features.queues.schemas import PublicQueueSnapshot
from app.features.realtime.manager import manager


def publish_queue_event(
    queue_id: UUID,
    event_type: str,
    snapshot: PublicQueueSnapshot,
) -> None:
    """Send a public versioned event from a sync API worker to async clients."""
    message = {
        "event_id": str(uuid4()),
        "queue_version": snapshot["version"],
        "type": event_type,
        "snapshot": snapshot,
    }
    anyio.from_thread.run(manager.broadcast, queue_id, message)


def publish_user_notification(
    user_id: UUID,
    notification: dict[str, object],
) -> None:
    """Push one committed notification to sockets owned by its recipient."""
    message = {
        "event_id": str(uuid4()),
        "type": "notification",
        "notification": notification,
    }
    anyio.from_thread.run(manager.send_to_user, user_id, message)
