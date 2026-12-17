"""HTTP endpoint for a customer's completed-ticket feedback."""
from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.features.auth.deps import get_current_user
from app.features.auth.models import User
from app.features.feedback.schemas import TicketFeedbackCreate, TicketFeedbackRead
from app.features.feedback.service import create_ticket_feedback

router = APIRouter(tags=["feedback"])


@router.post(
    "/tickets/{ticket_id}/feedback",
    response_model=TicketFeedbackRead,
    status_code=status.HTTP_201_CREATED,
)
def post_ticket_feedback(
    ticket_id: UUID,
    payload: TicketFeedbackCreate,
    customer: Annotated[User, Depends(get_current_user)],
    db: Session = Depends(get_db),
) -> TicketFeedbackRead:
    return create_ticket_feedback(db, ticket_id, customer, payload)
