"""In-process WebSocket rooms, keyed by queue id."""
from uuid import UUID

from fastapi import WebSocket
from starlette.websockets import WebSocketDisconnect


class ConnectionManager:
    """Keep queue and user notification rooms in this API process."""

    def __init__(self) -> None:
        self._rooms: dict[UUID, set[WebSocket]] = {}
        self._user_rooms: dict[UUID, set[WebSocket]] = {}

    async def connect(self, queue_id: UUID, websocket: WebSocket) -> None:
        self._rooms.setdefault(queue_id, set()).add(websocket)

    async def disconnect(self, queue_id: UUID, websocket: WebSocket) -> None:
        room = self._rooms.get(queue_id)
        if room is None:
            return
        room.discard(websocket)
        if not room:
            del self._rooms[queue_id]

    async def broadcast(self, queue_id: UUID, message: dict[str, object]) -> None:
        for websocket in tuple(self._rooms.get(queue_id, ())):
            try:
                await websocket.send_json(message)
            except (RuntimeError, WebSocketDisconnect):
                await self.disconnect(queue_id, websocket)

    async def connect_user(self, user_id: UUID, websocket: WebSocket) -> None:
        self._user_rooms.setdefault(user_id, set()).add(websocket)

    async def disconnect_user(self, user_id: UUID, websocket: WebSocket) -> None:
        room = self._user_rooms.get(user_id)
        if room is None:
            return
        room.discard(websocket)
        if not room:
            del self._user_rooms[user_id]

    async def send_to_user(
        self,
        user_id: UUID,
        message: dict[str, object],
    ) -> None:
        for websocket in tuple(self._user_rooms.get(user_id, ())):
            try:
                await websocket.send_json(message)
            except (RuntimeError, WebSocketDisconnect):
                await self.disconnect_user(user_id, websocket)

    def connection_count(self, queue_id: UUID) -> int:
        """Return the number of connected clients, primarily for observability."""
        return len(self._rooms.get(queue_id, ()))

    def user_connection_count(self, user_id: UUID) -> int:
        """Return the number of sockets subscribed to one user's notifications."""
        return len(self._user_rooms.get(user_id, ()))


manager = ConnectionManager()
