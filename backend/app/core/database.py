"""Database engine, session factory and the FastAPI session dependency."""
from collections.abc import Iterator

from sqlalchemy import create_engine
from sqlalchemy.orm import DeclarativeBase, Session, sessionmaker

from app.core.config import settings

# The engine owns a pool of connections to PostgreSQL.
# pool_pre_ping=True tests a connection before using it, so a connection that
# PostgreSQL closed while idle does not cause a random error.
engine = create_engine(settings.DATABASE_URL, pool_pre_ping=True)

# A session is one "unit of work" (one transaction). autoflush/expire settings
# are left at safe defaults.
SessionLocal = sessionmaker(bind=engine, class_=Session)


class Base(DeclarativeBase):
    """Parent of every ORM model. Collects table metadata for Alembic."""


def get_db() -> Iterator[Session]:
    """FastAPI dependency: give each request its own session, always close it."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
