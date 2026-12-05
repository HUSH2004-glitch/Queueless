"""HTTP routes for queue control, tickets, and the owner queue dashboard."""
from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.features.auth.deps import get_current_user, require_roles
from app.features.auth.models import User, UserRole
from app.features.queues.deps import get_owned_business_queue, get_owned_queue
from app.features.queues.models import Queue
from app.features.queues.schemas import (
    JoinRequest,
    QueueDashboard,
    QueueStateRead,
    TicketRead,
    WalkInRequest,
)
from app.features.queues.service import (
    call_next,
    cancel_ticket,
    close_queue,
    complete_ticket,
    create_walk_in,
    get_queue_dashboard,
    get_ticket_for_user,
    join_queue,
    list_customer_tickets,
    no_show_ticket,
    open_queue,
    pause_queue,
    resume_queue,
    serve_ticket,
)

router = APIRouter(tags=["queues", "tickets"])


@router.post("/queues/{queue_id}/open", response_model=QueueStateRead)
def post_open_queue(
    queue: Queue = Depends(get_owned_queue),
    owner: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> QueueStateRead:
    """Open a closed queue and create a fresh queue session."""
    return open_queue(db, queue.id, owner.id)


@router.post("/queues/{queue_id}/pause", response_model=QueueStateRead)
def post_pause_queue(
    queue: Queue = Depends(get_owned_queue),
    owner: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> QueueStateRead:
    """Pause an open queue."""
    return pause_queue(db, queue.id, owner.id)


@router.post("/queues/{queue_id}/resume", response_model=QueueStateRead)
def post_resume_queue(
    queue: Queue = Depends(get_owned_queue),
    owner: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> QueueStateRead:
    """Resume a paused queue."""
    return resume_queue(db, queue.id, owner.id)


@router.post("/queues/{queue_id}/close", response_model=QueueStateRead)
def post_close_queue(
    queue: Queue = Depends(get_owned_queue),
    owner: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> QueueStateRead:
    """Close the current session and expire waiting or called tickets."""
    return close_queue(db, queue.id, owner.id)


@router.post(
    "/queues/{queue_id}/join",
    response_model=TicketRead,
    status_code=status.HTTP_201_CREATED,
)
def post_join_queue(
    queue_id: UUID,
    request: JoinRequest,
    customer: Annotated[User, Depends(require_roles(UserRole.CUSTOMER))],
    db: Session = Depends(get_db),
) -> TicketRead:
    """Join an open queue as the authenticated customer."""
    return join_queue(db, queue_id, request.service_id, customer)


@router.post(
    "/queues/{queue_id}/walk-in",
    response_model=TicketRead,
    status_code=status.HTTP_201_CREATED,
)
def post_walk_in(
    request: WalkInRequest,
    queue: Queue = Depends(get_owned_queue),
    owner: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> TicketRead:
    """Add a named walk-in ticket to an open queue."""
    return create_walk_in(db, queue.id, request, owner)


@router.post("/queues/{queue_id}/call-next", response_model=TicketRead)
def post_call_next(
    queue: Queue = Depends(get_owned_queue),
    owner: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> TicketRead:
    """Call the lowest-sequence waiting ticket when no ticket is active at the counter."""
    return call_next(db, queue.id, owner.id)


@router.post("/tickets/{ticket_id}/serve", response_model=TicketRead)
def post_serve_ticket(
    ticket_id: UUID,
    owner: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> TicketRead:
    """Start serving a called ticket; only its business owner may do so."""
    return serve_ticket(db, ticket_id, owner)


@router.post("/tickets/{ticket_id}/complete", response_model=TicketRead)
def post_complete_ticket(
    ticket_id: UUID,
    owner: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> TicketRead:
    """Complete a serving ticket and record its service duration."""
    return complete_ticket(db, ticket_id, owner)


@router.post("/tickets/{ticket_id}/no-show", response_model=TicketRead)
def post_no_show_ticket(
    ticket_id: UUID,
    owner: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> TicketRead:
    """Mark a called ticket as a no-show."""
    return no_show_ticket(db, ticket_id, owner)


@router.post("/tickets/{ticket_id}/cancel", response_model=TicketRead)
def post_cancel_ticket(
    ticket_id: UUID,
    actor: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> TicketRead:
    """Cancel a waiting/called ticket as its customer or business owner."""
    return cancel_ticket(db, ticket_id, actor)


@router.get("/tickets/me", response_model=list[TicketRead])
def get_my_tickets(
    customer: Annotated[User, Depends(require_roles(UserRole.CUSTOMER))],
    db: Session = Depends(get_db),
) -> list[TicketRead]:
    """Return all tickets belonging to the authenticated customer."""
    return list_customer_tickets(db, customer.id)


@router.get("/tickets/{ticket_id}", response_model=TicketRead)
def get_ticket(
    ticket_id: UUID,
    actor: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> TicketRead:
    """Return a ticket to its customer or the owner of its business."""
    return get_ticket_for_user(db, ticket_id, actor)


@router.get(
    "/businesses/{business_id}/queue",
    response_model=QueueDashboard,
)
def get_business_queue(
    queue: Queue = Depends(get_owned_business_queue),
    db: Session = Depends(get_db),
) -> QueueDashboard:
    """Return the owner's full current/recent session queue view."""
    return get_queue_dashboard(db, queue)
