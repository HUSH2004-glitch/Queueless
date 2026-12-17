"""Response models for owner business statistics."""
from uuid import UUID

from pydantic import BaseModel


class ServiceStat(BaseModel):
    service_id: UUID
    service_name: str
    customers_served: int


class HourStat(BaseModel):
    hour: int
    customers_served: int


class BusinessStatsRead(BaseModel):
    customers_served: int
    avg_wait_min: float
    avg_service_min: float
    cancellation_rate: float
    no_show_rate: float
    top_services: list[ServiceStat]
    hourly_distribution: list[HourStat]
    avg_rating: float
