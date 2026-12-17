"""Business rules for reading and updating per-user preferences."""
from datetime import datetime, timezone
from decimal import Decimal

from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.features.auth.models import User
from app.features.preferences.models import UserPreferences
from app.features.preferences.schemas import UserPreferencesUpdate


def get_or_create_preferences(db: Session, user: User) -> UserPreferences:
    """Return the user's preferences row, inserting defaults on first read."""
    prefs = db.get(UserPreferences, user.id)
    if prefs is not None:
        return prefs

    prefs = UserPreferences(user_id=user.id)
    db.add(prefs)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        existing = db.get(UserPreferences, user.id)
        if existing is not None:
            return existing
        raise
    db.refresh(prefs)
    return prefs


def update_preferences(
    db: Session,
    user: User,
    payload: UserPreferencesUpdate,
) -> UserPreferences:
    """Persist validated preferences for the authenticated user."""
    prefs = get_or_create_preferences(db, user)
    prefs.theme = payload.theme
    prefs.minimal_mode = payload.minimal_mode
    prefs.text_scale = Decimal(f"{payload.text_scale:.2f}")
    prefs.high_contrast = payload.high_contrast
    prefs.large_buttons = payload.large_buttons
    prefs.reduce_motion = payload.reduce_motion
    prefs.voice_enabled = payload.voice_enabled
    prefs.voice_frequency = payload.voice_frequency
    prefs.reminder_minutes = payload.reminder_minutes
    prefs.reminders_enabled = payload.reminders_enabled
    prefs.updated_at = datetime.now(timezone.utc)
    db.commit()
    db.refresh(prefs)
    return prefs
