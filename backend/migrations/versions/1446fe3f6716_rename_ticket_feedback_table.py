"""rename ticket feedback table

Revision ID: 1446fe3f6716
Revises: 05a1477a7da2
Create Date: 2026-12-17 05:01:02.446387
"""
from alembic import op

revision = '1446fe3f6716'
down_revision = '05a1477a7da2'
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.rename_table("ticket_feedback", "feedback")
    op.execute(
        "ALTER TABLE feedback RENAME CONSTRAINT "
        "ck_ticket_feedback_rating TO ck_feedback_rating"
    )
    op.execute(
        "ALTER TABLE feedback RENAME CONSTRAINT "
        "ck_ticket_feedback_wait_accuracy TO ck_feedback_wait_accuracy"
    )


def downgrade() -> None:
    op.execute(
        "ALTER TABLE feedback RENAME CONSTRAINT "
        "ck_feedback_rating TO ck_ticket_feedback_rating"
    )
    op.execute(
        "ALTER TABLE feedback RENAME CONSTRAINT "
        "ck_feedback_wait_accuracy TO ck_ticket_feedback_wait_accuracy"
    )
    op.rename_table("feedback", "ticket_feedback")
