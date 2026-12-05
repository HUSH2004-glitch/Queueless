"""Alembic environment: tells Alembic which DB to use and which models to compare."""
from logging.config import fileConfig

from alembic import context
from sqlalchemy import create_engine, pool

import app.core.registry  # noqa: F401  (registers all tables on Base.metadata)
from app.core.config import settings
from app.core.database import Base

config = context.config
if config.config_file_name is not None:
    fileConfig(config.config_file_name)

target_metadata = Base.metadata  # what autogenerate compares the database against


def _url() -> str:
    # Tests inject their own URL with cfg.set_main_option("sqlalchemy.url", ...).
    return config.get_main_option("sqlalchemy.url") or settings.DATABASE_URL


def run_migrations_offline() -> None:
    context.configure(url=_url(), target_metadata=target_metadata, literal_binds=True)
    with context.begin_transaction():
        context.run_migrations()


def run_migrations_online() -> None:
    engine = create_engine(_url(), poolclass=pool.NullPool)
    with engine.connect() as connection:
        context.configure(connection=connection, target_metadata=target_metadata)
        with context.begin_transaction():
            context.run_migrations()


if context.is_offline_mode():
    run_migrations_offline()
else:
    run_migrations_online()
