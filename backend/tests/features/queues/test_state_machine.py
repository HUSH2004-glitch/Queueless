import pytest
from fastapi import HTTPException

from app.features.queues.models import TicketStatus
from app.features.queues.state_machine import (
    ALLOWED_TICKET_TRANSITIONS,
    assert_transition,
)


@pytest.mark.parametrize(
    ("from_status", "to_status"),
    [
        (from_status, to_status)
        for from_status in TicketStatus
        for to_status in TicketStatus
    ],
)
def test_every_ticket_transition_matches_the_allowed_matrix(
    from_status,
    to_status,
):
    if to_status in ALLOWED_TICKET_TRANSITIONS[from_status]:
        assert_transition(from_status, to_status)
    else:
        with pytest.raises(HTTPException) as error:
            assert_transition(from_status, to_status)
        assert error.value.status_code == 409
