"""Authenticated public queue snapshots and real-time updates."""
from uuid import UUID, uuid4

from fastapi import (
    APIRouter,
    Depends,
    HTTPException,
    Query,
    WebSocket,
    WebSocketDisconnect,
)
from fastapi.security import HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
from starlette import status

from app.core.database import get_db
from app.features.auth.deps import get_current_user
from app.features.auth.models import User
from app.features.queues.models import Queue
from app.features.queues.service import get_public_queue_snapshot
from app.features.realtime.manager import manager

router = APIRouter(tags=["realtime"])


@router.websocket("/ws/queues/{queue_id}")
async def queue_updates(
    websocket: WebSocket,
    queue_id: UUID,
    token: str | None = Query(default=None),
    db: Session = Depends(get_db),
) -> None:
    """Authenticate a client, send a safe snapshot, then stream room events."""
    credentials = (
        HTTPAuthorizationCredentials(scheme="Bearer", credentials=token)
        if token
        else None
    )
    try:
        get_current_user(credentials, db)
    except HTTPException:
        await websocket.close(
            code=status.WS_1008_POLICY_VIOLATION,
            reason="Invalid authentication credentials",
        )
        return

    if db.get(Queue, queue_id) is None:
        await websocket.close(
            code=status.WS_1008_POLICY_VIOLATION,
            reason="Queue not found",
        )
        return

    snapshot = get_public_queue_snapshot(db, queue_id)
    await websocket.accept()
    await manager.connect(queue_id, websocket)
    try:
        await websocket.send_json(
            {
                "event_id": str(uuid4()),
                "queue_version": snapshot["version"],
                "type": "snapshot",
                "snapshot": snapshot,
            }
        )
        while True:
            await websocket.receive_text()
    except WebSocketDisconnect:
        pass
    finally:
        await manager.disconnect(queue_id, websocket)


@router.websocket("/ws/notifications")
async def notification_updates(
    websocket: WebSocket,
    token: str | None = Query(default=None),
    db: Session = Depends(get_db),
) -> None:
    """Authenticate and stream only notifications addressed to this user."""
    credentials = (
        HTTPAuthorizationCredentials(scheme="Bearer", credentials=token)
        if token
        else None
    )
    try:
        current_user: User = get_current_user(credentials, db)
    except HTTPException:
        await websocket.close(
            code=status.WS_1008_POLICY_VIOLATION,
            reason="Invalid authentication credentials",
        )
        return

    await websocket.accept()
    await manager.connect_user(current_user.id, websocket)
    try:
        while True:
            await websocket.receive_text()
    except WebSocketDisconnect:
        pass
    finally:
        await manager.disconnect_user(current_user.id, websocket)
