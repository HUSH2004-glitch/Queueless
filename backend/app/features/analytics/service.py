"""SQL-aggregated statistics for an owned business and UTC time interval."""
from datetime import datetime

from fastapi import HTTPException, status
from sqlalchemy import case, func, select
from sqlalchemy.orm import Session

from app.features.analytics.schemas import (
    BusinessStatsRead,
    HourStat,
    ServiceStat,
)
from app.features.businesses.models import Business, Service
from app.features.feedback.models import TicketFeedback
from app.features.queues.models import (
    Queue,
    ServiceRecord,
    Ticket,
    TicketStatus,
)


def _validate_interval(start: datetime, end: datetime) -> None:
    if start.tzinfo is None or end.tzinfo is None:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
            detail="from and to must include a timezone",
        )
    if end <= start:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
            detail="to must be later than from",
        )


def get_business_stats(
    db: Session,
    business: Business,
    start: datetime,
    end: datetime,
) -> BusinessStatsRead:
    """Aggregate ticket, service-record, feedback, and time-of-day data."""
    _validate_interval(start, end)
    queue_ids = select(Queue.id).where(Queue.business_id == business.id)
    ticket_totals = db.execute(
        select(
            func.count(Ticket.id),
            func.count(
                case((Ticket.status == TicketStatus.CANCELLED, Ticket.id))
            ),
            func.count(case((Ticket.status == TicketStatus.NO_SHOW, Ticket.id))),
        ).where(
            Ticket.queue_id.in_(queue_ids),
            Ticket.joined_at >= start,
            Ticket.joined_at < end,
        )
    ).one()
    total_tickets, cancelled_tickets, no_show_tickets = ticket_totals

    record_totals = db.execute(
        select(
            func.count(ServiceRecord.id),
            func.avg(ServiceRecord.waited_sec),
            func.avg(ServiceRecord.duration_sec),
        ).where(
            ServiceRecord.queue_id.in_(queue_ids),
            ServiceRecord.ended_at >= start,
            ServiceRecord.ended_at < end,
        )
    ).one()
    customers_served, average_wait_seconds, average_service_seconds = record_totals

    top_service_rows = db.execute(
        select(
            Service.id,
            Service.name,
            func.count(ServiceRecord.id).label("served"),
        )
        .join(ServiceRecord, ServiceRecord.service_id == Service.id)
        .where(
            ServiceRecord.queue_id.in_(queue_ids),
            ServiceRecord.ended_at >= start,
            ServiceRecord.ended_at < end,
        )
        .group_by(Service.id, Service.name)
        .order_by(func.count(ServiceRecord.id).desc(), Service.name.asc())
        .limit(5)
    ).all()

    hourly_rows = db.execute(
        select(
            func.extract(
                "hour",
                func.timezone("UTC", ServiceRecord.ended_at),
            ).label("hour"),
            func.count(ServiceRecord.id),
        )
        .where(
            ServiceRecord.queue_id.in_(queue_ids),
            ServiceRecord.ended_at >= start,
            ServiceRecord.ended_at < end,
        )
        .group_by("hour")
        .order_by("hour")
    ).all()
    hourly_counts = {int(hour): count for hour, count in hourly_rows}

    average_rating = db.scalar(
        select(func.avg(TicketFeedback.rating))
        .join(Ticket, Ticket.id == TicketFeedback.ticket_id)
        .where(
            Ticket.queue_id.in_(queue_ids),
            TicketFeedback.created_at >= start,
            TicketFeedback.created_at < end,
        )
    )

    total_tickets = total_tickets or 0
    return BusinessStatsRead(
        customers_served=customers_served or 0,
        avg_wait_min=(
            float(average_wait_seconds) / 60
            if average_wait_seconds is not None
            else 0
        ),
        avg_service_min=(
            float(average_service_seconds) / 60
            if average_service_seconds is not None
            else 0
        ),
        cancellation_rate=(
            cancelled_tickets * 100 / total_tickets if total_tickets else 0
        ),
        no_show_rate=(
            no_show_tickets * 100 / total_tickets if total_tickets else 0
        ),
        top_services=[
            ServiceStat(
                service_id=service_id,
                service_name=service_name,
                customers_served=served,
            )
            for service_id, service_name, served in top_service_rows
        ],
        hourly_distribution=[
            HourStat(hour=hour, customers_served=hourly_counts.get(hour, 0))
            for hour in range(24)
        ],
        avg_rating=float(average_rating) if average_rating is not None else 0,
    )
