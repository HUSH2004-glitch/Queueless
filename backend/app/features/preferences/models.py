"""Database model for persisted user display, accessibility, and voice preferences."""
from datetime import datetime
from decimal import Decimal
import uuid

from sqlalchemy import (
    ARRAY,
    Boolean,
    CheckConstraint,
    DateTime,
    ForeignKey,
    Integer,
    Numeric,
    String,
    func,
    text,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base


class UserPreferences(Base):
    """Per-user UI theme, accessibility, motion, and voice preferences."""

    __tablename__ = "user_preferences"
    __table_args__ = (
        CheckConstraint(
            "theme IN ('light', 'dark', 'system')",
            name="ck_user_preferences_theme",
        ),
        CheckConstraint(
            "text_scale >= 1.0 AND text_scale <= 2.0",
            name="ck_user_preferences_text_scale",
        ),
        CheckConstraint(
            "voice_frequency IN ('once', 'every_change', 'off')",
            name="ck_user_preferences_voice_frequency",
        ),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="RESTRICT"),
        primary_key=True,
    )
    theme: Mapped[str] = mapped_column(
        String(16),
        nullable=False,
        default="system",
        server_default=text("'system'"),
    )
    minimal_mode: Mapped[bool] = mapped_column(
        Boolean,
        nullable=False,
        default=False,
        server_default=text("false"),
    )
    text_scale: Mapped[Decimal] = mapped_column(
        Numeric(4, 2),
        nullable=False,
        default=Decimal("1.00"),
        server_default=text("1.00"),
    )
    high_contrast: Mapped[bool] = mapped_column(
        Boolean,
        nullable=False,
        default=False,
        server_default=text("false"),
    )
    large_buttons: Mapped[bool] = mapped_column(
        Boolean,
        nullable=False,
        default=False,
        server_default=text("false"),
    )
    reduce_motion: Mapped[bool] = mapped_column(
        Boolean,
        nullable=False,
        default=False,
        server_default=text("false"),
    )
    voice_enabled: Mapped[bool] = mapped_column(
        Boolean,
        nullable=False,
        default=False,
        server_default=text("false"),
    )
    voice_frequency: Mapped[str] = mapped_column(
        String(16),
        nullable=False,
        default="off",
        server_default=text("'off'"),
    )
    reminder_minutes: Mapped[list[int]] = mapped_column(
        ARRAY(Integer), nullable=False, default=lambda: [60, 30], server_default=text("'{60,30}'")
    )
    reminders_enabled: Mapped[bool] = mapped_column(
        Boolean, nullable=False, default=True, server_default=text("true")
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        nullable=False,
        server_default=func.now(),
        onupdate=func.now(),
    )
