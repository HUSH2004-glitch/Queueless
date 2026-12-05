# Database (PostgreSQL) – as implemented in migration 0001

All ids are UUIDs, all timestamps `timestamptz` (UTC). Enums are stored as text with a CHECK constraint (easy to change later with a migration).

## Tables in v1 (migration 0001)
| Table | Purpose | Key columns / constraints |
|---|---|---|
| users | Everyone who logs in | email UNIQUE; password_hash (Argon2); role (CUSTOMER/BUSINESS_OWNER/STAFF/ADMIN); language en/ur |
| businesses | A shop/clinic | owner_id→users (RESTRICT); category; lat/lng; opening_hours JSONB |
| services | What a business offers | UNIQUE(business_id,name); CHECK duration>0; is_active (deactivate, never delete) |
| queues | The line (one per business) | business_id UNIQUE; status CLOSED/OPEN/PAUSED; version counter |
| queue_sessions | One open→close "day" | partial UNIQUE index: only one row per queue with closed_at IS NULL; next_sequence |
| tickets | A place in line | UNIQUE(session_id,sequence_no); CHECK customer_id OR walkin_name; partial UNIQUE (queue_id,customer_id) for active statuses; qr_ref UNIQUE |
| queue_events | Append-only audit log | event_type, from/to status, actor |
| service_records | Real durations | ticket_id UNIQUE; duration_sec, waited_sec |

## Added in later migrations
refresh_tokens, notifications, notification_jobs (+schedule_version on tickets), device_tokens, user_preferences, business_staff, feedback.

## Key ideas
- Position is derived: ahead = active tickets in the same session with smaller sequence_no.
- Walk-in ticket: customer_id NULL + walkin_name set.
- Foreign keys use RESTRICT: history cannot be accidentally deleted.
- Indexes: users.email, businesses(owner, name, category), tickets(session,status,sequence), services(business), events(queue).

## Relationships
users 1—* businesses 1—* services · businesses 1—1 queues 1—* queue_sessions 1—* tickets *—1 services · tickets *—1 users (nullable) · tickets 1—* queue_events · tickets 1—1 service_records.

## Verified by tests (tests/test_models.py, test_migrations.py)
insert/read, duplicate email, relationship load, duration>0, duplicate service name, duplicate sequence, owner-or-walkin check, one active ticket per customer, re-join after completion, one open session, invalid status rejected, RESTRICT delete, migration upgrade→downgrade→upgrade.
