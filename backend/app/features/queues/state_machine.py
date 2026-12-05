"""Allowed ticket status changes for the v1 queue engine."""
from fastapi import HTTPException, status

from app.features.queues.models import TicketStatus

ALLOWED_TICKET_TRANSITIONS: dict[TicketStatus, frozenset[TicketStatus]] = {
    TicketStatus.WAITING: frozenset(
        {TicketStatus.CALLED, TicketStatus.CANCELLED, TicketStatus.EXPIRED}
    ),
    TicketStatus.CALLED: frozenset(
        {
            TicketStatus.SERVING,
            TicketStatus.NO_SHOW,
            TicketStatus.CANCELLED,
            TicketStatus.EXPIRED,
        }
    ),
    TicketStatus.SERVING: frozenset({TicketStatus.COMPLETED}),
    TicketStatus.COMPLETED: frozenset(),
    TicketStatus.CANCELLED: frozenset(),
    TicketStatus.NO_SHOW: frozenset(),
    TicketStatus.EXPIRED: frozenset(),
}


def assert_transition(from_status: TicketStatus, to_status: TicketStatus) -> None:
    """Raise HTTP 409 unless the requested ticket transition is allowed."""
    if to_status not in ALLOWED_TICKET_TRANSITIONS[from_status]:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=f"Ticket cannot transition from {from_status.value} to {to_status.value}",
        )
