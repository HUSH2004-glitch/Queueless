"""Request and response models for businesses and their services."""
from typing import Any
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

from app.features.businesses.models import BusinessCategory
from app.features.queues.models import QueueStatus


class BusinessCreate(BaseModel):
    """Fields a business owner may provide when creating a business."""

    model_config = ConfigDict(extra="forbid")

    name: str = Field(min_length=1, max_length=160)
    name_ur: str | None = Field(default=None, max_length=160)
    description: str | None = None
    description_ur: str | None = None
    category: BusinessCategory
    address: str | None = Field(default=None, max_length=255)
    latitude: float | None = Field(default=None, ge=-90, le=90)
    longitude: float | None = Field(default=None, ge=-180, le=180)
    phone: str | None = Field(default=None, max_length=32)
    opening_hours: dict[str, Any] | None = None

    @field_validator("name")
    @classmethod
    def validate_name(cls, value: str) -> str:
        value = value.strip()
        if not value:
            raise ValueError("Business name cannot be blank")
        return value

    @model_validator(mode="after")
    def validate_coordinates(self) -> "BusinessCreate":
        if (self.latitude is None) != (self.longitude is None):
            raise ValueError("Latitude and longitude must be provided together")
        return self


class BusinessUpdate(BaseModel):
    """Fields an owning user may update on a business."""

    model_config = ConfigDict(extra="forbid")

    name: str | None = Field(default=None, min_length=1, max_length=160)
    name_ur: str | None = Field(default=None, max_length=160)
    description: str | None = None
    description_ur: str | None = None
    category: BusinessCategory | None = None
    address: str | None = Field(default=None, max_length=255)
    latitude: float | None = Field(default=None, ge=-90, le=90)
    longitude: float | None = Field(default=None, ge=-180, le=180)
    phone: str | None = Field(default=None, max_length=32)
    opening_hours: dict[str, Any] | None = None
    is_active: bool | None = None

    @field_validator("name")
    @classmethod
    def validate_name(cls, value: str | None) -> str | None:
        if value is None:
            return value
        value = value.strip()
        if not value:
            raise ValueError("Business name cannot be blank")
        return value

    @model_validator(mode="after")
    def validate_changes(self) -> "BusinessUpdate":
        if not self.model_fields_set:
            raise ValueError("At least one business field must be provided")
        for field in ("name", "category", "is_active"):
            if field in self.model_fields_set and getattr(self, field) is None:
                raise ValueError(f"{field} cannot be null")
        return self


class BusinessSearchParams(BaseModel):
    """Public business search filters supplied as query parameters."""

    q: str | None = Field(default=None, max_length=160)
    category: BusinessCategory | None = None
    lat: float | None = Field(default=None, ge=-90, le=90)
    lng: float | None = Field(default=None, ge=-180, le=180)

    @field_validator("q")
    @classmethod
    def normalize_query(cls, value: str | None) -> str | None:
        if value is None:
            return None
        value = value.strip()
        return value or None

    @model_validator(mode="after")
    def validate_coordinates(self) -> "BusinessSearchParams":
        if (self.lat is None) != (self.lng is None):
            raise ValueError("Latitude and longitude must be provided together")
        return self


class BusinessRead(BaseModel):
    """Business information visible to public clients."""

    model_config = ConfigDict(from_attributes=True)

    id: UUID
    owner_id: UUID
    name: str
    name_ur: str | None
    description: str | None
    description_ur: str | None
    category: BusinessCategory
    address: str | None
    latitude: float | None
    longitude: float | None
    phone: str | None
    opening_hours: dict[str, Any] | None
    is_active: bool
    queue_id: UUID | None = None
    queue_status: QueueStatus | None = None
    distance_km: float | None = None


class ServiceCreate(BaseModel):
    """Fields an owner provides when adding a service."""

    model_config = ConfigDict(extra="forbid")

    name: str = Field(min_length=1, max_length=120)
    name_ur: str | None = Field(default=None, max_length=120)
    expected_duration_min: int = Field(gt=0)

    @field_validator("name")
    @classmethod
    def validate_name(cls, value: str) -> str:
        value = value.strip()
        if not value:
            raise ValueError("Service name cannot be blank")
        return value


class ServiceUpdate(BaseModel):
    """Fields an owner may update or deactivate on a service."""

    model_config = ConfigDict(extra="forbid")

    name: str | None = Field(default=None, min_length=1, max_length=120)
    name_ur: str | None = Field(default=None, max_length=120)
    expected_duration_min: int | None = Field(default=None, gt=0)
    is_active: bool | None = None

    @field_validator("name")
    @classmethod
    def validate_name(cls, value: str | None) -> str | None:
        if value is None:
            return value
        value = value.strip()
        if not value:
            raise ValueError("Service name cannot be blank")
        return value

    @model_validator(mode="after")
    def validate_changes(self) -> "ServiceUpdate":
        if not self.model_fields_set:
            raise ValueError("At least one service field must be provided")
        for field in ("name", "expected_duration_min", "is_active"):
            if field in self.model_fields_set and getattr(self, field) is None:
                raise ValueError(f"{field} cannot be null")
        return self


class ServiceRead(BaseModel):
    """Public service information."""

    model_config = ConfigDict(from_attributes=True)

    id: UUID
    business_id: UUID
    name: str
    name_ur: str | None
    expected_duration_min: int
    is_active: bool
