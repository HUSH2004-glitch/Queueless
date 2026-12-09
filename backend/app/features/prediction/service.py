"""Calculate ticket ETAs from recent, measured service durations."""
from collections import defaultdict
from collections.abc import Sequence
from datetime import datetime, timezone
from typing import Literal
from uuid import UUID

from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.config import settings
from app.features.businesses.models import Service
from app.features.prediction.ewma import estimate_range, ewma
from app.features.prediction.schemas import EtaEstimate
from app.features.queues.models import (
    ACTIVE_TICKET_STATUSES,
    ServiceRecord,
    Ticket,
    TicketStatus,
)

_RECENT_SAMPLE_LIMIT = 50


def _confidence_level(sample_count: int) -> Literal["low", "medium", "high"]:
    if sample_count < 5:
        return "low"
    if sample_count <= 20:
        return "medium"
    return "high"


def estimate_ticket_etas(
    db: Session,
    tickets: Sequence[Ticket],
    now: datetime | None = None,
) -> dict[UUID, EtaEstimate | None]:
    """Estimate minutes until each ticket starts service, with a range."""
    ticket_list = list(tickets)
    if not ticket_list:
        return {}

    updated_at = now or datetime.now(timezone.utc)
    results: dict[UUID, EtaEstimate | None] = {}
    waiting_tickets: list[Ticket] = []
    for ticket in ticket_list:
        if ticket.status == TicketStatus.WAITING:
            waiting_tickets.append(ticket)
        elif ticket.status in (TicketStatus.CALLED, TicketStatus.SERVING):
            results[ticket.id] = EtaEstimate(
                estimate_min=0,
                min_min=0,
                max_min=0,
                confidence=_confidence_level(0),
                updated_at=updated_at,
            )
        else:
            results[ticket.id] = None

    if not waiting_tickets:
        return results

    session_ids = {ticket.session_id for ticket in waiting_tickets}
    active_tickets = db.scalars(
        select(Ticket)
        .where(
            Ticket.session_id.in_(session_ids),
            Ticket.status.in_(ACTIVE_TICKET_STATUSES),
        )
        .order_by(Ticket.session_id, Ticket.sequence_no)
    ).all()
    active_by_session: dict[UUID, list[Ticket]] = defaultdict(list)
    for active_ticket in active_tickets:
        active_by_session[active_ticket.session_id].append(active_ticket)

    tickets_ahead: dict[UUID, list[Ticket]] = {
        ticket.id: [
            active_ticket
            for active_ticket in active_by_session[ticket.session_id]
            if active_ticket.sequence_no < ticket.sequence_no
        ]
        for ticket in waiting_tickets
    }
    service_ids = {
        active_ticket.service_id
        for ahead in tickets_ahead.values()
        for active_ticket in ahead
    }
    if not service_ids:
        for ticket in waiting_tickets:
            results[ticket.id] = EtaEstimate(
                estimate_min=0,
                min_min=0,
                max_min=0,
                confidence=_confidence_level(0),
                updated_at=updated_at,
            )
        return results

    services = {
        service.id: service
        for service in db.scalars(
            select(Service).where(Service.id.in_(service_ids))
        ).all()
    }
    missing_service_ids = service_ids.difference(services)
    if missing_service_ids:
        raise RuntimeError("An active ticket refers to a missing service")

    recent_records = (
        select(
            ServiceRecord.service_id.label("service_id"),
            ServiceRecord.duration_sec.label("duration_sec"),
            func.row_number()
            .over(
                partition_by=ServiceRecord.service_id,
                order_by=(ServiceRecord.ended_at.desc(), ServiceRecord.id.desc()),
            )
            .label("sample_rank"),
        )
        .where(ServiceRecord.service_id.in_(service_ids))
        .subquery()
    )
    record_rows = db.execute(
        select(recent_records.c.service_id, recent_records.c.duration_sec)
        .where(recent_records.c.sample_rank <= _RECENT_SAMPLE_LIMIT)
        .order_by(
            recent_records.c.service_id,
            recent_records.c.sample_rank.desc(),
        )
    ).all()
    histories: dict[UUID, list[float]] = defaultdict(list)
    for service_id, duration_sec in record_rows:
        histories[service_id].append(duration_sec / 60)

    duration_estimates: dict[UUID, tuple[float, float, float, int]] = {}
    for service_id in service_ids:
        samples = histories[service_id]
        if samples:
            estimate = samples[0]
            for observed in samples[1:]:
                estimate = ewma(estimate, observed, settings.EWMA_ALPHA)
        else:
            estimate = float(services[service_id].expected_duration_min)
        minimum, maximum = estimate_range(estimate, samples)
        duration_estimates[service_id] = (
            estimate,
            minimum,
            maximum,
            len(samples),
        )

    for ticket in waiting_tickets:
        estimate_total = 0.0
        minimum_total = 0.0
        maximum_total = 0.0
        sample_counts: list[int] = []

        for active_ticket in tickets_ahead[ticket.id]:
            estimate, minimum, maximum, sample_count = duration_estimates[
                active_ticket.service_id
            ]
            sample_counts.append(sample_count)
            if active_ticket.status == TicketStatus.SERVING:
                if active_ticket.serving_at is None:
                    raise RuntimeError("A SERVING ticket is missing serving_at")
                elapsed_min = max(
                    0.0,
                    (updated_at - active_ticket.serving_at).total_seconds() / 60,
                )
                estimate = max(0.0, estimate - elapsed_min)
                minimum = max(0.0, minimum - elapsed_min)
                maximum = max(0.0, maximum - elapsed_min)

            estimate_total += estimate
            minimum_total += minimum
            maximum_total += maximum

        confidence = (
            _confidence_level(min(sample_counts))
            if sample_counts
            else _confidence_level(0)
        )
        results[ticket.id] = EtaEstimate(
            estimate_min=round(estimate_total, 2),
            min_min=round(minimum_total, 2),
            max_min=round(maximum_total, 2),
            confidence=confidence,
            updated_at=updated_at,
        )

    return results


def estimate_ticket_eta(
    db: Session,
    ticket: Ticket,
    now: datetime | None = None,
) -> EtaEstimate | None:
    """Estimate one ticket using the same logic as ticket-list responses."""
    return estimate_ticket_etas(db, [ticket], now)[ticket.id]
