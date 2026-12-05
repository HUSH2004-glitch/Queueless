"""Authentication and profile business rules."""
from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.core.security import create_access_token, hash_password, verify_password
from app.features.auth.models import User, UserRole
from app.features.auth.schemas import ProfileUpdate, RegisterRequest


def register_user(db: Session, request: RegisterRequest) -> User:
    """Create and persist a user after hashing the submitted password."""
    email = request.email.strip().lower()
    existing_user = db.scalar(select(User).where(User.email == email))
    if existing_user is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="An account with this email already exists",
        )

    user = User(
        email=email,
        password_hash=hash_password(request.password),
        full_name=request.full_name,
        phone=request.phone,
        role=UserRole(request.role),
    )
    db.add(user)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        if db.scalar(select(User.id).where(User.email == email)) is not None:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="An account with this email already exists",
            )
        raise
    db.refresh(user)
    return user


def authenticate_user(db: Session, email: str, password: str) -> tuple[User, str]:
    """Verify credentials and issue a token, using one error for bad logins."""
    user = db.scalar(select(User).where(User.email == email.strip().lower()))
    if (
        user is None
        or not user.is_active
        or not verify_password(password, user.password_hash)
    ):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return user, create_access_token(user.id)


def update_profile(db: Session, user: User, changes: ProfileUpdate) -> User:
    """Apply only explicitly supplied profile fields and persist the result."""
    for field in changes.model_fields_set:
        setattr(user, field, getattr(changes, field))
    db.commit()
    db.refresh(user)
    return user
