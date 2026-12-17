"""Create the first administrator from credentials entered interactively."""
from collections.abc import Callable
from getpass import getpass
from typing import ContextManager

from pydantic import ValidationError
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.core.database import SessionLocal
from app.core.security import hash_password
from app.features.auth.models import User, UserRole
from app.features.auth.schemas import LoginRequest, validate_password_strength


def create_admin(db: Session, email: str, password: str) -> User:
    """Create one ADMIN account, refusing duplicate normalized email addresses."""
    normalized_email = LoginRequest(email=email.strip(), password="").email
    validate_password_strength(password)
    if db.scalar(select(User.id).where(User.email == normalized_email)) is not None:
        raise ValueError("An account with this email already exists")

    admin = User(
        email=normalized_email,
        password_hash=hash_password(password),
        full_name="Administrator",
        role=UserRole.ADMIN,
    )
    db.add(admin)
    try:
        db.commit()
    except IntegrityError as error:
        db.rollback()
        if db.scalar(select(User.id).where(User.email == normalized_email)) is not None:
            raise ValueError("An account with this email already exists") from error
        raise
    db.refresh(admin)
    return admin


def main(
    session_factory: Callable[[], ContextManager[Session]] = SessionLocal,
    input_fn: Callable[[str], str] = input,
    password_fn: Callable[[str], str] = getpass,
) -> int:
    """Prompt securely for admin credentials and print only the outcome."""
    email = input_fn("Admin email: ")
    password = password_fn("Admin password: ")
    confirmation = password_fn("Confirm admin password: ")
    if password != confirmation:
        print("Admin creation failed: passwords do not match")
        return 1

    try:
        with session_factory() as db:
            admin = create_admin(db, email, password)
    except (ValidationError, ValueError) as error:
        print(f"Admin creation failed: {error}")
        return 1

    print(f"Admin account created for {admin.email}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
