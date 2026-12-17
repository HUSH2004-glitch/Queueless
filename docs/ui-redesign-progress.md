# QueueLess UI redesign progress

## Phase 1 checkpoint — PASS

**Selected pair:** `01_Ceramic_Jade` UI direction + `01_Ceramic_Jade_Playful` branding package.

### Scope completed

- Audited the existing Flutter app, routes, auth providers, localization, theme controller, shared widgets, and tests before editing.
- Wired the selected Ceramic & Jade PNG logo variants into the shared `NeuAppBar` and both authentication screens.
- Added the compact logo ornament to Login and Register without changing form fields, API calls, token storage, role restrictions, or navigation.
- Added only the required runtime logo files under `mobile/assets/queueless/logos/` and declared them in `mobile/pubspec.yaml`.
- Reconciled the shared theme tokens with the Ceramic & Jade palette for Light, Dark, and Simple modes. Simple remains flat, bordered, 56dp-targeted, 1.3x-minimum-scale, and motion-free.
- Restored the existing tracked Inter Medium/SemiBold and JetBrains Mono files required by the golden-test font loader; no new dependency was added.
- Refreshed the three dev-gallery goldens from the actual rendered widgets after the intentional palette change.
- Added the Phase 1 identity/runtime-asset note to `docs/design-system.md`.

### References inspected

- `docs/design/prompts/00_START_HERE.md`
- `docs/design/prompts/01_Phase1_Branding_Design_System_Auth.md`
- `docs/design/branding/01_Ceramic_Jade_Playful/Brand_Board.png`
- `docs/design/QueueLess_UI_Kit/QueueLess_UI_Kit/01_Ceramic_Jade_light_overview.jpg`
- `docs/design/QueueLess_UI_Kit/QueueLess_UI_Kit/screens/01_Ceramic_Jade/{light,dark,simple}/{01_login,02_register}.png`

### Verification

| Command | Result |
|---|---|
| `dart format` on touched Dart files | PASS — 5 files checked |
| `flutter pub get` | PASS |
| Focused auth/theme/shared-widget tests | PASS — 23 tests |
| `flutter test` | PASS — 71 tests |
| `flutter test test/features/dev_gallery/dev_gallery_golden_test.dart --update-goldens` | PASS — 4 tests; goldens refreshed from widgets |
| `flutter analyze` | No errors; exit 1 because 40 existing warnings/info remain in dev gallery/profile files |
| `flutter build web --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1` | PASS — web build completed; Flutter reported 3 third-party `flutter_tts` Wasm dry-run findings |

### Visual review and remaining risks

The supplied brand board and all six Phase 1 auth references were visually inspected. The implementation follows the logo, jade/ceramic palette, tactile surfaces, auth hierarchy, and Simple-mode flattening. A manual running-app screenshot comparison on a physical Android device and browser was **not** performed in this checkpoint; the web build and widget goldens are not a substitute for that review. Analyzer warnings and the third-party Wasm dry-run findings remain outside this Phase 1 scope.

No Phase 2 or Phase 3 work was started.

### Exact next task

Owner reviews the Phase 1 diff and stages/commits approved files. After that checkpoint, start Phase 2 using the matching Ceramic & Jade references for Discover and Live Ticket.

Suggested commit: `feat(ui): integrate QueueLess branding and auth design foundation`

## Phase 2 checkpoint — PASS

**Selected pair:** `01_Ceramic_Jade` UI direction + `01_Ceramic_Jade_Playful` branding package.

### Scope completed

- Audited the existing customer discovery, business detail, ticket detail/history, customer shell, repository, provider, localization, and WebSocket paths before editing.
- Reused the existing `NeuAppBar`, `NeuSearchField`, `NeuChip`, `NeuSurface`, `NeuButton`, `NeuPill`, `StatusDot`, `TicketPlate`, `PositionDial`, `QueueConnectionIndicator`, `NeuIconButton`, and `HelpSheet` primitives.
- Refined Discovery with the Ceramic & Jade hierarchy: localized explanatory copy, live search filtering, result count, near-you metadata when distance is available, category icon tiles with semantics, explicit status rows, and localized actions.
- Refined Live Ticket with the branded 242dp position dial, real ticket position/ahead/ETA data only, conditional reminder-armed row based on actual preferences, localized ETA guidance, and a help affordance using the shared help sheet.
- Preserved the existing customer WebSocket/reconnect invalidation flow and terminal-ticket cancellation rules. No backend schema, endpoint, or migration was added because the current ticket API does not provide business/service names; no data was invented for the design labels.
- Added the Phase 2 discovery metadata/category semantics test and expanded the shared customer test fixture for distance metadata.

### References inspected

- `docs/design/prompts/00_START_HERE.md`
- `docs/design/prompts/02_Phase2_Customer_Discovery_Ticket.md`
- `docs/design/branding/01_Ceramic_Jade_Playful/Brand_Board.png`
- `docs/design/QueueLess_UI_Kit/QueueLess_UI_Kit/screens/01_Ceramic_Jade/{light,dark,simple}/{03_discover,04_ticket}.png`

### Verification

| Command | Result |
|---|---|
| `dart format` on touched Dart files | PASS |
| `flutter test test/features/discovery test/features/ticket` | PASS — 15 tests |
| `flutter test test/features/auth test/core/l10n test/core/theme test/shared/widgets` | PASS — 25 tests |
| `flutter test` | PASS — 72 tests |
| `flutter analyze` | No errors; exit 1 because 40 existing warnings/info remain in dev gallery/profile files |
| `flutter build web --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1` | PASS — web build completed; Flutter reported 3 third-party `flutter_tts` Wasm dry-run findings |

### Visual review and remaining risks

The supplied Ceramic & Jade brand board and Phase 2 Discover/Ticket references were visually inspected. The implementation follows the reference hierarchy while preserving the repository's existing shared component system. A manual running-app screenshot comparison on a physical Android device and browser was **not** performed; widget tests and the successful web build are not substitutes for that review. The reminder row remains preference-driven, and the existing ticket API does not expose business/service names for a richer TicketPlate label.

No Phase 3 work was started.

### Exact next task

Owner reviews the Phase 2 diff and stages/commits approved files. After that checkpoint, start Phase 3 only: owner/platform surfaces using the matching Ceramic & Jade references.

Suggested commit: `feat(ui): redesign discovery and live customer ticket`

## Phase 3 checkpoint — PASS with Android packaging blocked by environment

**Selected pair:** `01_Ceramic_Jade` UI direction + `01_Ceramic_Jade_Playful` branding package.

### Scope completed

- Inspected the owner queue data model, provider, WebSocket invalidation path, role shell, business/service routes, platform files, and existing owner tests before editing.
- Restyled the owner queue dashboard with shared Ceramic & Jade primitives: branded counter header, state dot/status surface, recessed current-ticket display, real waiting/active counts, next-in-line card, icon-and-label action controls, amber Complete CTA, useful empty state, and localized disabled Call-next reason.
- Preserved all existing queue mutations, confirmation dialogs, walk-in validation, backend authorization, reconnect behavior, business tab, help/reports route, accessibility settings, language switching, and sign-out. No backend, schema, endpoint, or migration changes were made.
- Added responsive one-column action reflow for narrow screens and large text; the owner 200% text test remains overflow-free.
- Added Ceramic & Jade Android launcher/adaptive resources and light/dark native splash backgrounds using the existing Flutter Android resource structure. Unused notification status-icon assets were not wired into runtime behavior.
- Merged selected Ceramic & Jade Web favicon, Apple touch icon, PWA icon set, Safari mask icon, title, description, theme color, and manifest metadata without replacing Flutter bootstrap/base-href behavior.
- Added the evidence-based heuristic review in `docs/heuristic-evaluation.md`.

### References inspected

- `docs/design/prompts/00_START_HERE.md`
- `docs/design/prompts/03_Phase3_Owner_Platform_HCI_Verification.md`
- `docs/design/branding/01_Ceramic_Jade_Playful/Brand_Board.png`
- `docs/design/QueueLess_UI_Kit/QueueLess_UI_Kit/screens/01_Ceramic_Jade/{light,dark,simple}/05_owner.png`
- `docs/design/branding/01_Ceramic_Jade_Playful/platform/android/res/`
- `docs/design/branding/01_Ceramic_Jade_Playful/splash/`
- `docs/design/branding/01_Ceramic_Jade_Playful/web/`

### Verification

| Command | Result |
|---|---|
| `dart format` on touched Dart files | PASS |
| Focused owner/customer/auth/theme/shared suite | PASS — 51 tests |
| `flutter test` | PASS — 72 tests |
| `flutter build web --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1` | PASS — web build completed in 108.9s; 3 third-party `flutter_tts` Wasm dry-run findings remain |
| `flutter analyze` | No errors; exit 1 with 40 existing warnings/info after the Phase 3 unused-variable fix |
| `flutter build apk --debug` | NOT RUN to completion — Gradle failed after 534.5s because Android SDK could not install NDK `28.2.13676358` (`Package ndk not found`) |
| `git diff --check` | PASS |

### Visual review and remaining risks

The brand board and all three owner reference images were visually inspected before implementation. Source-level styling follows the selected Ceramic & Jade hierarchy and platform assets are wired to the existing Android/Web paths. A running Android device, Chrome screenshot comparison, launcher crop, and native splash visual check were **not performed**. The Android build blocker is environment/toolchain-related and should be resolved by installing the configured NDK before device verification. Business profile still contains some legacy Material controls and remains a follow-up outside this Phase 3 owner queue target. No participant usability study or accessibility conformance claim is made.

No Phase 4 work was started.

### Exact next task

Owner reviews the Phase 3 diff, installs Android NDK `28.2.13676358` if device verification is required, stages and commits approved files, then decides the next product phase.

Suggested commit: `feat(ui): complete owner dashboard and QueueLess platform branding`
