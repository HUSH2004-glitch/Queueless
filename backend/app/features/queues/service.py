"""Transactional queue operations and ticket position calculations."""
from bisect import bisect_left
from collections import defaultdict
from datetime import datetime, timezone
from uuid import UUID

from fastapi import HTTPException, status
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.features.auth.models import User, UserRole
from app.features.businesses.models import Business, Service
from app.features.notifications.schemas import NotificationRead
from app.features.notifications.service import (
    NotificationType,
    create_notification,
)
from app.features.notifications.scheduler import schedule_queue_reminders
from app.features.prediction.service import estimate_ticket_etas
from app.features.queues.models import (
    ACTIVE_TICKET_STATUSES,
    Queue,
    QueueEvent,
    QueueSession,
    QueueStatus,
    ServiceRecord,
    Ticket,
    TicketStatus,
)
from app.features.queues.schemas import (
    QueueDashboard,
    PublicQueueSnapshot,
    QueueStateRead,
    TicketRead,
    WalkInRequest,
)
from app.features.queues.state_machine import assert_transition
from app.features.realtime.publisher import publish_user_notification

_EXPIRABLE_TICKET_STATUSES = (TicketStatus.WAITING, TicketStatus.CALLED)
_PENDING_NOTIFICATION_KEY = "queueless_pending_notification_pushes"


def _commit(db: Session) -> None:
    """Commit staged queue notifications, then push them to user sockets."""
    pending = db.info.pop(_PENDING_NOTIFICATION_KEY, [])
    queue_ids = db.info.pop("queueless_reminder_queue_ids", set())
    for queue_id in queue_ids:
        schedule_queue_reminders(db, queue_id)
    messages: list[tuple[UUID, dict[str, object]]] = []
    for notification in pending:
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


def _add_notification(
    db: Session,
    user_id: UUID | None,
    notification_type: NotificationType,
    params: dict[str, object],
) -> None:
    if user_id is None:
        return
    notification = create_notification(
        db,
        user_id,
        notification_type,
        params,
    )
    db.info.setdefault(_PENDING_NOTIFICATION_KEY, []).append(notification)


def _schedule_reminders(db: Session, queue_id: UUID) -> None:
    db.info.setdefault("queueless_reminder_queue_ids", set()).add(queue_id)


def _ticket_notification_params(
    ticket: Ticket,
    business: Business,
) -> dict[str, object]:
    return {
        "ticket_id": str(ticket.id),
        "queue_id": str(ticket.queue_id),
        "ticket_number": ticket.sequence_no,
        "business_name": business.name,
    }


def _waiting_positions(db: Session, session_id: UUID) -> dict[UUID, int]:
    rows = db.execute(
        select(Ticket.id, Ticket.customer_id, Ticket.sequence_no, Ticket.status)
        .where(
            Ticket.session_id == session_id,
            Ticket.status.in_(ACTIVE_TICKET_STATUSES),
        )
        .order_by(Ticket.sequence_no)
    ).all()
    sequences = [row.sequence_no for row in rows]
    return {
        row.id: bisect_left(sequences, row.sequence_no)
        for row in rows
        if row.customer_id is not None and row.status == TicketStatus.WAITING
    }


def _notify_position_advances(
    db: Session,
    queue: Queue,
    session_id: UUID,
    previous_positions: dict[UUID, int],
) -> None:
    db.flush()
    current_positions = _waiting_positions(db, session_id)
    business = db.get(Business, queue.business_id)
    if business is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Business not found",
        )
    tickets = db.scalars(
        select(Ticket).where(
            Ticket.id.in_(current_positions),
            Ticket.customer_id.is_not(None),
        )
    ).all()
    for ticket in tickets:
        previous = previous_positions.get(ticket.id)
        current = current_positions[ticket.id]
        if previous is None or current not in (1, 2) or current >= previous:
            continue
        notification_type = (
            NotificationType.PEOPLE_AHEAD_1
            if current == 1
            else NotificationType.PEOPLE_AHEAD_2
        )
        params = _ticket_notification_params(ticket, business)
        params["ahead"] = current
        _add_notification(db, ticket.customer_id, notification_type, params)


def _lock_queue(db: Session, queue_id: UUID) -> Queue:
    """Lock the queue row before any operation changes queue or ticket data."""
    queue = db.scalar(
        select(Queue).where(Queue.id == queue_id).with_for_update()
    )
    if queue is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Queue not found",
        )
    _schedule_reminders(db, queue.id)
    return queue


def _active_session(db: Session, queue_id: UUID) -> QueueSession | None:
    return db.scalar(
        select(QueueSession).where(
            QueueSession.queue_id == queue_id,
            QueueSession.closed_at.is_(None),
        )
    )


def _require_active_session(db: Session, queue_id: UUID) -> QueueSession:
    session = _active_session(db, queue_id)
    if session is None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Queue has no active session",
        )
    return session


def _require_open_queue(queue: Queue) -> None:
    if queue.status != QueueStatus.OPEN:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Queue must be OPEN for this operation",
        )


def _require_business_owner(db: Session, queue: Queue, actor: User) -> Business:
    business = db.get(Business, queue.business_id)
    if business is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Business not found",
        )
    if actor.role != UserRole.BUSINESS_OWNER or business.owner_id != actor.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You do not own this queue",
        )
    return business


def _queue_event(
    queue: Queue,
    actor_id: UUID,
    event_type: str,
    from_status: QueueStatus | None = None,
    to_status: QueueStatus | None = None,
) -> QueueEvent:
    return QueueEvent(
        queue_id=queue.id,
        event_type=event_type,
        from_status=from_status.value if from_status is not None else None,
        to_status=to_status.value if to_status is not None else None,
        actor_id=actor_id,
    )


def _ticket_event(
    ticket: Ticket,
    actor_id: UUID,
    event_type: str,
    from_status: TicketStatus | None,
    to_status: TicketStatus,
) -> QueueEvent:
    return QueueEvent(
        queue_id=ticket.queue_id,
        ticket_id=ticket.id,
        event_type=event_type,
        from_status=from_status.value if from_status is not None else None,
        to_status=to_status.value,
        actor_id=actor_id,
    )


def _queue_state(db: Session, queue: Queue) -> QueueStateRead:
    session_id = db.scalar(
        select(QueueSession.id)
        .where(QueueSession.queue_id == queue.id)
        .order_by(QueueSession.opened_at.desc())
        .limit(1)
    )
    return QueueStateRead(
        id=queue.id,
        business_id=queue.business_id,
        status=queue.status,
        version=queue.version,
        session_id=session_id,
    )


def _load_ticket_for_update(
    db: Session,
    ticket_id: UUID,
) -> tuple[Queue, Ticket]:
    # Read the ticket only to discover its queue; lock the queue before changing it.
    queue_id = db.scalar(select(Ticket.queue_id).where(Ticket.id == ticket_id))
    if queue_id is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Ticket not found",
        )
    queue = _lock_queue(db, queue_id)
    ticket = db.scalar(
        select(Ticket)
        .where(Ticket.id == ticket_id)
        .execution_options(populate_existing=True)
    )
    if ticket is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Ticket not found",
        )
    return queue, ticket


def _ticket_views(db: Session, tickets: list[Ticket]) -> dict[UUID, TicketRead]:
    if not tickets:
        return {}

    session_ids = {ticket.session_id for ticket in tickets}
    active_rows = db.execute(
        select(Ticket.session_id, Ticket.sequence_no).where(
            Ticket.session_id.in_(session_ids),
            Ticket.status.in_(ACTIVE_TICKET_STATUSES),
        )
    ).all()
    active_sequences: dict[UUID, list[int]] = defaultdict(list)
    for session_id, sequence_no in active_rows:
        active_sequences[session_id].append(sequence_no)
    for sequences in active_sequences.values():
        sequences.sort()

    responses: dict[UUID, TicketRead] = {}
    etas = estimate_ticket_etas(db, tickets)
    for ticket in tickets:
        is_active = ticket.status in ACTIVE_TICKET_STATUSES
        ahead = (
            bisect_left(
                active_sequences.get(ticket.session_id, []),
                ticket.sequence_no,
            )
            if is_active
            else 0
        )
        responses[ticket.id] = TicketRead.model_validate(ticket).model_copy(
            update={
                "ahead": ahead,
                "position": ahead + 1 if is_active else None,
                "eta": etas[ticket.id],
            }
        )
    return responses


def _ticket_view(db: Session, ticket: Ticket) -> TicketRead:
    return _ticket_views(db, [ticket])[ticket.id]


def open_queue(db: Session, queue_id: UUID, actor_id: UUID) -> QueueStateRead:
    queue = _lock_queue(db, queue_id)
    business = db.get(Business, queue.business_id)
    if business is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Business not found",
        )
    if business.suspended_at is not None:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail={
                "code": "BUSINESS_SUSPENDED",
                "message": "A suspended business cannot open its queue",
            },
        )
    if queue.status != QueueStatus.CLOSED or _active_session(db, queue.id) is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Only a CLOSED queue without an active session can be opened",
        )
    serving_ticket = db.scalar(
        select(Ticket.id).where(
            Ticket.queue_id == queue.id,
            Ticket.status == TicketStatus.SERVING,
        )
    )
    if serving_ticket is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Complete the serving ticket before reopening the queue",
        )

    old_status = queue.status
    session = QueueSession(queue_id=queue.id, next_sequence=1)
    db.add(session)
    queue.status = QueueStatus.OPEN
    queue.version += 1
    db.flush()
    db.add(
        _queue_event(
            queue,
            actor_id,
            "QUEUE_OPENED",
            from_status=old_status,
            to_status=queue.status,
        )
    )
    _commit(db)
    db.refresh(queue)
    return _queue_state(db, queue)


def _change_queue_status(
    db: Session,
    queue_id: UUID,
    actor_id: UUID,
    expected_status: QueueStatus,
    new_status: QueueStatus,
    event_type: str,
) -> QueueStateRead:
    queue = _lock_queue(db, queue_id)
    if queue.status != expected_status:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=f"Queue must be {expected_status.value} for this operation",
        )
    _require_active_session(db, queue.id)
    old_status = queue.status
    queue.status = new_status
    queue.version += 1
    db.add(
        _queue_event(
            queue,
            actor_id,
            event_type,
            from_status=old_status,
            to_status=new_status,
        )
    )
    _commit(db)
    db.refresh(queue)
    return _queue_state(db, queue)


def pause_queue(db: Session, queue_id: UUID, actor_id: UUID) -> QueueStateRead:
    return _change_queue_status(
        db,
        queue_id,
        actor_id,
        QueueStatus.OPEN,
        QueueStatus.PAUSED,
        "QUEUE_PAUSED",
    )


def resume_queue(db: Session, queue_id: UUID, actor_id: UUID) -> QueueStateRead:
    return _change_queue_status(
        db,
        queue_id,
        actor_id,
        QueueStatus.PAUSED,
        QueueStatus.OPEN,
        "QUEUE_RESUMED",
    )


def close_queue(db: Session, queue_id: UUID, actor_id: UUID) -> QueueStateRead:
    queue = _lock_queue(db, queue_id)
    if queue.status not in (QueueStatus.OPEN, QueueStatus.PAUSED):
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Only an OPEN or PAUSED queue can be closed",
        )
    session = _require_active_session(db, queue.id)
    old_status = queue.status
    tickets = db.scalars(
        select(Ticket)
        .where(
            Ticket.session_id == session.id,
            Ticket.status.in_(_EXPIRABLE_TICKET_STATUSES),
        )
        .order_by(Ticket.sequence_no)
    ).all()
    previous_positions = _waiting_positions(db, session.id)
    business = db.get(Business, queue.business_id)
    if business is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Business not found",
        )
    now = datetime.now(timezone.utc)
    for ticket in tickets:
        old_ticket_status = ticket.status
        assert_transition(old_ticket_status, TicketStatus.EXPIRED)
        ticket.status = TicketStatus.EXPIRED
        db.add(
            _ticket_event(
                ticket,
                actor_id,
                "TICKET_EXPIRED",
                old_ticket_status,
                TicketStatus.EXPIRED,
            )
        )
        _add_notification(
            db,
            ticket.customer_id,
            NotificationType.TICKET_EXPIRED,
            _ticket_notification_params(ticket, business),
        )
    session.closed_at = now
    queue.status = QueueStatus.CLOSED
    queue.version += 1
    db.add(
        _queue_event(
            queue,
            actor_id,
            "QUEUE_CLOSED",
            from_status=old_status,
            to_status=QueueStatus.CLOSED,
        )
    )
    _notify_position_advances(db, queue, session.id, previous_positions)
    _commit(db)
    db.refresh(queue)
    return _queue_state(db, queue)


def _available_service(
    db: Session,
    queue: Queue,
    service_id: UUID,
) -> Service:
    service = db.scalar(
        select(Service).where(
            Service.id == service_id,
            Service.business_id == queue.business_id,
            Service.is_active.is_(True),
        )
    )
    if service is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Active service not found for this queue",
        )
    return service


def _new_ticket(
    db: Session,
    queue: Queue,
    session: QueueSession,
    service_id: UUID,
    actor_id: UUID,
    customer_id: UUID | None,
    walkin_name: str | None,
) -> TicketRead:
    sequence_no = session.next_sequence
    session.next_sequence += 1
    ticket = Ticket(
        queue_id=queue.id,
        session_id=session.id,
        service_id=service_id,
        customer_id=customer_id,
        walkin_name=walkin_name,
        sequence_no=sequence_no,
        status=TicketStatus.WAITING,
    )
    db.add(ticket)
    queue.version += 1
    db.flush()
    db.add(
        _ticket_event(
            ticket,
            actor_id,
            "TICKET_JOINED",
            None,
            TicketStatus.WAITING,
        )
    )
    if customer_id is not None:
        business = db.get(Business, queue.business_id)
        if business is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Business not found",
            )
        _add_notification(
            db,
            customer_id,
            NotificationType.TICKET_JOINED,
            _ticket_notification_params(ticket, business),
        )
    _commit(db)
    db.refresh(ticket)
    return _ticket_view(db, ticket)


def join_queue(
    db: Session,
    queue_id: UUID,
    service_id: UUID,
    customer: User,
) -> TicketRead:
    queue = _lock_queue(db, queue_id)
    if customer.role != UserRole.CUSTOMER:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only customers may join a queue",
        )
    business = db.get(Business, queue.business_id)
    if business is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Business not found",
        )
    if business.suspended_at is not None:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail={
                "code": "BUSINESS_SUSPENDED",
                "message": "Customers cannot join a suspended business queue",
            },
        )
    _require_open_queue(queue)
    session = _require_active_session(db, queue.id)
    service = _available_service(db, queue, service_id)
    existing_ticket = db.scalar(
        select(Ticket.id).where(
            Ticket.queue_id == queue.id,
            Ticket.customer_id == customer.id,
            Ticket.status.in_(ACTIVE_TICKET_STATUSES),
        )
    )
    if existing_ticket is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="You already have an active ticket in this queue",
        )
    return _new_ticket(
        db,
        queue,
        session,
        service.id,
        customer.id,
        customer.id,
        None,
    )


def create_walk_in(
    db: Session,
    queue_id: UUID,
    request: WalkInRequest,
    owner: User,
) -> TicketRead:
    queue = _lock_queue(db, queue_id)
    _require_business_owner(db, queue, owner)
    _require_open_queue(queue)
    session = _require_active_session(db, queue.id)
    service = _available_service(db, queue, request.service_id)
    return _new_ticket(
        db,
        queue,
        session,
        service.id,
        owner.id,
        None,
        request.name,
    )


def call_next(db: Session, queue_id: UUID, actor_id: UUID) -> TicketRead:
    queue = _lock_queue(db, queue_id)
    _require_open_queue(queue)
    session = _require_active_session(db, queue.id)
    already_called = db.scalar(
        select(Ticket.id).where(
            Ticket.session_id == session.id,
            Ticket.status.in_((TicketStatus.CALLED, TicketStatus.SERVING)),
        )
    )
    if already_called is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="A ticket is already CALLED or SERVING",
        )
    ticket = db.scalar(
        select(Ticket)
        .where(
            Ticket.session_id == session.id,
            Ticket.status == TicketStatus.WAITING,
        )
        .order_by(Ticket.sequence_no)
        .limit(1)
    )
    if ticket is None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="There are no WAITING tickets",
        )
    assert_transition(ticket.status, TicketStatus.CALLED)
    ticket.status = TicketStatus.CALLED
    ticket.called_at = datetime.now(timezone.utc)
    queue.version += 1
    db.add(
        _ticket_event(
            ticket,
            actor_id,
            "TICKET_CALLED",
            TicketStatus.WAITING,
            TicketStatus.CALLED,
        )
    )
    business = db.get(Business, queue.business_id)
    if business is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Business not found",
        )
    _add_notification(
        db,
        ticket.customer_id,
        NotificationType.YOUR_TURN,
        _ticket_notification_params(ticket, business),
    )
    _commit(db)
    db.refresh(ticket)
    return _ticket_view(db, ticket)


def _locked_ticket_and_queue(
    db: Session,
    ticket_id: UUID,
) -> tuple[Queue, Ticket]:
    return _load_ticket_for_update(db, ticket_id)


def serve_ticket(
    db: Session,
    ticket_id: UUID,
    owner: User,
) -> TicketRead:
    queue, ticket = _locked_ticket_and_queue(db, ticket_id)
    _require_business_owner(db, queue, owner)
    assert_transition(ticket.status, TicketStatus.SERVING)
    ticket.status = TicketStatus.SERVING
    ticket.serving_at = datetime.now(timezone.utc)
    queue.version += 1
    db.add(
        _ticket_event(
            ticket,
            owner.id,
            "TICKET_SERVING",
            TicketStatus.CALLED,
            TicketStatus.SERVING,
        )
    )
    _commit(db)
    db.refresh(ticket)
    return _ticket_view(db, ticket)


def complete_ticket(
    db: Session,
    ticket_id: UUID,
    owner: User,
) -> TicketRead:
    queue, ticket = _locked_ticket_and_queue(db, ticket_id)
    _require_business_owner(db, queue, owner)
    assert_transition(ticket.status, TicketStatus.COMPLETED)
    if ticket.serving_at is None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Ticket has no serving start time",
        )
    now = datetime.now(timezone.utc)
    previous_positions = _waiting_positions(db, ticket.session_id)
    duration_sec = max(0, int((now - ticket.serving_at).total_seconds()))
    waited_sec = max(0, int((ticket.serving_at - ticket.joined_at).total_seconds()))
    ticket.status = TicketStatus.COMPLETED
    ticket.completed_at = now
    queue.version += 1
    db.add(
        ServiceRecord(
            ticket_id=ticket.id,
            service_id=ticket.service_id,
            queue_id=queue.id,
            started_at=ticket.serving_at,
            ended_at=now,
            duration_sec=duration_sec,
            waited_sec=waited_sec,
        )
    )
    db.add(
        _ticket_event(
            ticket,
            owner.id,
            "TICKET_COMPLETED",
            TicketStatus.SERVING,
            TicketStatus.COMPLETED,
        )
    )
    _notify_position_advances(db, queue, ticket.session_id, previous_positions)
    _commit(db)
    db.refresh(ticket)
    return _ticket_view(db, ticket)


def no_show_ticket(
    db: Session,
    ticket_id: UUID,
    owner: User,
) -> TicketRead:
    queue, ticket = _locked_ticket_and_queue(db, ticket_id)
    _require_business_owner(db, queue, owner)
    assert_transition(ticket.status, TicketStatus.NO_SHOW)
    previous_positions = _waiting_positions(db, ticket.session_id)
    ticket.status = TicketStatus.NO_SHOW
    queue.version += 1
    db.add(
        _ticket_event(
            ticket,
            owner.id,
            "TICKET_NO_SHOW",
            TicketStatus.CALLED,
            TicketStatus.NO_SHOW,
        )
    )
    _notify_position_advances(db, queue, ticket.session_id, previous_positions)
    _commit(db)
    db.refresh(ticket)
    return _ticket_view(db, ticket)


def cancel_ticket(
    db: Session,
    ticket_id: UUID,
    actor: User,
) -> TicketRead:
    queue, ticket = _locked_ticket_and_queue(db, ticket_id)
    business = db.get(Business, queue.business_id)
    if business is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Business not found",
        )
    is_ticket_customer = (
        actor.role == UserRole.CUSTOMER and ticket.customer_id == actor.id
    )
    is_business_owner = (
        actor.role == UserRole.BUSINESS_OWNER and business.owner_id == actor.id
    )
    if not is_ticket_customer and not is_business_owner:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only the ticket customer or business owner may cancel it",
        )
    assert_transition(ticket.status, TicketStatus.CANCELLED)
    previous_positions = _waiting_positions(db, ticket.session_id)
    if is_business_owner:
        _add_notification(
            db,
            ticket.customer_id,
            NotificationType.TICKET_CANCELLED,
            _ticket_notification_params(ticket, business),
        )
    old_status = ticket.status
    ticket.status = TicketStatus.CANCELLED
    queue.version += 1
    db.add(
        _ticket_event(
            ticket,
            actor.id,
            "TICKET_CANCELLED",
            old_status,
            TicketStatus.CANCELLED,
        )
    )
    _notify_position_advances(db, queue, ticket.session_id, previous_positions)
    _commit(db)
    db.refresh(ticket)
    return _ticket_view(db, ticket)


def list_customer_tickets(db: Session, customer_id: UUID) -> list[TicketRead]:
    tickets = db.scalars(
        select(Ticket)
        .where(Ticket.customer_id == customer_id)
        .order_by(Ticket.joined_at.desc())
    ).all()
    return list(_ticket_views(db, tickets).values())


def get_ticket_for_user(db: Session, ticket_id: UUID, actor: User) -> TicketRead:
    ticket = db.get(Ticket, ticket_id)
    if ticket is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Ticket not found",
        )
    queue = db.get(Queue, ticket.queue_id)
    business = db.get(Business, queue.business_id) if queue is not None else None
    if business is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Business not found",
        )
    is_ticket_customer = (
        actor.role == UserRole.CUSTOMER and ticket.customer_id == actor.id
    )
    is_business_owner = (
        actor.role == UserRole.BUSINESS_OWNER and business.owner_id == actor.id
    )
    if not is_ticket_customer and not is_business_owner:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You may only view your ticket or tickets for your business",
        )
    return _ticket_view(db, ticket)


def get_queue_dashboard(db: Session, queue: Queue) -> QueueDashboard:
    session = db.scalar(
        select(QueueSession)
        .where(QueueSession.queue_id == queue.id)
        .order_by(QueueSession.opened_at.desc())
        .limit(1)
    )
    tickets = (
        db.scalars(
            select(Ticket)
            .where(Ticket.session_id == session.id)
            .order_by(Ticket.sequence_no)
        ).all()
        if session is not None
        else []
    )
    ticket_views = _ticket_views(db, tickets)
    waiting = [
        ticket_views[ticket.id]
        for ticket in tickets
        if ticket.status == TicketStatus.WAITING
    ]
    now_serving_ticket = next(
        (ticket for ticket in tickets if ticket.status == TicketStatus.SERVING),
        None,
    )
    if now_serving_ticket is None:
        now_serving_ticket = next(
            (ticket for ticket in tickets if ticket.status == TicketStatus.CALLED),
            None,
        )

    return QueueDashboard(
        queue_id=queue.id,
        business_id=queue.business_id,
        status=queue.status,
        version=queue.version,
        session_id=session.id if session is not None else None,
        now_serving=(
            ticket_views[now_serving_ticket.id]
            if now_serving_ticket is not None
            else None
        ),
        waiting_list=waiting,
        tickets=[ticket_views[ticket.id] for ticket in tickets],
        waiting_count=len(waiting),
        called_count=sum(
            ticket.status == TicketStatus.CALLED for ticket in tickets
        ),
        serving_count=sum(
            ticket.status == TicketStatus.SERVING for ticket in tickets
        ),
        total_count=len(tickets),
    )


def get_public_queue_snapshot(
    db: Session,
    queue_id: UUID,
) -> PublicQueueSnapshot:
    """Build the minimal queue state safe for authenticated public subscribers."""
    queue = db.get(Queue, queue_id)
    if queue is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Queue not found",
        )
    dashboard = get_queue_dashboard(db, queue)
    return {
        "status": dashboard.status.value,
        "now_serving": (
            dashboard.now_serving.sequence_no
            if dashboard.now_serving is not None
            else None
        ),
        "waiting_count": dashboard.waiting_count,
        "version": dashboard.version,
    }
