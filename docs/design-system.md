# QueueLess Design System — Functionalist Neumorphism

The source-of-truth reference is `docs/design/queueless_design_1.jpeg`. Tokens,
geometry, and component anatomy follow the attached Functionalist Neumorphism
concept, with contrast adjusted to preserve WCAG AA readability.

## Phase 1 identity: Ceramic & Jade

Phase 1 selects **01_Ceramic_Jade** with **01_Ceramic_Jade_Playful**. The
reference board and auth screens are under `docs/design/branding/01_Ceramic_Jade_Playful/`
and `docs/design/QueueLess_UI_Kit/QueueLess_UI_Kit/`. The runtime uses only the
selected PNG logo variants in `mobile/assets/queueless/logos/`; the source kit
remains read-only. The canonical Ceramic & Jade token reconciliation is now in
`mobile/lib/core/theme/tokens.dart`, while the existing shared widget names and
preference controllers remain unchanged.

## 1. Design Philosophy
Functionalist Neumorphism pairs physical, tactile hardware metaphors (extruded plates, recessed wells, 4-screw ticket cards, 60-tick rotary dials, and amber-on-dark LED displays) with strict accessibility guarantees:
- **Zero decorative ambiguity:** Raised surfaces indicate affordance/containers; inset wells indicate active selection, inputs, and readouts.
- **Instant theme switching:** Light, Dark, and System modes toggle cleanly via `ThemeSwitch` and persist locally in `SharedPreferences`.
- **Minimal mode (High-Contrast Accessibility):** Replaces all soft shadows, gradients, and LED glow with flat high-contrast surfaces and `1.5px` solid borders, enforces `>= 1.15×` text scaling, `56dp` minimum touch targets, and disables animations.

---

## 2. Design Tokens (`lib/core/theme/tokens.dart`)

### Color Tokens & Verified WCAG Contrast
Light-mode semantic accents (`accent`, `success`, `warning`, `danger`, `cta`) are tuned slightly darker than raw starting hues so **every** foreground/background pair clears `>= 4.5:1` on both `canvas` (`#EFECE6`) and `surfaceInset` (`#E5E1D9`).

| Token | Light | Dark | Minimal | Usage |
|---|---|---|---|---|
| `canvas` | `#EFECE6` | `#1D2128` | `#FFFFFF` | App scaffold & raised base |
| `surfaceRaised` | `#EFECE6` | `#1D2128` | `#FFFFFF` | Raised card/button fill |
| `surfaceInset` | `#E5E1D9` | `#171A20` | `#F3F4F6` | Inset pill, search well, dial center |
| `highlight` | `#FFFFFF` | `#2A303A` | `#FFFFFF` | Top-left light shadow (`-6,-6 blur 14`) |
| `lowlight` | `#CBC5BA` | `#14171C` | `#FFFFFF` | Bottom-right dark shadow (`6,6 blur 14`) |
| `border` | `#D6D0C5` (0px) | `#2D333E` (0px) | `#111827` (`1.5px`) | Solid structural border in Minimal |
| `text` | `#1F2328` | `#E8ECF1` | `#000000` | Primary body & headings |
| `muted` | `#5A6068` | `#A3ACB8` | `#374151` | Secondary labels & metadata |
| `accent` | `#076D60` (Teal) | `#34D399` (Mint) | `#065F54` | Primary brand actions & active states |
| `onAccent` | `#FFFFFF` | `#0B1F17` | `#FFFFFF` | Text/icons on primary buttons |
| `cta` | `#AD3607` (Orange) | `#FB923C` (Orange) | `#9A2E04` | High-priority CTA (e.g. Call next) |
| `onCta` | `#FFFFFF` | `#14171C` | `#FFFFFF` | Text/icons on CTA buttons |
| `success` | `#0E6F31` | `#4ADE80` | `#0A5C28` | Open queue / online status |
| `warning` | `#9A4707` | `#FBBF24` | `#7C3804` | Paused queue / caution |
| `danger` | `#B91C1C` | `#F87171` | `#991B1B` | Destructive actions & closed/error |
| `onDanger` | `#FFFFFF` | `#14171C` | `#FFFFFF` | Text/icons on danger buttons |
| `ledBg` | `#1A120A` | `#1A120A` | `#000000` | Recessed LED display background |
| `ledAmber` | `#FBBF24` | `#FBBF24` | `#FFD147` | Active LED digits & indicator |
| `ledMuted` | `#F59E0B` | `#F59E0B` | `#FBBF24` | LED labels & secondary metadata |

### Ceramic & Jade token reconciliation

The runtime source of truth is `mobile/lib/core/theme/tokens.dart`: Light uses
`#E9E8E1` canvas, `#ECEBE5` raised surfaces, `#E4E3DB` inset surfaces, and
`#06695F` jade; Dark uses `#22282B`, `#282F32`, `#202628`, and `#72D5BD`;
Simple uses white surfaces, `#555555` borders, `#101010` text, and `#075D53`
accent. Simple mode uses `1.5px` borders, `56dp` targets, `1.3x` minimum text
scale, and no shadows, gradients, glow, or looping motion.

### Geometry, Spacing & Targets
- **4-pt Spacing Grid (`NeuSpacing`):** `4, 8, 12, 16, 20, 24, 32, 40, 48, 56`
- **Corner Radii (`NeuRadii`):** `card = 20`, `button = 16`, `control = 12`, `pill = 999`
- **Minimum Touch Targets (`NeuTouchTargets`):** `48dp` (Light/Dark), `56dp` (Minimal)
- **Surfaces (`lib/core/theme/neumorphism.dart`):**
  - **Raised:** Dual `BoxShadow`: `(6, 6) blur 14` (`lowlight`) + `(-6, -6) blur 14` (`highlight`).
  - **Inset:** Custom clipped `NeuInsetPainter` (`CustomPainter` with blurred inner strokes, no external neumorphism package required).
  - **Minimal:** Flat fill + `1.5px` solid `border`, zero shadows/glow.

### Bundled Typography & Licenses
All fonts are bundled locally in `mobile/assets/fonts/` (no runtime font downloads). License files are stored in `docs/licenses/`:
- **`Inter`** (`Regular`, `Medium`, `SemiBold`, `Bold`): Primary Latin UI font (`docs/licenses/Inter-OFL.txt`).
- **`JetBrainsMono`** (`Regular`, `Medium`, `Bold`): Monospace font for ticket numbers, dial readouts, and `LedDisplay` (`docs/licenses/JetBrainsMono-OFL.txt`).
- **`NotoNaskhArabic`** (`Regular`): Default Urdu UI font and universal fallback (`docs/licenses/NotoNaskhArabic-OFL.txt`).

---

## 3. Components (`mobile/lib/shared/widgets/`)

1. **`NeuSurface`** (`neu_surface.dart`) — Base container supporting `raised`, `inset`, and `flat` variants.
   ```dart
   NeuSurface(variant: NeuSurfaceVariant.raised, padding: EdgeInsets.all(16), child: ...)
   ```
2. **`NeuButton`** (`neu_button.dart`) — Action button (`primary`, `secondary`, `danger`, `cta`) with loading spinner, disabled state, press feedback, and `48dp`/`56dp` height.
   ```dart
   NeuButton(label: strings.joinQueue, variant: NeuButtonVariant.primary, onPressed: ...)
   ```
3. **`NeuPill`** (`neu_pill.dart`) — Inset pill badge (`radius: 999`) for status/ETA metadata.
   ```dart
   NeuPill(label: strings.queueOpen, leading: StatusDot(tone: StatusDotTone.success))
   ```
4. **`NeuChip`** (`neu_chip.dart`) — Selectable filter chip; unselected is raised, selected depresses into an inset well.
   ```dart
   NeuChip(label: strings.categoryBarber, selected: isSelected, onSelected: ...)
   ```
5. **`NeuSearchField`** (`neu_search_field.dart`) — Inset search input with leading search icon and accessible clear button.
   ```dart
   NeuSearchField(hintText: strings.searchBusinesses, onChanged: ...)
   ```
6. **`ThemeSwitch`** (`theme_switch.dart`) — Sun/moon pill toggle for Light/Dark switching.
   ```dart
   ThemeSwitch(isDark: isDark, onChanged: (dark) => ...)
   ```
7. **`LanguageChip`** (`language_chip.dart`) — Bilingual `"EN / اردو"` toggle pill highlighting the active locale.
   ```dart
   LanguageChip(currentLanguageCode: 'en', onPressed: ...)
   ```
8. **`StatusDot`** (`status_dot.dart`) — Semantic dot (`success`, `warning`, `danger`, `accent`, `muted`) with soft halo in Light/Dark and solid `1.5px` border in Minimal.
9. **`TicketPlate`** (`ticket_plate.dart`) — Raised 4-screw industrial plate displaying small-caps business name and `JetBrainsMono` `TICKET #NN`.
10. **`PositionDial`** (`position_dial.dart`) — 60-tick rotary dial with progress arc and inset center well (`POSITION`, big monospace number, `ETA`).
11. **`LedDisplay`** (`led_display.dart`) — Recessed `#1A120A` panel with amber `#FBBF24` monospace `NOW SERVING`, large ticket number, `NEXT`, and details.
12. **`NeuBottomNav`** (`neu_bottom_nav.dart`) — 3-item bottom navigation bar; active destination renders a filled icon and bold label inside an inset pill.
13. **`NeuAppBar`** (`neu_app_bar.dart`) — Persistent top bar with `LanguageChip`, `ThemeSwitch`, and an optional accessibility shortcut.
14. **`NeuTextField`** (`neu_text_field.dart`) — Recessed inset `TextFormField` wrapper with accessible label, validation error text, and `readOnly` support.
15. **`NeuIconButton`** (`neu_icon_button.dart`) — Raised/inset icon action with a minimum target and explicit button semantics.
16. **`NeuSwitch`** (`neu_switch.dart`) — Labeled, themed on/off control.
17. **`NeuSlider`** (`neu_slider.dart`) — Accessible, bounded numeric control with caller-provided value wording.
18. **`NeuDropdown<T>`** (`neu_dropdown.dart`) — Inset typed dropdown field with validation.
19. **`NeuDialog`** (`neu_dialog.dart`) — Shared raised dialog presenter with caller-owned actions.
20. **`NeuSnackbar`** (`neu_snackbar.dart`) — Themed status message with optional Undo/action callback.
21. **`OfflineBanner`** (`offline_banner.dart`) — Live-region connectivity message with an optional retry action.
22. **`HelpSheet`** (`help_sheet.dart`) — Accessible explanatory bottom sheet.
23. **`StepIndicator`** (`step_indicator.dart`) — Progress meter with a text label and numeric semantics value.
24. **`SkeletonLoader`** (`skeleton_loader.dart`) — Static inset loading placeholder that avoids shimmer.
25. **`NeuListTile`** (`neu_list_tile.dart`) — Raised semantic list item with optional leading/trailing content.
26. **`LoadingState`, `EmptyState`, `ErrorState`** (`loading_state.dart`, `empty_state.dart`, `error_state.dart`) — Shared localized states using the same surface/button system.

---

## 4. Mode Visual Notes & Dev Gallery (`/dev/gallery`)
Inspect the shared controls in Light, Dark, and Minimal modes on the debug-only
`/dev/gallery` route (`DevGalleryScreen`), and compare with golden snapshots
under `mobile/test/features/dev_gallery/goldens/`. The gallery snapshots were
regenerated after the shared-control additions; all three golden tests pass.
This confirms widget rendering and layout snapshots, not browser performance
measurements or a manual comparison against the full reference image.
- **Light (`dev_gallery_light.png`):** Warm stone canvas `#EFECE6`, crisp white top-left highlights, soft `#CBC5BA` drop shadows, deep `#076D60` teal primary controls, recessed `#1A120A` LED display.
- **Dark (`dev_gallery_dark.png`):** Cool slate `#1D2128` canvas, subtle `#2A303A` top-left rim highlights, `#14171C` lowlights, `#34D399` mint accent, `#FB923C` CTA orange, amber LED glow.
- **Minimal (`dev_gallery_minimal.png`):** Pure `#FFFFFF` surfaces, `#F3F4F6` inset wells, `#111827` `1.5px` solid borders, zero shadows/gradients/glow, `>= 1.15×` text scale, `56dp` interactive targets.

---

## 5. Motion & Accessibility Rules
- **Motion (`lib/core/theme/motion.dart`):**
  - Press feedback: `120ms`, `Curves.easeOutCubic`
  - Theme switch: `200ms`, `Curves.easeOutCubic`
  - Dial progress: `350ms`, `Curves.easeOutCubic`
  - **Reduced motion / Minimal:** All durations collapse to `Duration.zero` when `tokens.isMinimal` or `MediaQuery.disableAnimationsOf(context)` is true.
- **Accessibility & Bilingual RTL:**
  - All foreground/background pairs pass `>= 4.5:1` contrast (`>= 3.0:1` for UI shape borders in Minimal), enforced by `test/core/theme/contrast_test.dart`.
  - Every widget exposes explicit `Semantics` labels, `button`/`selected`/`toggled`/`textField` traits, and blocks callbacks when disabled.
  - RTL layouts use `EdgeInsetsDirectional` and `AlignmentDirectional`, while keeping `"EN / اردو"` visually consistent and switching `NotoNaskhArabic` automatically for `ur`.
