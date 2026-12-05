import pytest
from sqlalchemy import select, text
from sqlalchemy.exc import IntegrityError

from app.features.auth.models import User
from app.features.businesses.models import Service
from app.features.queues.models import QueueSession, Ticket, TicketStatus
from tests.helpers import make_business, make_ticket, make_user


def test_insert_and_read_user(db):
    user = make_user(db, email="ali@test.com")
    found = db.scalar(select(User).where(User.email == "ali@test.com"))
    assert found.id == user.id and found.language == "en" and found.is_active


def test_duplicate_email_rejected(db):
    make_user(db, email="dup@test.com")
    with pytest.raises(IntegrityError):
        make_user(db, email="dup@test.com")


def test_relationships_business_services(db):
    biz, service, _, _ = make_business(db)
    db.refresh(biz)
    assert [s.name for s in biz.services] == ["Haircut"]


def test_service_duration_must_be_positive(db):
    biz, *_ = make_business(db)
    with pytest.raises(IntegrityError):
        db.add(Service(business_id=biz.id, name="Bad", expected_duration_min=0))
        db.flush()


def test_duplicate_service_name_rejected(db):
    biz, *_ = make_business(db)
    with pytest.raises(IntegrityError):
        db.add(Service(business_id=biz.id, name="Haircut", expected_duration_min=10))
        db.flush()


def test_ticket_sequence_unique_per_session(db):
    _, service, queue, session = make_business(db)
    make_ticket(db, queue, session, service, 1, walkin="A")
    with pytest.raises(IntegrityError):
        make_ticket(db, queue, session, service, 1, walkin="B")


def test_ticket_needs_customer_or_walkin_name(db):
    _, service, queue, session = make_business(db)
    with pytest.raises(IntegrityError):
        make_ticket(db, queue, session, service, 1)


def test_one_active_ticket_per_customer_per_queue(db):
    _, service, queue, session = make_business(db)
    customer = make_user(db)
    make_ticket(db, queue, session, service, 1, customer=customer)
    with pytest.raises(IntegrityError):
        make_ticket(db, queue, session, service, 2, customer=customer)


def test_customer_can_rejoin_after_completion(db):
    _, service, queue, session = make_business(db)
    customer = make_user(db)
    first = make_ticket(db, queue, session, service, 1, customer=customer)
    first.status = TicketStatus.COMPLETED
    db.flush()
    make_ticket(db, queue, session, service, 2, customer=customer)  # allowed


def test_only_one_open_session_per_queue(db):
    _, _, queue, _ = make_business(db)  # already has one open session
    with pytest.raises(IntegrityError):
        db.add(QueueSession(queue_id=queue.id))
        db.flush()


def test_invalid_status_rejected_by_database(db):
    _, service, queue, session = make_business(db)
    t = make_ticket(db, queue, session, service, 1, walkin="A")
    with pytest.raises(Exception):
        db.execute(text("UPDATE tickets SET status='FLYING' WHERE id=:i"), {"i": t.id})


def test_cannot_delete_user_who_owns_business(db):
    biz, *_ = make_business(db)
    with pytest.raises(IntegrityError):
        db.execute(text("DELETE FROM users WHERE id=:i"), {"i": biz.owner_id})
