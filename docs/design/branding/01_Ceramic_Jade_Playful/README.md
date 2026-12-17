# QueueLess — Ceramic & Jade brand package

**Direction:** Playful · tactile · welcoming. Built as a coherent asset family for the existing QueueLess Flutter application (Android + web, with iOS assets provided for future use), aligned with the corresponding UI direction in the previous design kit. The rounded queue loop or geometric ticket monogram expresses the virtual waiting-line concept. The tagline is an optional proposed marketing line: “Skip the wait. Keep your place.” It is not a guarantee of zero waiting.

## Where to start
Open Brand_Board.png to compare the logos, colors, launcher family and illustrations. Select **one** direction for the app and use its matching color tokens, rather than mixing Jade and Cobalt randomly.

### What is included
| Folder | Purpose |
|---|---|
| logos | Transparent horizontal, stacked, wordmark, symbol and in-app badge; on-light, on-dark and monochrome variants (SVG, PNG, WebP, selected PDF/EPS) |
| app_icons | Square launcher master and alternate variants, maskable master, general PNG icon sizes, adaptive and notification source layers |
| platform/android/res | Legacy launcher images, density-specific adaptive layers and white-alpha notification icon; v26/v33 resource XML |
| platform/ios/AppIcon.appiconset | Conventional phone, tablet and 1024 marketing app icons and Contents.json |
| web | SVG/ICO and PNG favicons, Apple touch icon, ordinary and maskable PWA icons, example head and manifest |
| splash | Transparent logos, Android 12 safe-area artwork, reference portrait compositions |
| illustrations | 12 original interface illustrations in light and dark, SVG, transparent PNG and lossless WebP |
| ui_icons | 44 original 24x24 line icons in five colour variants; light/dark raster fallback; status and verification symbols |
| avatars | Neutral customer, business and administrator placeholders (not actual user photos) |
| backgrounds | Quiet reusable patterns and backgrounds; SVG, PNG, WebP and JPG |
| motion | Static waiting-dot symbol, Lottie JSON example, animated GIF/WebP/APNG |
| marketing | Open Graph 1200×630, Play feature 1024×500 and 1920×1080 presentation banner artwork in light/dark |
| fonts | Bundled Inter Regular/Bold and Noto Naskh Arabic Regular/Bold with supplied licenses |
| flutter | Example asset declaration and optional native splash / launcher generator config |
| brand_tokens.json | Intentional design palette and typography |
| Asset_Index.csv | Inventory, dimensions and format of deliverables |

## Integration (do not replace or reinitialize the Flutter project)
1. Commit existing work. Extract ONE chosen kit. In the existing repository, copy only relevant runtime files/folders into mobile/assets/queueless/ (preserve hierarchy). Prefer SVG for scalable logo and simple line icons, PNG/WebP for illustrations and fallback. Use a compatible existing SVG renderer; if it is not available, use PNG without adding dependencies solely for decoration. Keep EPS/PDF/marketing masters and complete originals outside the packaged runtime to avoid inflating app size.
2. Merge the example YAML into the existing pubspec asset/font declarations; do not overwrite existing sections. Register only what the app actually loads. Use app-specific paths and do not hardcode a second design system. Apply the existing localization and theme controllers. Prefer static or no illustration in Simple mode.
3. App bar/header: choose logos/on_light/horizontal.svg or on_dark/horizontal.svg, use the corresponding raster if needed; display the symbol alone when space is narrow. The horizontal artwork has internal clear space; avoid squeezing it or cropping. Use symbol/notification assets at small sizes, never the wordmark inside a favicon.
4. Launcher: either use the provided resources where they match your project, or use the sample generator config after checking actual package availability/version. Never blindly overwrite app-specific resource names. For Android copy/merge platform/android/res into mobile/android/app/src/main/res and verify manifest icon resource references. API 26 adaptive and API 33 monochrome examples are included. The notification small icon is a white alpha mask; use it only for notification status UI, not the full-color launcher. Android 12 splash artwork is prepared within the central safe area; real OEM/device rendering needs review.
5. Web: merge provided favicon files, icons and example manifest/head into mobile/web while preserving base href, bootstrap, current start_url and deployment settings. Use existing icon references if named differently. Maskable icons include safe padding. Do not replace Flutter bootstrapping code.
6. iOS: the optional AppIcon.appiconset provides opaque RGB PNG images with the conventional Contents.json entries. Merge only if/when an iOS target is added. Do not round the source launcher icons; OS masks render the corners.
7. Splash: use the transparent symbol/lockup on the matching plain background, not the full-size portrait preview as a background screenshot. Let Flutter/platform layout scale it safely. No fake loading bar or hard-coded phone status bar.
8. Onboarding illustrations (discover, join_queue, track_live, reminders, owner_manage) depict sample concepts, not actual queue values. Never use the illustrative #07, #04, LIVE or 18m graphic as production state. Place them only in onboarding/help, not live ticket and counter widgets. Empty-state illustrations support relevant messages rather than replacing them. Use avatars only when a user/business has no uploaded image.
9. Motion assets: optional waiting animation, not a timeout. Disable loop and show the static fallback or text if reduced motion/Simple mode is active. Lottie JSON is a source template, not a device-tested implementation. Do not introduce a motion package unless justified.
10. Rebuild and test real app: flutter analyze, flutter test, flutter run -d chrome; Android release APK/device and (if available) iOS. Test Light/Dark, English/Urdu, Simple mode, scale 2.0, keyboard and loading/error states. Check actual asset paths, logo size, clipped adaptive/splash masks and real 16/32px browser favicon appearance.

## Visual usage rules
- Use the mark with at least about one dot/grid-cell of clear space; for horizontal lockup reserve enough room or choose symbol only. Never skew, rotate arbitrarily, recolor with random gradients, put outline/fake glow around the mark, or stretch the SVG.
- The logo and illustrations are custom visual expressions, not screenshots of the existing app. Brand palette is consistent with the corresponding previous UI direction. UI tokens should be reviewed against the actual frontend design tokens before merging.
- In-app illustrations intentionally contain some miniature interface motifs and numbers; corresponding real content must be localized and data driven. Asset cards are decorative; use accessible live text for actual actions/status.
- Maintain the existing icon vocabulary consistently and use labels for semantic states. Decorative assets may be excluded from Semantics; each real interactive control has its own label and target. Respect real minimum touch area 48 dp, or 56 dp in Simple.
- Normal body text should meet ≥4.5:1 contrast, essential non-text boundaries and large text ≥3:1 where applicable. Decorative accent details are not standalone information or text colors. Full implementation needs actual contrast and usability tests; no WCAG or usability-score claim is made.

## Validation and limitations
SVG artwork is vector and outlined (wordmarks do not depend on installed fonts); raster exports are generated from the corresponding SVG masters. PNG dimensions, ZIP integrity and parseable SVG/XML/JSON files are verified. Glyph designs, identity boards and selected exports were visually inspected. All platform project snippets are templates, **not applied to your existing code or device-tested**. Verify generator versions, resource names and production builds in your repo. No trademark search or registration has been performed. The kit does not claim exclusive brand rights, legal clearance, or a measured user-study result.
