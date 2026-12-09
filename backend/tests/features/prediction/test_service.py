from datetime import datetime, timedelta, timezone

import pytest

from app.core.config import settings
from app.features.auth.models import UserRole
from app.features.prediction.service import estimate_ticket_eta
from app.features.queues.models import ServiceRecord, TicketStatus
from tests.helpers import make_business, make_ticket, make_user


# All businesses, queue occupants, and service records below are simulated test data.
def add_simulated_history(db, queue, session, service, durations_min):
    baseline = datetime(2026, 1, 1, tzinfo=timezone.utc)
    for index, duration_min in enumerate(durations_min, start=1):
        ticket = make_ticket(
            db,
            queue,
            session,
            service,
            index,
            walkin=f"Simulated history {index}",
        )
        started_at = baseline + timedelta(days=index)
        ended_at = started_at + timedelta(minutes=duration_min)
        ticket.status = TicketStatus.COMPLETED
        ticket.serving_at = started_at
        ticket.completed_at = ended_at
        db.add(
            ServiceRecord(
                ticket_id=ticket.id,
                service_id=service.id,
                queue_id=queue.id,
                started_at=started_at,
                ended_at=ended_at,
                duration_sec=duration_min * 60,
                waited_sec=0,
            )
        )
    db.flush()


def add_waiting_pair(db, queue, session, service, first_sequence):
    ahead_ticket = make_ticket(
        db,
        queue,
        session,
        service,
        first_sequence,
        walkin="Simulated ticket ahead",
    )
    target_ticket = make_ticket(
        db,
        queue,
        session,
        service,
        first_sequence + 1,
        walkin="Simulated target ticket",
    )
    return ahead_ticket, target_ticket


def test_cold_start_uses_configured_service_duration(db):
    _, service, queue, session = make_business(db)
    _, target = add_waiting_pair(db, queue, session, service, first_sequence=1)
    now = datetime(2026, 1, 2, tzinfo=timezone.utc)

    eta = estimate_ticket_eta(db, target, now=now)

    assert eta is not None
    assert eta.estimate_min == 25
    assert eta.min_min == pytest.approx(18.75)
    assert eta.max_min == pytest.approx(31.25)
    assert eta.confidence == "low"
    assert eta.updated_at == now


def test_ewma_recent_records_and_sample_deviation_drive_eta(db):
    _, service, queue, session = make_business(db)
    # Simulated completed durations: EWMA progresses 10 → 13 → 18.1 → 24.67
    # → 32.269 minutes; sample SD is sqrt(250), so the range is estimate ± SD.
    add_simulated_history(db, queue, session, service, [10, 20, 30, 40, 50])
    _, target = add_waiting_pair(db, queue, session, service, first_sequence=6)

    eta = estimate_ticket_eta(
        db,
        target,
        now=datetime(2026, 2, 1, tzinfo=timezone.utc),
    )

    assert eta is not None
    assert eta.estimate_min == pytest.approx(32.27)
    assert eta.min_min == pytest.approx(16.46)
    assert eta.max_min == pytest.approx(48.08)
    assert eta.confidence == "medium"


def test_estimator_uses_configured_ewma_alpha(db, monkeypatch):
    _, service, queue, session = make_business(db)
    # Simulated history: 20 then 30 minutes; alpha 0.5 yields 25 minutes.
    add_simulated_history(db, queue, session, service, [20, 30])
    _, target = add_waiting_pair(db, queue, session, service, first_sequence=3)
    monkeypatch.setattr(settings, "EWMA_ALPHA", 0.5)

    eta = estimate_ticket_eta(
        db,
        target,
        now=datetime(2026, 2, 1, tzinfo=timezone.utc),
    )

    assert eta is not None
    assert eta.estimate_min == 25
    assert eta.min_min == pytest.approx(18.75)
    assert eta.max_min == pytest.approx(31.25)


@pytest.mark.parametrize(
    ("sample_count", "confidence"),
    [(4, "low"), (5, "medium"), (21, "high")],
)
def test_confidence_uses_documented_sample_thresholds(db, sample_count, confidence):
    _, service, queue, session = make_business(db)
    # Simulated records all take 10 minutes, isolating the confidence thresholds.
    add_simulated_history(db, queue, session, service, [10] * sample_count)
    _, target = add_waiting_pair(
        db,
        queue,
        session,
        service,
        first_sequence=sample_count + 1,
    )

    eta = estimate_ticket_eta(
        db,
        target,
        now=datetime(2026, 2, 1, tzinfo=timezone.utc),
    )

    assert eta is not None
    assert eta.confidence == confidence


def test_serving_ticket_contributes_only_its_remaining_time(db):
    _, service, queue, session = make_business(db)
    now = datetime(2026, 2, 1, 12, tzinfo=timezone.utc)
    serving = make_ticket(
        db,
        queue,
        session,
        service,
        1,
        walkin="Simulated serving ticket",
    )
    serving.status = TicketStatus.SERVING
    serving.serving_at = now - timedelta(minutes=7)
    target = make_ticket(
        db,
        queue,
        session,
        service,
        2,
        walkin="Simulated target ticket",
    )
    db.flush()

    eta = estimate_ticket_eta(db, target, now=now)

    # Cold-start 25 ± 6.25 minutes, less 7 minutes already served: 18,
    # with a remaining range of 11.75 to 24.25 minutes.
    assert eta is not None
    assert eta.estimate_min == 18
    assert eta.min_min == pytest.approx(11.75)
    assert eta.max_min == pytest.approx(24.25)


def test_current_and_terminal_ticket_eta_values(db):
    _, service, queue, session = make_business(db)
    customer = make_user(db, role=UserRole.CUSTOMER)
    current = make_ticket(db, queue, session, service, 1, customer=customer)
    current.status = TicketStatus.CALLED
    completed = make_ticket(
        db,
        queue,
        session,
        service,
        2,
        walkin="Simulated completed ticket",
    )
    completed.status = TicketStatus.COMPLETED
    db.flush()

    estimates = [
        estimate_ticket_eta(db, ticket, now=datetime.now(timezone.utc))
        for ticket in (current, completed)
    ]

    assert estimates[0] is not None
    assert estimates[0].estimate_min == 0
    assert estimates[1] is None
