import enum
import uuid
from datetime import datetime

from sqlalchemy import (Boolean, CheckConstraint, DateTime, Enum, Float,
                        ForeignKey, Integer, String, Text, UniqueConstraint, func,
                        text)
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


class BusinessCategory(str, enum.Enum):
    BARBER = "BARBER"
    SALON = "SALON"
    CLINIC = "CLINIC"
    REPAIR = "REPAIR"
    GOVERNMENT = "GOVERNMENT"
    OTHER = "OTHER"


class Business(Base):
    """A shop/clinic/office that runs a queue. Owned by exactly one user."""

    __tablename__ = "businesses"

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    # RESTRICT: you cannot delete a user who still owns a business.
    owner_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="RESTRICT"), index=True
    )
    name: Mapped[str] = mapped_column(String(160), index=True)
    name_ur: Mapped[str | None] = mapped_column(String(160))
    description: Mapped[str | None] = mapped_column(Text)
    description_ur: Mapped[str | None] = mapped_column(Text)
    category: Mapped[BusinessCategory] = mapped_column(
        Enum(BusinessCategory, native_enum=False, create_constraint=True, length=20), index=True
    )
    address: Mapped[str | None] = mapped_column(String(255))
    latitude: Mapped[float | None] = mapped_column(Float)
    longitude: Mapped[float | None] = mapped_column(Float)
    phone: Mapped[str | None] = mapped_column(String(32))
    opening_hours: Mapped[dict | None] = mapped_column(JSONB)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)
    is_verified: Mapped[bool] = mapped_column(
        Boolean, nullable=False, default=False, server_default=text("false")
    )
    suspended_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    suspended_reason: Mapped[str | None] = mapped_column(Text)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )

    services: Mapped[list["Service"]] = relationship(back_populates="business")


class Service(Base):
    """Something a business offers, with an initial duration estimate."""

    __tablename__ = "services"
    __table_args__ = (
        UniqueConstraint("business_id", "name", name="uq_service_name_per_business"),
        CheckConstraint("expected_duration_min > 0", name="ck_service_duration_positive"),
    )

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    business_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("businesses.id", ondelete="RESTRICT"), index=True
    )
    name: Mapped[str] = mapped_column(String(120))
    name_ur: Mapped[str | None] = mapped_column(String(120))
    expected_duration_min: Mapped[int] = mapped_column(Integer)
    # Services are deactivated, not deleted, so old tickets keep their history.
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)

    business: Mapped[Business] = relationship(back_populates="services")
