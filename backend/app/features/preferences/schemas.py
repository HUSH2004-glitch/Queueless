"""Request and response schemas for user preferences."""
from datetime import datetime
from typing import Literal
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field

ThemeOption = Literal["light", "dark", "system"]
VoiceFrequencyOption = Literal["once", "every_change", "off"]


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
