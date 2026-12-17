# Localization audit

Audit date: 2026-12-17.

## Mobile

All user-facing copy in the feature screens is now sourced from `app_en.arb` / `app_ur.arb`. The static guard in `mobile/test/core/l10n/no_literal_text_test.dart` scans `mobile/lib/features` for literal `Text` labels. Dynamic values (names, server content, numbers) remain data and are not translated as labels.

The audit found fixed labels in the admin shell and design gallery, plus owner business/service form labels. They were moved to ARB keys. Language initialization now uses a persisted choice, otherwise the device `en`/`ur` language, and the existing profile sync after login.

## Backend

FastAPI errors previously exposed English `detail` sentences from authentication, businesses, queues, reports, admin, analytics, feedback, notifications, and dependencies. The centralized exception handlers now return `{code, detail, params}`; `detail` is the stable code and the app maps the code to localized copy with a generic fallback. Validation errors use `VALIDATION_ERROR` and include field names in `params.fields`.

## Remaining content boundary

User-entered names/descriptions are not machine translated. Businesses and services now carry nullable Urdu fields; the client selects the current language with fallback. Notifications use localization keys, and category/ticket/report status labels are ARB-backed.
