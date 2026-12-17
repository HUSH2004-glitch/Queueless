# UI and API test matrix

## Backend integration tests

These are API integration tests against the real PostgreSQL database whose name
ends in `_test`.

| Feature | Scenario | Expected result | Test |
|---|---|---|---|
| Notifications | Queue join, call, business cancellation, queue-close expiration | One persisted localized-key notification per event | `backend/tests/features/notifications/test_notifications.py` |
| Notifications | Waiting customer crosses two-ahead/one-ahead thresholds | Correct type and `ahead` parameter, without duplicate events | `backend/tests/features/notifications/test_notifications.py` |
| Notifications | Two users subscribe to notification WebSockets | Only the intended user's room receives the notification | `backend/tests/features/notifications/test_notifications.py` |
| Notifications | List, unread count, mark one, mark all | Data and read state remain scoped to the authenticated user | `backend/tests/features/notifications/test_notifications.py` |
| Feedback | Submit after completion, reject early/other user/owner/duplicate/bad values | 201 for one valid submission; 409, 403, or 422 for rejected cases | `backend/tests/features/feedback/test_feedback.py` |
| Analytics | Known ticket/service/feedback dataset | Exact aggregate values and UTC hourly buckets | `backend/tests/features/analytics/test_analytics.py` |
| Analytics | Empty interval and non-owner access | Zero metrics/24 empty buckets; non-owners receive 403 | `backend/tests/features/analytics/test_analytics.py` |

## Flutter widget tests

Reports are implemented below. Notification inbox, feedback, and analytics UI
remain pending their Flutter implementation phase.

| Feature | Scenario | Expected result |
|---|---|---|
| Notifications | Bell with zero, positive, and refreshed unread counts | Badge is hidden at zero and displays the current count otherwise |
| Inbox | Loading, populated, unread, read, and empty states | Correct localized state and notification content are rendered |
| Inbox | Mark one read and mark all read | Read state and unread badge update after successful API responses |
| Live notification | A notification arrives while the inbox/app is open | In-app toast appears; only the addressed user's stream is consumed |
| Voice | Voice announcements enabled/disabled | Announce only when enabled and use the selected EN/UR locale |
| Feedback | Invalid rating/comment, valid submit, and skip | Validation blocks invalid data; valid feedback submits once; skip dismisses |
| Analytics | Empty response and populated response | Empty state shows zero data; cards/charts use actual API values |
| Analytics | Loading, API error, and date-range changes | Loading/error states are visible and data refreshes for the selected range |
| Localization | New notification, feedback, and analytics screens in EN and UR | All user-facing strings are localized and Urdu layout respects RTL/Simple mode |
| New controls | Every new button and actionable icon | Each action has a focused interaction test and accessible label |

## Reports and admin triage

## Phase 2 customer discovery and ticket

| Feature | Scenario | Expected result | Test/status |
|---|---|---|---|
| Discovery | Loading, empty, paused, error/retry, search and category filter | States and filters render with localized labels and retry behavior | `mobile/test/features/discovery/discovery_screen_test.dart` — 6 focused tests passed |
| Discovery | Result metadata and category semantics | Nearby count, near-you metadata, and category icon semantics use localized strings | `mobile/test/features/discovery/discovery_screen_test.dart` — `shows localized result metadata and category semantics` passed |
| Ticket | Join flow and live ticket facts | Customer joins a service and sees ticket number, position, ahead count, ETA range, and connection state | `mobile/test/features/ticket/ticket_flow_test.dart` — focused suite passed |
| Ticket | Realtime update, reconnect, cancel, terminal state, Urdu and 200% scale | Newer queue events refresh once, reconnect refetches, terminal tickets cannot cancel, and layout remains localized/accesssible | `mobile/test/features/ticket/ticket_flow_test.dart`, `mobile/test/features/realtime/realtime_provider_test.dart` — passed |
| Customer regression | Auth and shared Ceramic & Jade controls | Phase 1 auth, localization, theme, and shared widget behavior remain green | `mobile/test/features/auth`, `mobile/test/core/l10n`, `mobile/test/core/theme`, `mobile/test/shared/widgets` — 25 tests passed |

## Reminders

| Layer | Scenario | Expected result | Test/status |
|---|---|---|---|
| Backend preferences | Enable/disable reminders and choose allowed times | Values persist; invalid, duplicate, or empty times return 422 | `tests/features/preferences/test_preferences.py` — 16 focused tests passed |
| Scheduler | Join and ETA/queue mutation | Versioned jobs are inserted; old PENDING jobs become CANCELLED; idempotency keys are unique | `tests/features/notifications/test_scheduler.py` — covered |
| Worker | Due, stale, terminal, retry, and concurrent claim | Only current WAITING tickets send; failures back off and fail after 3 attempts; SKIP LOCKED prevents duplicate claims | Worker integration coverage in progress |
| Flutter settings | Reminders switch and each time chip | State persists through the preferences repository; disabled state prevents chip changes | Focused widget test pending |
| Ticket | Reminder armed row | Selected reminder times are shown with localized text | Implemented; focused assertion pending |

## Admin console

## Phase 3 owner dashboard and platform branding

| Feature | Scenario | Expected result | Test/status |
|---|---|---|---|
| Owner dashboard | Closed, open, paused, called, and serving states | Only backend-supported actions are enabled; current/next/waiting values are real and state labels are localized | `mobile/test/features/queue_management/queue_management_test.dart` — passed |
| Owner dashboard | Close, complete, and no-show confirmations | Destructive mutations require confirmation before the repository call | `mobile/test/features/queue_management/queue_management_test.dart` — passed |
| Owner dashboard | Call-next blocked reason and empty waitlist | Disabled state explains the blocking current ticket; empty state is useful and contains no fake customer | `mobile/test/features/queue_management/queue_management_test.dart` — passed |
| Owner dashboard | Walk-in validation, WebSocket reconnect, Urdu RTL, 200% text | Walk-in remains validated, reconnect banner renders, RTL labels work, and the responsive layout has no overflow | `mobile/test/features/queue_management/queue_management_test.dart` — passed |
| Owner shell | Queue/business navigation and shared branded app bar | Existing owner routes remain reachable with language, theme, accessibility, help/reports, and sign-out controls | `mobile/test/features/queue_management/queue_management_test.dart` — passed |
| Platform branding | Android launcher/splash and Web favicon/PWA metadata | Ceramic & Jade assets are wired into existing platform paths without changing app identity or adding notification behavior | Web build passed; Android debug build blocked by missing NDK `28.2.13676358` — see `docs/ui-redesign-progress.md` |

| Layer | Scenario | Expected result | Test/status |
|---|---|---|---|
| Router | Customer navigates to `/admin` | Redirects to customer home; backend admin endpoints return 403 for non-admins | Guard implemented; focused test pending |
| Flutter admin shell | Phone width and web width >= 900px | Five labeled destinations render as bottom navigation / navigation rail | Implemented; manual responsive review pending |
| Overview | Loading, API error, empty audit, populated audit | Shared loading/error states and real count/audit values render | Implemented; focused widget test pending |
| Users | Search, suspend/reactivate reason, self/admin action | Search refreshes; reason is required; self/admin controls are disabled | Implemented; focused widget test pending |
| Businesses | Search and verification toggle | Real business list renders and verification action refreshes | Implemented; focused widget test pending |
| Reports | Admin inbox and conversation actions | Existing backend admin workflow is available; Flutter admin report detail is pending | Backend covered; Flutter pending |
| More | Audit log, announcements, settings, sign out | Navigation/actions are present; announcement send flow is pending | Partial; manual review pending |
| Localization/accessibility | EN/UR, RTL, Simple mode, semantics | New labels are localized and use existing theme primitives | Analyze passed; focused admin semantics tests pending |

| Layer | Scenario | Expected result | Test |
|---|---|---|---|
| Backend reports | Reporter isolation, public-only messages, payload bounds, report links | Other reporters receive 404; internal notes stay private; invalid or mismatched data is rejected | `backend/tests/features/reports/test_reports_api.py` |
| Backend reports | Five reports in one hour | First five succeed; the sixth returns 429 with `REPORT_RATE_LIMIT` | `backend/tests/features/reports/test_reports_api.py` |
| Backend admin | Search/filter/pagination, valid transitions and reopen | Admin-only results are paged; invalid transitions return 409 and reopening clears `resolved_at` | `backend/tests/features/reports/test_reports_api.py` |
| Backend admin | Admin messages, status updates, audit and notifications | Internal notes are audited but not public; public replies/status changes notify only the reporter; new reports notify every admin | `backend/tests/features/reports/test_reports_api.py` |
| Flutter reports | Profile and owner entry, empty/list/error/loading/retry | Both roles can open the report center; each async state renders and retry refetches | `mobile/test/features/reports/reports_flow_test.dart` |
| Flutter reports | New report, validation, category, counter, submit | Required fields validate inline; category, subject, description and length counter are usable; successful submission returns to the list | `mobile/test/features/reports/reports_flow_test.dart` |
| Flutter reports | Business and ticket problem shortcuts | Related business/ticket IDs are prefilled and submitted with the report | `mobile/test/features/reports/reports_flow_test.dart` |
| Flutter reports | Conversation, reply and closed state | Public messages render, internal notes are hidden, replies send for open reports and are unavailable after closure | `mobile/test/features/reports/reports_flow_test.dart` |
| Localization | Reports in English and Urdu | Report center strings are translated and Urdu layout uses RTL | `mobile/test/features/reports/reports_flow_test.dart` |
| Localization | ARB key and placeholder parity | English and Urdu files fail on missing/extra keys or placeholder differences | `mobile/test/core/l10n/arb_parity_test.dart` |
| Localization | Feature literal-string guard | A feature `Text` label cannot introduce fixed English copy outside ARB | `mobile/test/core/l10n/no_literal_text_test.dart` |
| Localization | Device language and persistence | First launch selects device EN/UR; later launches use local preference; authenticated sync uses the profile language | `mobile/lib/core/l10n/language_provider.dart` |
| Localization | Owner Urdu content | Business/service Urdu fields save and owner service display has current-language fallback | `mobile/test/features/business_profile/business_profile_test.dart` |
| RTL/accessibility | Key screens at Urdu and 200% text scale | Navigation/layout mirrors without overflow and semantics remain available | Existing ticket, reports, queue, and accessibility widget coverage; expanded follow-up pending |
| API errors | Stable error envelope | HTTP and validation failures return `code`, `detail`, and `params`; client maps known codes and falls back safely | `backend/tests/core/test_error_envelope.py` |
| Simple mode | Local persistence and plain ticket readout | Simple mode round-trips locally, uses >=56dp tokens, and replaces the dial with plain position/ETA text | `mobile/test/core/accessibility/simple_mode_test.dart` |
| Simple mode | Minimal visual regression | Light, dark, and minimal gallery goldens render; minimal golden refreshed after the 1.3x scale change | `mobile/test/features/dev_gallery/dev_gallery_golden_test.dart` |
| Voice | Duplicate suppression and instant silence | Repeated messages are ignored and stopping clears the TTS queue when voice is disabled | `mobile/lib/features/accessibility/application/accessibility_provider.dart`; focused ticket suite |
