"""HTTP endpoints for reading and replacing the authenticated user's preferences."""
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.features.auth.deps import get_current_user
from app.features.auth.models import User
from app.features.preferences.deps import get_current_user_preferences
from app.features.preferences.models import UserPreferences
from app.features.preferences.schemas import (
    UserPreferencesRead,
    UserPreferencesUpdate,
)
from app.features.preferences.service import update_preferences

router = APIRouter(tags=["preferences"])


@router.get("/users/me/preferences", response_model=UserPreferencesRead)
def read_preferences(
    preferences: UserPreferences = Depends(get_current_user_preferences),
) -> UserPreferences:
    """Return the authenticated user's preferences, creating defaults if absent."""
    return preferences


@router.put("/users/me/preferences", response_model=UserPreferencesRead)
def put_preferences(
    payload: UserPreferencesUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> UserPreferences:
    """Validate and save the authenticated user's preferences."""
    return update_preferences(db, current_user, payload)
