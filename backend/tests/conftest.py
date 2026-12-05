"""Shared test setup.

Tests run against a REAL PostgreSQL database named *_test (never your dev data).
The schema is created by running the actual Alembic migrations, so the
migrations themselves are tested too.
"""
import os

import pytest
from alembic import command
from alembic.config import Config
from sqlalchemy import create_engine
from sqlalchemy.orm import Session

TEST_DATABASE_URL = os.environ.get(
    "TEST_DATABASE_URL",
    "postgresql+psycopg://postgres:postgres@localhost:5432/queueless_test",
)
# Safety guard: refuse to run against anything that is not clearly a test DB.
assert TEST_DATABASE_URL.split("?")[0].rsplit("/", 1)[-1].endswith("_test"), (
    "TEST_DATABASE_URL must point to a database whose name ends with '_test'"
)
# Make the application itself (e.g. the /health route) use the test database too.
os.environ["DATABASE_URL"] = TEST_DATABASE_URL


def alembic_cfg(database_url: str | None = None) -> Config:
    cfg = Config("alembic.ini")
    url = database_url or TEST_DATABASE_URL
    cfg.set_main_option("sqlalchemy.url", url.replace("%", "%%"))
    return cfg


@pytest.fixture(scope="session")
def engine():
    command.upgrade(alembic_cfg(), "head")  # build the schema from migrations
    eng = create_engine(TEST_DATABASE_URL)
    yield eng
    eng.dispose()


@pytest.fixture()
def db(engine):
    """A session wrapped in a transaction that is rolled back after each test."""
    connection = engine.connect()
    outer = connection.begin()
    # create_savepoint: a failed INSERT (constraint test) rolls back only a
    # savepoint, so the test can keep using the session afterwards.
    session = Session(bind=connection, join_transaction_mode="create_savepoint")
    yield session
    session.close()
    outer.rollback()
    connection.close()
