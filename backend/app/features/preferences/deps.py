"""Dependencies for resolving the authenticated user's preferences."""
from fastapi import Depends
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.features.auth.deps import get_current_user
from app.features.auth.models import User
from app.features.preferences.models import UserPreferences
from app.features.preferences.service import get_or_create_preferences


def get_current_user_preferences(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> UserPreferences:
    """Load or initialize the authenticated user's preferences row."""
    return get_or_create_preferences(db, current_user)
