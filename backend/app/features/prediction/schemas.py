"""Response schema for ticket waiting-time estimates."""
from datetime import datetime
from typing import Literal

from pydantic import BaseModel, Field


class EtaEstimate(BaseModel):
    estimate_min: float = Field(ge=0)
    min_min: float = Field(ge=0)
    max_min: float = Field(ge=0)
    confidence: Literal["low", "medium", "high"]
    updated_at: datetime
