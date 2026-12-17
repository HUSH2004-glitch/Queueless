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
- `61c8dfd70184`: `users.accessibility_preferences` (`JSONB`, non-null default `'{}'::jsonb`)
- `bb3d9f9de579`: `user_preferences` (`user_id` PK/FK→`users.id` RESTRICT; `theme` `'light'|'dark'|'system'` default `'system'`; `minimal_mode` bool default `false`; `text_scale` `NUMERIC(4,2)` default `1.00` CHECK `1.0..2.0`; `high_contrast` bool default `false`; `large_buttons` bool default `false`; `reduce_motion` bool default `false`; `voice_enabled` bool default `false`; `voice_frequency` `'once'|'every_change'|'off'` default `'off'`; `updated_at` `timestamptz`).
- `05a1477a7da2`: `notifications` (UUID id; RESTRICT FK to `users`; type and localization title/body keys; JSONB params; nullable `read_at`; `created_at`; `(user_id, created_at)` index) and the original feedback table.
- `1446fe3f6716`: data-preserving rename of `ticket_feedback` to `feedback`; `feedback.ticket_id` is a unique RESTRICT FK to `tickets`; ratings and wait accuracy are constrained to 1–5; optional comment is limited to 500 characters.
- `9d24935df1bf`: admin/report data layer. `users.suspended_at` and `users.suspended_reason` record suspension without changing `is_active`; `businesses.is_verified` defaults false, and its nullable suspension fields support public-list and queue restrictions. `reports` stores a reporter, category, subject, description, optional related business/ticket, status, optional assigned admin, timestamps, and optional resolution time; category/status and text lengths are checked. `report_messages` stores report-linked author messages, with an internal-note flag. `audit_logs` stores actor/action/target/reason/JSONB details and has database triggers rejecting UPDATE, DELETE, and TRUNCATE. All foreign keys use RESTRICT. Report indexes cover status, reporter, and creation time; audit indexes cover creation time and target.
- Planned for v2: refresh_tokens, notification_jobs (+schedule_version on tickets), device_tokens, business_staff.

## Key ideas
- Position is derived: ahead = active tickets in the same session with smaller sequence_no.
- Walk-in ticket: customer_id NULL + walkin_name set.
- Foreign keys use RESTRICT: history cannot be accidentally deleted.
- Indexes: users.email, businesses(owner, name, category), tickets(session,status,sequence), services(business), events(queue).

## Admin data-layer behavior

- `is_active` remains the account login switch. A correct-password login for a
  user with `suspended_at` set returns HTTP 403 with code
  `ACCOUNT_SUSPENDED`; suspension does not mutate `is_active`.
- Public business search omits suspended businesses. Queue opening and joining
  are rejected while the owning business has `suspended_at` set.
- `backend/scripts/create_admin.py` creates the first ADMIN interactively; the
  script does not print passwords and refuses duplicate email addresses.
- The tables intentionally add no admin/report HTTP routes in this phase.

## Relationships
users 1—1 user_preferences · users 1—* businesses · users 1—* notifications · businesses 1—* services · businesses 1—1 queues 1—* queue_sessions 1—* tickets *—1 services · tickets *—1 users (nullable) · tickets 1—* queue_events · tickets 1—1 service_records · tickets 1—0..1 feedback.

## Verified by tests

`tests/test_models.py`, `tests/test_migrations.py`,
`tests/features/preferences/test_preferences.py`,
`tests/features/notifications/test_notifications.py`,
`tests/features/feedback/test_feedback.py`, and
`tests/features/analytics/test_analytics.py`,
`tests/features/reports/test_models.py`, and
`tests/features/admin/test_create_admin.py` cover model constraints,
ownership/read isolation, queue-generated notification events, feedback
eligibility, known analytics aggregates, empty intervals, and migration
upgrade→downgrade→upgrade. Auth and business feature tests cover account and
business suspension rules, including the explicit suspended-login response.
