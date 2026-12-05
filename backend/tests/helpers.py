"""Small factory functions that build valid rows for tests."""
import uuid

from app.features.auth.models import User, UserRole
from app.features.businesses.models import Business, BusinessCategory, Service
from app.features.queues.models import Queue, QueueSession, Ticket


def make_user(db, role=UserRole.CUSTOMER, email=None):
    user = User(email=email or f"{uuid.uuid4().hex[:8]}@test.com",
                password_hash="x", full_name="Test User", role=role)
    db.add(user)
    db.flush()  # sends INSERT now so constraints fire inside the test
    return user


def make_business(db):
    owner = make_user(db, UserRole.BUSINESS_OWNER)
    biz = Business(owner_id=owner.id, name="Ali Barbers", category=BusinessCategory.BARBER)
    db.add(biz)
    db.flush()
    service = Service(business_id=biz.id, name="Haircut", expected_duration_min=25)
    queue = Queue(business_id=biz.id)
    db.add_all([service, queue])
    db.flush()
    session = QueueSession(queue_id=queue.id)
    db.add(session)
    db.flush()
    return biz, service, queue, session


def make_ticket(db, queue, session, service, seq, customer=None, walkin=None):
    t = Ticket(queue_id=queue.id, session_id=session.id, service_id=service.id,
               customer_id=customer.id if customer else None, walkin_name=walkin,
               sequence_no=seq)
    db.add(t)
    db.flush()
    return t
