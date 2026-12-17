# QueueLess HCI heuristic evaluation

Phase 3 design review for the selected `01_Ceramic_Jade` UI and
`01_Ceramic_Jade_Playful` brand package. This is a source and widget review,
not a participant usability study. No WCAG conformance, SUS score, or user
research result is claimed.

| Heuristic | Issue observed in source | Change/evidence | Severity | Remaining risk |
|---|---|---|---:|---|
| Visibility of system status | Owner queue state and live connection were visually separated from the main queue content. | Branded header status surface, `QueueConnectionIndicator`, live queue provider, and state-specific counter display. Covered by `queue_management_test.dart`. | 2 | Running-app visual comparison remains unverified. |
| Match between system and real world | The previous owner screen used generic cards and did not present the counter metaphor from the reference. | Counter heading, current ticket bezel, next customer, waiting/active counts, and plain action labels. | 2 | Counter identifier is unavailable from the current API and is not invented. |
| User control and freedom | Destructive close/complete/no-show actions require confirmation; queue actions remain state-driven. | Existing confirmation dialogs preserved and branded action controls added. Covered by close, action-state, and walk-in tests. | 1 | Dialog focus restoration was not manually verified in a browser. |
| Consistency and standards | Owner queue used Material `Card`/`FilledButton` while the rest of the app used shared neumorphic primitives. | Reused `NeuSurface`, `NeuButton`, `StatusDot`, `NeuAppBar`, and existing tokens. | 2 | Business profile still has some legacy Material controls and is listed as follow-up. |
| Error prevention | Call-next could be disabled without explaining why. | Added localized disabled reason when a current ticket blocks Call next; preserved backend state guards. | 1 | Error copy and API failure snackbar need manual device/browser review. |
| Recognition rather than recall | Current and next tickets were shown as generic list summaries. | Monospaced ticket number, current status, next-in-line card, and action icons with labels. | 1 | Service names remain dependent on the existing dashboard payload. |
| Flexibility and efficiency | Two-column action layout became cramped at large text. | One-column action reflow at narrow widths or text scale above 1.3; 200% test passes without overflow. | 1 | Wide web layout needs a real browser screenshot review. |
| Aesthetic and minimalist design | Owner screen did not match the selected Ceramic & Jade reference surfaces. | Ceramic/Jade surface hierarchy, amber completion CTA, inset counter display, branded header, and flat Simple-mode behavior. | 2 | Manual screenshot comparison was not performed. |
| Help users recover from errors | Existing loading/error/retry paths were present but not visually aligned with the new owner hierarchy. | Existing shared loading/error states retained; no backend behavior changed. | 2 | Offline and API-error running-app review is unverified in this phase. |
| Help and documentation | Queue actions had labels but no contextual explanation for the blocked next action. | Localized disabled reason and existing confirmation consequences retained. | 1 | Participant comprehension was not measured. |

## Evidence

- Reference images inspected: `05_owner.png` in Light, Dark, and Simple modes,
  plus the Ceramic & Jade playful brand board.
- `mobile/test/features/queue_management/queue_management_test.dart`: owner
  state transitions, confirmation, walk-in validation, RTL, reconnection, and
  200% text-scale coverage.
- `mobile/test/features/business_profile/business_profile_test.dart` and
  shared theme/widget tests remain regression gates.

## Unverified items

- No physical Android device or live Chrome screenshot comparison was run.
- No participant usability study was conducted.
- iOS platform assets were intentionally not merged because this repository's
  active targets are Android and Web.
