"""HTTP endpoints for account registration, login, and the current profile."""
from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.features.auth.deps import get_current_user
from app.features.auth.models import User
from app.features.auth.schemas import (
    ChangePasswordRequest,
    LoginRequest,
    ProfileUpdate,
    RegisterRequest,
    TokenResponse,
    UserRead,
)
from app.features.auth.service import (
    authenticate_user,
    change_password,
    register_user,
    update_profile,
)

router = APIRouter(tags=["auth"])


@router.post(
    "/auth/register",
    response_model=UserRead,
    status_code=status.HTTP_201_CREATED,
)
def register(request: RegisterRequest, db: Session = Depends(get_db)) -> User:
    """Register a customer or business owner."""
    return register_user(db, request)


@router.post("/auth/login", response_model=TokenResponse)
def login(
    request: LoginRequest,
    db: Session = Depends(get_db),
) -> TokenResponse:
    """Authenticate an email/password pair and return a bearer token."""
    user, token = authenticate_user(db, request.email, request.password)
    return TokenResponse(access_token=token, user=user)


@router.get("/users/me", response_model=UserRead)
def read_current_user(
    current_user: User = Depends(get_current_user),
) -> User:
    """Return the authenticated user's public profile."""
    return current_user


@router.patch("/users/me", response_model=UserRead)
def patch_current_user(
    changes: ProfileUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> User:
    """Update the authenticated user's own name, phone, or language."""
    return update_profile(db, current_user, changes)


@router.post("/users/me/change-password")
def post_change_password(
    payload: ChangePasswordRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict[str, str]:
    """Verify the current password and store a new Argon2 password hash."""
    change_password(db, current_user, payload)
    return {"detail": "Password updated"}
