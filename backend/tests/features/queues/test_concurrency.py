from concurrent.futures import ThreadPoolExecutor
from threading import Barrier
from uuid import uuid4

from sqlalchemy import delete, select
from sqlalchemy.orm import Session

from app.features.auth.models import User, UserRole
from app.features.businesses.models import Business, BusinessCategory, Service
from app.features.notifications.models import Notification
from app.features.queues.models import (
    Queue,
    QueueEvent,
    QueueSession,
    QueueStatus,
    Ticket,
)
from app.features.queues.service import join_queue


def test_fifty_concurrent_customers_get_contiguous_ticket_numbers(
    engine,
    monkeypatch,
):
    monkeypatch.setattr(
        "app.features.queues.service.publish_user_notification",
        lambda _user_id, _message: None,
    )
    queue_id = None
    business_id = None
    user_ids = []
    customer_ids = []
    service_id = None
    barrier = Barrier(50)

    try:
        with Session(engine) as setup_db:
            owner = User(
                email=f"queue-owner-{uuid4().hex}@example.test",
                password_hash="unused",
                full_name="Concurrency Test Owner",
                role=UserRole.BUSINESS_OWNER,
            )
            customers = [
                User(
                    email=f"queue-customer-{uuid4().hex}@example.test",
                    password_hash="unused",
                    full_name=f"Concurrency Customer {index}",
                    role=UserRole.CUSTOMER,
                )
                for index in range(50)
            ]
            setup_db.add_all([owner, *customers])
            setup_db.flush()
            business = Business(
                owner_id=owner.id,
                name=f"Concurrency Business {uuid4().hex}",
                category=BusinessCategory.OTHER,
            )
            setup_db.add(business)
            setup_db.flush()
            queue = Queue(business_id=business.id, status=QueueStatus.OPEN)
            setup_db.add(queue)
            setup_db.flush()
            queue_session = QueueSession(queue_id=queue.id, next_sequence=1)
            service = Service(
                business_id=business.id,
                name="Concurrency Service",
                expected_duration_min=15,
            )
            setup_db.add_all([queue_session, service])
            setup_db.flush()
            queue_id = queue.id
            business_id = business.id
            service_id = service.id
            customer_ids = [customer.id for customer in customers]
            user_ids = [owner.id, *customer_ids]
            setup_db.commit()

        def join_as_customer(customer_id):
            barrier.wait(timeout=45)
            with Session(engine) as worker_db:
                customer = worker_db.get(User, customer_id)
                ticket = join_queue(
                    worker_db,
                    queue_id,
                    service_id,
                    customer,
                )
                return ticket.sequence_no

        with ThreadPoolExecutor(max_workers=50) as executor:
            futures = [
                executor.submit(join_as_customer, customer_id)
                for customer_id in customer_ids
            ]
            allocated = [future.result(timeout=120) for future in futures]

        assert sorted(allocated) == list(range(1, 51))
        with Session(engine) as verify_db:
            saved_sequences = verify_db.scalars(
                select(Ticket.sequence_no)
                .where(Ticket.queue_id == queue_id)
                .order_by(Ticket.sequence_no)
            ).all()
            queue_version = verify_db.scalar(
                select(Queue.version).where(Queue.id == queue_id)
            )
            next_sequence = verify_db.scalar(
                select(QueueSession.next_sequence).where(
                    QueueSession.queue_id == queue_id
                )
            )
            assert saved_sequences == list(range(1, 51))
            assert queue_version == 50
            assert next_sequence == 51
    finally:
        if queue_id is not None and business_id is not None:
            with Session(engine) as cleanup_db:
                cleanup_db.execute(
                    delete(QueueEvent).where(QueueEvent.queue_id == queue_id)
                )
                cleanup_db.execute(
                    delete(Ticket).where(Ticket.queue_id == queue_id)
                )
                cleanup_db.execute(
                    delete(QueueSession).where(QueueSession.queue_id == queue_id)
                )
                cleanup_db.execute(delete(Queue).where(Queue.id == queue_id))
                cleanup_db.execute(
                    delete(Service).where(Service.business_id == business_id)
                )
                cleanup_db.execute(
                    delete(Notification).where(Notification.user_id.in_(user_ids))
                )
                cleanup_db.execute(
                    delete(Business).where(Business.id == business_id)
                )
                cleanup_db.execute(
                    delete(User).where(User.id.in_(user_ids))
                )
                cleanup_db.commit()
