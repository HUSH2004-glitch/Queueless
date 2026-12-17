"""Request and response models for authentication and the current-user profile."""
from typing import Literal
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

from app.features.auth.models import UserRole


def validate_password_strength(value: str) -> str:
    """Enforce password length and complexity for account credentials."""
    if not 8 <= len(value) <= 128:
        raise ValueError("Password must be between 8 and 128 characters")
    if not any(char.isalpha() for char in value) or not any(
        char.isdigit() for char in value
    ):
        raise ValueError("Password must contain at least one letter and one number")
    return value


class RegisterRequest(BaseModel):
    """Validated public fields used to create a customer or business owner."""

    model_config = ConfigDict(extra="forbid")

    email: str = Field(
        min_length=3,
        max_length=255,
        pattern=r"^[^@\s]+@[^@\s]+\.[^@\s]+$",
    )
    password: str = Field(min_length=8, max_length=128)
    full_name: str = Field(min_length=1, max_length=120)
    role: Literal["CUSTOMER", "BUSINESS_OWNER"] = "CUSTOMER"
    phone: str | None = Field(default=None, max_length=32)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        return value.strip().lower()

    @field_validator("password")
    @classmethod
    def require_letters_and_numbers(cls, value: str) -> str:
        return validate_password_strength(value)

    @field_validator("full_name")
    @classmethod
    def validate_full_name(cls, value: str) -> str:
        value = value.strip()
        if not value:
            raise ValueError("Full name cannot be blank")
        return value


class LoginRequest(BaseModel):
    """Email and password submitted to the login endpoint."""

    model_config = ConfigDict(extra="forbid")

    email: str = Field(
        min_length=3,
        max_length=255,
        pattern=r"^[^@\s]+@[^@\s]+\.[^@\s]+$",
    )
    password: str = Field(max_length=128)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        return value.strip().lower()


class AccessibilityPreferences(BaseModel):
    """Validated, account-level display and announcement settings."""

    model_config = ConfigDict(extra="forbid")

    text_scale: Literal[1.0, 1.25, 1.5, 1.75, 2.0] = 1.0
    high_contrast: bool = False
    large_buttons: bool = False
    announcement_frequency: Literal["off", "once"] = "off"


class UserRead(BaseModel):
    """Public user fields; deliberately excludes password_hash."""

    model_config = ConfigDict(from_attributes=True)

    id: UUID
    email: str
    full_name: str
    phone: str | None
    role: UserRole
    language: str
    accessibility_preferences: AccessibilityPreferences
    is_active: bool


class TokenResponse(BaseModel):
    """Login result containing a bearer token and the public user profile."""

    access_token: str
    token_type: Literal["bearer"] = "bearer"
    user: UserRead


class ProfileUpdate(BaseModel):
    """Fields that the authenticated user may update on their own profile."""

    model_config = ConfigDict(extra="forbid")

    full_name: str | None = Field(default=None, min_length=2, max_length=120)
    phone: str | None = Field(default=None, min_length=7, max_length=32)
    language: Literal["en", "ur"] | None = None
    accessibility_preferences: AccessibilityPreferences | None = None

    @field_validator("full_name")
    @classmethod
    def validate_full_name(cls, value: str | None) -> str | None:
        if value is None:
            return value
        value = value.strip()
        if len(value) < 2 or len(value) > 120:
            raise ValueError("Full name must be between 2 and 120 characters")
        return value

    @field_validator("phone")
    @classmethod
    def validate_phone(cls, value: str | None) -> str | None:
        if value is None:
            return value
        value = value.strip()
        if len(value) < 7 or len(value) > 32:
            raise ValueError("Phone must be between 7 and 32 characters")
        return value

    @model_validator(mode="after")
    def validate_patch_fields(self) -> "ProfileUpdate":
        if not self.model_fields_set:
            raise ValueError("At least one profile field must be provided")
        if "full_name" in self.model_fields_set and self.full_name is None:
            raise ValueError("Full name cannot be null")
        if "language" in self.model_fields_set and self.language is None:
            raise ValueError("Language cannot be null")
        if (
            "accessibility_preferences" in self.model_fields_set
            and self.accessibility_preferences is None
        ):
            raise ValueError("Accessibility preferences cannot be null")
        return self


class ChangePasswordRequest(BaseModel):
    """Validated current and replacement passwords for an authenticated user."""

    model_config = ConfigDict(extra="forbid")

    current_password: str = Field(min_length=1, max_length=128)
    new_password: str = Field(min_length=8, max_length=128)

    @field_validator("new_password")
    @classmethod
    def validate_new_password(cls, value: str) -> str:
        return validate_password_strength(value)
