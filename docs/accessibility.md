# Accessibility support and evidence

QueueLess provides a persisted **Simple mode** and independent accessibility controls. This document records the implemented behavior and the tests that currently prove it. It does **not** claim WCAG conformance.

## Supported behavior

- Simple mode can be opened from the shared app bar on customer, auth, and ticket screens, from the owner shell, and from the admin shell. Login and register provide a first-launch offer. The setting is stored locally before login and is sent through the existing preferences API after authentication.
- Simple mode uses flat surfaces, solid `1.5px` borders, no neumorphic shadows/glow, no motion through `NeuMotion`, a high-contrast palette, `56dp` minimum targets, and a minimum text scale of `1.3×`.
- Ticket position/ETA uses a plain text presentation in Simple mode instead of the rotary dial. The position and ETA remain available in semantics.
- Text size, high contrast, large buttons, reduce motion, voice, voice frequency, reminders, theme, language, and numerals remain separate preferences.
- Shared controls expose semantics labels and actions. Existing ticket/queue widgets provide semantic summaries and the app uses localized SnackBars for errors.

## Evidence run for this change

- `test/core/accessibility/simple_mode_test.dart`: local preference round-trip and plain ticket presentation — **2 tests passed**.
- `test/core/theme/contrast_test.dart`: light, dark, and minimal token pairs — **3 tests passed**.
- `test/features/accessibility/accessibility_settings_test.dart`: semantic settings controls and Urdu RTL rendering — **2 tests passed**.
- Full Flutter suite after this change: **71 tests passed**.
- `flutter analyze`: exits without errors; it reports 39 existing gallery nullability warnings and one existing profile curly-braces info.

## Not verified here

- Full keyboard traversal, visible focus-ring screenshots, Escape handling for every dialog, and screen-reader behavior on physical Android/iOS devices.
- Every individual customer, owner, admin, and auth screen at `200%` text scale.
- Ticket, discovery, and owner-deck Simple-mode goldens.
- Voice frequency behavior and duplicate suppression on a real TTS engine.
- A WCAG audit or certification.
