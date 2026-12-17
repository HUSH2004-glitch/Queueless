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

Status: pending the Flutter implementation phase.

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
