# QueueLess – plan.md (living handover document)
Last updated: 2026-12-17, v1 reminder scheduling implemented.

## 1. Overview & goals
Virtual waiting room: customers join queues remotely, businesses run them from a phone. Working product, bilingual (English/Urdu), accessible, honest ETA range, real-time updates. Total cost: 0.

## 2. LOCKED stack (do not change without owner approval)
Flutter Mobile (Android first) + Flutter Web · FastAPI · PostgreSQL + SQLAlchemy + Alembic · WebSockets · Redis + Celery (v2) · FCM (v2) · Docker Compose (v2) · Git/GitHub.
v1 MVP intentionally WITHOUT Redis/Celery/Docker (owner decision D-018).
Dev environment: Windows 10, VS Code + AI agent, PostgreSQL + pgAdmin, personal Pixel 6 (APK install, no dev mode needed).

## 3. Roles
CUSTOMER, BUSINESS_OWNER, STAFF, ADMIN (seeded manually).

## 4. Implemented
- backend/app/core/config.py, database.py · models (users, businesses, services, queues, queue_sessions, tickets, queue_events, service_records) · enums
- Alembic migration 0001 `initial schema`
- GET /health
- Auth: registration/login, Argon2 password hashing, JWT bearer authentication, DB-backed roles, and current-user profile endpoints
- Businesses/services: owner-only creation and updates, public active-business search/detail, Haversine distance, service deactivation, and automatic CLOSED queue creation
- Queue engine: ticket state machine, row-locked queue/session mutations, ticket lifecycle, derived positions, queue dashboard, event/version tracking, and 50-way sequence allocation
- Real-time: JWT-authenticated `/ws/queues/{queue_id}`, public initial snapshots, versioned post-commit queue events, per-queue in-process rooms, and disconnect cleanup
- Prediction: pure EWMA/range helpers, recent service-record duration estimates, cold-start defaults, remaining-serving-time ETA, confidence, and nested ticket/dashboard response fields
- CORS: configurable exact origins plus numeric-port wildcards for local `localhost` and `127.0.0.1`
- Flutter foundation/auth: Dio client and bearer interceptor, native/web token storage, Riverpod auth and language providers, role-based GoRouter redirects, English/Urdu screens, RTL and bundled Noto Naskh Arabic
- Customer Flutter features: public business search/category filter/details/services/queue status, join flow, ticket history/details/ETA/position/cancel confirmation, and Discover/My tickets/Profile bottom navigation
- Business responses now include the existing queue ID so customers can call the queue join endpoint; no schema or migration change
- Owner Flutter features: business profile create/edit and service add/edit/deactivate; queue dashboard with status, active/next tickets, waiting list/count, queue controls, ticket actions, and walk-in dialog
- P9 Flutter real-time: authenticated queue WebSocket with capped exponential-backoff reconnect; queue-version deduplication; ticket/dashboard HTTP refetch on newer events and reconnect; connection indicator and localized reconnect banner
- WebSocket disposal is cancellation-safe while connecting or connected; focused regression tests added
- Added owner-only `GET /businesses/mine` and `GET /businesses/{business_id}/services/manage` so the app restores owned businesses and can retain deactivated services; no schema or migration change
- 131 backend tests passed on Windows against `queueless_test`; one existing Starlette/httpx deprecation warning remains
- 27 Flutter tests passed; `flutter analyze` reported no issues; Flutter web build succeeded with the configured API URL
- Flutter test fixes: corrected the auth test's fake-socket import and kept the reconnect-banner widget test independent of real-time scheduling; provider tests cover version deduplication and reconnect refetches
- P11 accessibility: account-synced text scale, high contrast, large buttons, optional once-on-called speech, and localized ticket/queue semantics; migration generated but not applied pending review
- P11 tests: full Flutter suite passed (35 tests), including Urdu RTL ticket/queue checks; English and Urdu ARB keys match (188 each); migration applied to development and `queueless_test`; full backend suite passed (133 tests)
- Functionalist Neumorphism design system: `core/theme/` (`tokens.dart`, `app_theme.dart`, `neumorphism.dart`, `motion.dart`, `theme_controller.dart`), Light/Dark/System/Minimal modes persisted in `shared_preferences`, bundled `Inter` + `JetBrainsMono` + `NotoNaskhArabic` fonts (`docs/licenses/`), 12 reusable widgets under `shared/widgets/`, debug-only `/dev/gallery`, and `docs/design-system.md`
- Design system verification: 56 Flutter tests passed (WCAG contrast ratios across all 3 modes, theme persistence, all 12 component widget tests, 3 gallery golden snapshots, plus all existing tests); `flutter analyze` clean (`No issues found!`); EN/UR ARB keys match (205 each)
- Backend `features/preferences` & `features/auth` updates: Alembic migration `bb3d9f9de579` (`user_preferences` table with CHECK constraints), `GET /users/me/preferences` (auto-creates defaults), `PUT /users/me/preferences`, `PATCH /users/me` length validation + forbidden privileged fields, and `POST /users/me/change-password` (Argon2 + registration password rules); `alembic check` clean; 149 backend tests passed against `queueless_test`
- Backend notifications/feedback/analytics: added localized-key notification inbox endpoints and recipient-only `/ws/notifications`, queue transaction hooks for join/position/your-turn/business cancel/expiry, completed-ticket customer feedback, and owner-only SQL analytics. Migrations `05a1477a7da2` and `1446fe3f6716` add the tables and safely rename `ticket_feedback` to `feedback`; current full backend result is 168 passed against PostgreSQL `queueless_test`.
- Backend admin data layer: user/business suspension metadata, business verification, reports/messages, append-only audit logs, and the interactive one-time ADMIN seeder; revision `9d24935df1bf` is applied, `alembic check` is clean, and the full backend suite reports 178 passed.
- Backend reports workflow: `/api/v1/reports` reporter create/list/detail/reply endpoints with hourly rate limit and related-ID validation; `/api/v1/admin/reports` filtering, detail, status/assignment updates, and messages; admin audit records and recipient-scoped persisted notifications. Existing report/admin tables were reused; no migration was needed.
- Flutter reports feature: English/Urdu report center and form, category/length validation and counter, reporter conversation/reply UI, profile and owner entry points, and business/ticket shortcuts with related IDs prefilled.
- Reports verification: full backend suite 192 passed against PostgreSQL `queueless_test`; `alembic check` reports no new operations; full Flutter suite 66 passed; `flutter analyze` clean; localization generation completed.
- Flutter UI screens rebuilt with Functionalist Neumorphism (`NeuAppBar`, `NeuTextField`, `NeuBottomNav`, `TicketPlate`, `PositionDial`, `NeuPill`, `NeuChip`, `NeuSearchField`, `NeuButton`, `StatusDot`): Login, Register, Discover (02, dynamic `BusinessCategory.values` chips), Business Detail, Ticket Detail (01, `LIVE` WebSocket badge, `1-HR ALERT ARMED`, `PEOPLE AHEAD`, `RANGE`, `Leave Queue` tray), My Tickets List, and Profile/Settings wired to U1 endpoints (`GET/PUT /users/me/preferences`, `PATCH /users/me`, `POST /users/me/change-password`) with instant theme/Minimal/text-scale/reduce-motion/Urdu-numerals application; 57 Flutter tests passed and `flutter analyze` clean
- Stage 1 follow-up: added reusable neumorphic icon, switch, slider, dropdown, dialog, snackbar/undo, offline banner, help sheet, progress indicator, skeleton, and list tile; aligned shared loading/empty/error states; added an app-bar accessibility shortcut and gallery examples
- Stage 1 follow-up validated: `flutter gen-l10n` completed, `flutter analyze` reported no issues, all 59 Flutter tests passed, including 14 focused design-system tests; refreshed Light/Dark/Minimal gallery goldens
- Localization follow-up: added ARB parity/placeholder and feature literal-string tests, device-language initialization with persisted EN/UR selection, stable `{code, detail, params}` backend error envelopes, nullable Urdu business/service fields, owner Urdu forms, localized display fallback, and the reviewed term glossary in `docs/glossary.md`. Migration `9325e654660a` was generated, shown, and applied.
- Accessibility follow-up: Simple mode now persists locally before login and syncs after login, is reachable from auth/customer/owner/admin entry points, offers first launch guidance, enforces 56dp targets and 1.3x minimum scale, replaces the ticket dial with plain position/ETA text, and stops/deduplicates TTS announcements. Minimal gallery goldens were refreshed.
- Phase 1 UI redesign checkpoint: selected `01_Ceramic_Jade` + `01_Ceramic_Jade_Playful`, wired the real runtime logo into shared/auth UI, reconciled Ceramic & Jade Light/Dark/Simple tokens, restored tracked test fonts required by golden loading, and verified 71 Flutter tests plus a successful web build. Details and unverified manual checks are in `docs/ui-redesign-progress.md`.
- Phase 2 UI redesign checkpoint: reused the Ceramic & Jade primitives for customer Discovery and Live Ticket, added localized result metadata/category semantics, real position/ETA presentation, preference-driven reminder visibility, and ETA guidance/help while preserving the existing WebSocket and ticket lifecycle behavior. Full Flutter verification reports 72 passed and the web build succeeds; details and manual-review limits are in `docs/ui-redesign-progress.md`.
- Phase 3 UI redesign checkpoint: restyled the live owner queue dashboard with shared Ceramic & Jade primitives, responsive 200% text reflow, state-driven real actions, and localized HCI guidance; merged selected Android launcher/splash and Web favicon/PWA branding into existing platform paths. Full Flutter verification reports 72 passed and Web build succeeds; Android debug packaging is blocked by missing NDK `28.2.13676358`. Details are in `docs/ui-redesign-progress.md` and `docs/heuristic-evaluation.md`.

## 5. In progress
Admin console foundation and v1 in-process reminder scheduling are implemented. Reminder jobs, schedule versions, preference validation, queue rescheduling, SKIP LOCKED worker retries, Flutter settings, and ticket reminder state are present. Admin report inbox/detail, announcements, notification bell data, focused Flutter reminder tests, and manual visual comparison remain.

## 6. Not implemented
Flutter notification bell/inbox/toast/voice, feedback sheet, analytics cards/charts and their widget tests; manual Android/browser review, deployment, and v2 Redis/Celery/Docker/FCM.

## 7. Known bugs / issues
No known functional bugs. The existing Starlette/httpx TestClient deprecation warning remains. `flutter analyze` reports no issues (`No issues found!`).

## 8. Key decisions
See docs/decisions.md (D-001…D-021). Approved: walk-in tickets, queue_sessions, bilingual UI, phased Redis/Celery/Docker.

## 9. Dependencies
Pinned in backend/requirements.txt (fastapi 0.165.2, anyio 4.16.0, SQLAlchemy 2.1.10, psycopg 3.3.9, alembic 1.20.1, …). Prediction alpha is `EWMA_ALPHA` (default 0.3). Auth libs (PyJWT, pwdlib[argon2]) added in Phase 3. Flutter uses go_router 18.1.5, flutter_riverpod 3.5.0, dio 5.11.1, flutter_secure_storage 11.2.0, shared_preferences 2.5.6, web_socket_channel 3.0.3, intl 0.20.3, and flutter_tts 4.2.5, resolved with Flutter 3.47.4 / Dart 3.13.3.

## 10. Environment
backend/.env (never committed): DATABASE_URL, JWT_SECRET, ENV, CORS_ORIGINS. Test DB: TEST_DATABASE_URL (db name must end `_test`).

## 11. How to run
docs/dev-guide.md Part 1–4.

## 12. Current phase
Phase 3 Ceramic & Jade owner/platform HCI checkpoint is complete. The focused owner/customer/auth/theme/shared suite reports 51 passed; the full Flutter suite reports 72 passed; the Web build completed; and Android debug packaging is blocked because the configured NDK `28.2.13676358` is unavailable. `flutter analyze` reports no errors but exits with 40 existing warnings/info. See `docs/ui-redesign-progress.md` for exact evidence and manual-review limits.

## 13. EXACT NEXT TASK
1. Owner reviews and stages the Phase 3 diff, installs NDK `28.2.13676358` if Android verification is required, then creates the checkpoint commit.
2. After that checkpoint, owner decides the next product phase; do not begin it automatically.

## 14. Notes
- UTC in DB; UI shows Asia/Karachi.
- Position derived, never stored. Sequence number allocated under `SELECT … FOR UPDATE` on the queue row.
- No hardcoded UI strings in Flutter (EN/UR via gen-l10n).
- Accessibility text, contrast, controls, and announcements are account preferences applied centrally through the design system.
- New session: read this file, inspect repo, `git status`, compare, continue from item 13.

## 15. Open questions
1. Confirm solo + deadline Mon 14 Dec.
2. What was the rest of "yess but I want…" (walk-in/sessions)? Resolved by explanation in chat? Owner to confirm.
