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
