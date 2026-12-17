"""Ticket feedback rules and persistence."""
from uuid import UUID

from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.features.auth.models import User, UserRole
from app.features.feedback.models import TicketFeedback
from app.features.feedback.schemas import TicketFeedbackCreate
from app.features.queues.models import Ticket, TicketStatus


def create_ticket_feedback(
    db: Session,
    ticket_id: UUID,
    customer: User,
    payload: TicketFeedbackCreate,
) -> TicketFeedback:
    ticket = db.get(Ticket, ticket_id)
    if ticket is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Ticket not found",
        )
    if customer.role != UserRole.CUSTOMER or ticket.customer_id != customer.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only the ticket's customer may leave feedback",
        )
    if ticket.status != TicketStatus.COMPLETED:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Feedback is available only after ticket completion",
        )
    existing = db.scalar(
        select(TicketFeedback.id).where(TicketFeedback.ticket_id == ticket.id)
    )
    if existing is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Feedback has already been submitted for this ticket",
        )

    feedback = TicketFeedback(
        ticket_id=ticket.id,
        rating=payload.rating,
        wait_accuracy=payload.wait_accuracy,
        comment=payload.comment,
    )
    db.add(feedback)
    try:
        db.commit()
    except IntegrityError as error:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Feedback has already been submitted for this ticket",
        ) from error
    db.refresh(feedback)
    return feedback
