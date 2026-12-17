from alembic import command
from sqlalchemy import inspect

from tests.conftest import alembic_cfg

EXPECTED = {"users", "user_preferences", "businesses", "services", "queues",
            "queue_sessions", "tickets", "queue_events", "service_records",
            "notifications", "feedback"}


def test_alembic_config_preserves_percent_encoded_credentials():
    url = "postgresql+psycopg://test:placeholder%40password@localhost:5432/queueless_test"

    assert alembic_cfg(url).get_main_option("sqlalchemy.url") == url


def test_upgrade_downgrade_upgrade(engine):
    cfg = alembic_cfg()
    command.downgrade(cfg, "base")
    assert EXPECTED.isdisjoint(inspect(engine).get_table_names())
    command.upgrade(cfg, "head")
    assert EXPECTED.issubset(inspect(engine).get_table_names())
