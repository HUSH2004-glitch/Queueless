"""Request and response schemas for user preferences."""
from datetime import datetime
from typing import Literal
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, field_validator

ThemeOption = Literal["light", "dark", "system"]
VoiceFrequencyOption = Literal["once", "every_change", "off"]
ReminderMinutes = Literal[5, 10, 15, 30, 45, 60, 90, 120]


class UserPreferencesRead(BaseModel):
    """Serialized preferences returned for the authenticated user."""

    model_config = ConfigDict(from_attributes=True)

    user_id: UUID
    theme: ThemeOption
    minimal_mode: bool
    text_scale: float
    high_contrast: bool
    large_buttons: bool
    reduce_motion: bool
    voice_enabled: bool
    voice_frequency: VoiceFrequencyOption
    reminder_minutes: list[int]
    reminders_enabled: bool
    updated_at: datetime


class UserPreferencesUpdate(BaseModel):
    """Validated payload for replacing the authenticated user's preferences."""

    model_config = ConfigDict(extra="forbid")

    theme: ThemeOption = "system"
    minimal_mode: bool = False
    text_scale: float = Field(default=1.0, ge=1.0, le=2.0, allow_inf_nan=False)
    high_contrast: bool = False
    large_buttons: bool = False
    reduce_motion: bool = False
    voice_enabled: bool = False
    voice_frequency: VoiceFrequencyOption = "off"
    reminder_minutes: list[ReminderMinutes] = Field(default_factory=lambda: [60, 30], min_length=1, max_length=8)
    reminders_enabled: bool = True

    @field_validator("reminder_minutes")
    @classmethod
    def validate_reminder_minutes(cls, values: list[int]) -> list[int]:
        allowed = {5, 10, 15, 30, 45, 60, 90, 120}
        if not values or len(set(values)) != len(values) or any(value not in allowed for value in values):
            raise ValueError("Reminder minutes must be unique allowed values")
        return sorted(values, reverse=True)
