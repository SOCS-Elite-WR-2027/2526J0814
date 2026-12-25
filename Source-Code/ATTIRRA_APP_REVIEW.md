# ATTIRRA Flutter Application Review

**Review date:** 2026-12-24  
**Project:** `Common-Template/Source-Code`  
**Scope:** Flutter screens, navigation, controls and persistence (source inspection plus available widget tests), Flutter analysis/tests, dependency graph, and Android project configuration.  
**APK status:** A release-mode APK was generated and its archive, signature, and merged Internet permission were verified. It is signed with the project's existing Android debug key, so it is not suitable for production distribution.

## Executive summary

The Flutter codebase is coherent and `flutter analyze` and all 17 widget tests pass. The tested flows cover the home page and basic mobile layout, outfit search and wishlist persistence, local profile validation, Style DNA, cultural inspiration, look composition, palette comparison, selected studio/planner flows, invitation copy, and saved-look deletion.

The requested APK build now succeeds after adding Internet permission to the main Android manifest. The app is still not production-distribution-ready: the release signing configuration uses the debug key, and no Android device installation/runtime pass was performed. In the application, the cultural MatchScore component has no tagged outfit data and therefore always takes its fallback score. Several studio modules are local inspiration-note editors rather than the full production features their names may suggest.

## Review coverage

- Read both application source files: `lib/main.dart` and `lib/studio_modules.dart`.
- Reviewed the complete widget-test suite, `pubspec.yaml`/lockfile, Android Gradle files, manifests, and Flutter toolchain status.
- Ran `flutter analyze`, `flutter test`, and Gradle `help` (configuration only; not an APK or Android compile).
- Built `flutter build apk --release`; verified APK archive readability, v2 signature, and `INTERNET` in the packaged release manifest.
- Inspected the running shared web page at a mobile-sized viewport. The home UI rendered; the browser log also contained several resource 404 errors whose resource URLs were not identified during this review.
- **Not** every control was manually clicked on an Android device. The route/control inventory below distinguishes source-inspected functionality from flows covered by tests. A device/emulator acceptance pass is still required.

## Completed and working features

The following are supported by the current implementation; where noted, automated tests exercised the flow:

| Area | Observed behavior | Verification |
|---|---|---|
| App shell and navigation | Home, Explore, Planner, Palette, Saved, and Profile/More entry points are wired. Wide layouts use top navigation; narrow layouts use a bottom navigation bar. Brand mark returns to Home. | Home/mobile layout widget tests; source inspection of routes. |
| Home | Hero actions open Explore and Our story; collection banners set Bridal/Groom filters and open Explore; links lead to the gallery, story, and contact form; occasion cards open the planner. | Home/widget layout tests; route handlers inspected. |
| Outfit discovery | Search matches outfit name/category/occasion/style. Category, occasion, and colour dropdowns filter the sample catalog. Wishlist hearts toggle saved outfit IDs. | Search and wishlist persistence test; filter implementation inspected but not each filter value separately. |
| Outfit customizer | The dialog accepts one of six colour choices and one of three style labels, then saves those choices as a local design. | Source inspected; no dedicated customizer widget test. Visual garment rendering does not change; see partial features. |
| Planner | Checklist checks persist locally. Each event row offers outfit/accessory/palette selections and saves the assignment locally. | Checklist persistence and Mehendi assignment widget tests. |
| Style DNA | Preference dropdowns update a local suggestion and can save the profile to device storage. Composer can be opened from the page. | Preference save/reopen widget test. |
| Cultural inspiration | Four regional guide cards are displayed with explicit caveats that examples are inspiration, not universal rules. | Widget test checks the four regions and the caveat. |
| Look composer/results | The user can choose garment, outfit, occasion, palette, jewellery, and a companion look; generate an explainable coordination score; save once; edit, clear, and copy a text summary. Saved designs can be removed after confirmation. | Generate/save, copy/edit/clear, and delete flows covered by widget tests. |
| Palette studio | Rotates through the local palette catalog, saves/removes palettes, and allows up to two saved palettes to be compared. | Compare and persistence widget test. |
| Studio collection | All 16 catalog destinations have route handlers. The bridal checklist, heritage collection, and moodboard route to existing Planner, Cultural studio, and Gallery screens rather than duplicate pages. Other destinations open data-driven editors. | Hub/wardrobe save, bridal checklist, invitation, and makeover comparison covered by tests; remaining modules source-inspected, not each individually flow-tested. |
| Invitation draft | Couple names/date/venue/design/palette feed a preview. Text can be copied and a local draft can be saved. | Widget test checks preview, copy notification, and saved draft title. Clipboard contents themselves were not asserted. |
| Local profile preview | Signup validates a name, email, and minimum password length; sign-in validates email/password; visibility can be toggled. Logout asks for confirmation. Forgot-password explicitly says Firebase recovery is unavailable. | Invalid signup, unavailable recovery message, and logout confirmation widget tests. |
| Gallery/story/contact | Gallery cards and story content render; links connect these pages. Contact validates name/email/message and displays an explicit local-preview notice. | Source inspection; contact/story/gallery flows are not covered by the current widget tests. |
| Notifications/stickers | Shared snackbar presentation supports multiple notice types. Sticker badges have semantic labels and disable their entrance animation when reduced motion is requested. | Source inspection; no broad accessibility/announcement test. |
| Local persistence | Uses `shared_preferences` for wishlist, saved designs, saved palettes, event assignments, checklist values, profile name/email, and Style DNA. | Selected persistence flows tested. Storage is device-local and not encrypted/account-protected. |

## Partially completed features

1. **Outfit colour/style customization is metadata-only.** The selected colour and style are saved as text; the garment image/preview itself is unchanged. This is not a visual garment recolouring or silhouette editor.
2. **Studio tools are lightweight inspiration editors.** Digital wardrobe entries are selected from preset garment labels (no garment photo/item ingestion). Jewellery, beauty, fabric, mehendi, floral, gifting, theme, draping, and stage modules mostly save a chosen preset plus notes and palette; they do not generate professional designs, product matches, bookings, or purchases.
3. **Saved studio records are not fully reviewable.** Notes, date, and venue are written into saved maps, but the Saved designs card displays only the design name and style. There is no saved-record detail/edit view, so heritage stories and invitation details are not surfaced after saving. Some studio records also reuse an outfit image as a generic thumbnail.
4. **Couple matching and Family collection buttons are not separate experiences.** Both Planner buttons open the same Palette page; they do not preselect or open a dedicated couple/family matcher.
5. **Accessory “matching” is descriptive only.** Accessory chips on Explore/Palette are static labels, not selectable product cards or a matcher. Outfit accessory strings are catalog notes.
6. **Occasion cards all open the general Planner.** They do not select the tapped occasion or filter its planning row automatically.
7. **Invitation print/export is guidance, not an export action.** The preview can copy text and tells the user to use browser print; there is no dedicated print layout, downloadable PDF, native share, or Android share integration.
8. **Authentication is a UI preview, not account functionality.** Credentials are not sent to or checked by an authentication service. The password is not persisted; the name/email are stored locally, and saved data is not protected behind a real account.
9. **Contact is not a delivery feature.** It validates input and clears the message after showing a disclosure; it does not transmit or persist the feedback.
10. **Style recommendations and MatchScore are deterministic local rules.** They are not AI. Palette and jewellery scoring are heuristic, not evidence of suitability, authenticity, or quality.
11. **Remote photography is a runtime dependency.** Catalog, hero, story, and gallery images are fetched from Unsplash URLs. The UI has fallback placeholders, but images are not bundled for offline use and every URL was not independently verified.
12. **Non-tab pages have limited back-navigation affordance.** The app changes an internal page selector rather than pushing a route for Story, Contact, Style DNA, Cultural studio, Composer, and studio details. There is no explicit in-page Back control; the user must use the brand/nav/profile routes. Android system-back behavior was not verified on-device.
13. **Responsive/accessibility coverage is partial.** A home widget test checks one mobile viewport and desktop-sized widget tests cover several flows. There is no full screen-size/font-scale/keyboard/screen-reader/contrast/device matrix. The sticker animation's reduced-motion behavior alone is not a complete accessibility review.

## Incomplete or unconfigured features

- Firebase authentication, password reset, server-side profiles, and protected/cloud-synced user data.
- Real AI styling/recommendations or a configured model/service.
- Backend delivery for contact/feedback.
- Downloadable PDF, dedicated invitation print export, and native device sharing.
- Actual product/vendor catalog, commerce, fitting/booking, or purchase functionality.
- Offline image assets and verified image-licensing/provenance review.
- Full accessibility, Android device/emulator, and deployment acceptance testing.
- Production release signing key and finalized release identity/versioning.

## Bugs and errors found

### Android/release

1. **Fixed for this APK build: release image networking permission.** Added `android.permission.INTERNET` to `android/app/src/main/AndroidManifest.xml`. The packaged release manifest was inspected and contains this permission.
2. **Release builds are configured with the debug signing key.** `android/app/build.gradle.kts` sets `release.signingConfig` to `signingConfigs.getByName("debug")`. This is unsuitable for a publishable/distributable release and must be replaced with a protected release signing setup.
3. **Android Gradle migration warnings remain.** `android/gradle.properties` sets `android.newDsl=false` and `android.builtInKotlin=false`; Gradle reports these flags and legacy variant APIs as deprecated, along with legacy Kotlin plugin warnings. `gradlew help` succeeds after supplying the installed SDK path, but these should be migrated before the corresponding AGP removals.
4. **Release identity still needs confirmation.** The configured application ID is `com.attirra.attirra`, the manifest label is lowercase `attirra`, and `pubspec.yaml` is version `1.0.0+1`. Confirm the permanent package ID, display name, and version/build-number policy before distribution.
5. **SDK lookup is environment-dependent.** `flutter doctor -v` detects Android SDK 36 and accepted licenses. A direct `gradlew help` invocation initially failed because neither `ANDROID_HOME`/`ANDROID_SDK_ROOT` nor `sdk.dir` was available; it succeeded when run with the detected SDK path. `android/local.properties` currently specifies Flutter SDK only. Flutter should be used to invoke Gradle, or local Android SDK discovery should be configured consistently.

### Application behavior

6. **Cultural MatchScore never receives a positive regional match with the current catalog.** `calculateMatchScore` checks `outfit.culturalRegions`, but no current outfit entry sets `culturalRegions`; all therefore receive the fallback cultural score (70), with the “No verified regional tag” explanation. Either add reviewed tags with appropriate caveats or remove/rename this score component. Do not infer regional authenticity from outfit names or images.
7. **Malformed local JSON can prevent startup.** `_loadSaved` decodes event plans, Style DNA, and designs without handling invalid JSON or unexpected shapes. Corrupt/stale preference data can throw before `_ready` becomes true, leaving the loading screen or failing startup. Add schema validation and a user-visible recovery path; do not silently discard saved data.
8. **Browser console reported resource 404s.** The shared running web page had several `Failed to load resource: 404` console events. The visible home hero rendered, but the failing resource URLs were not identified, so this is an unresolved observation rather than a confirmed broken catalog image. Check all remote image URLs and any missing web resources.

## Test and build results

- `flutter analyze`: **passed**, no issues reported.
- `flutter test`: **passed**, all 17 widget tests.
- `flutter doctor -v`: Flutter 3.50.3 / Dart 3.14.3 detected; Android SDK 36 and licenses detected; no Android device/emulator was listed among connected devices. Visual Studio is absent, which only affects Windows desktop builds.
- `flutter pub deps --style=compact`: resolved dependencies include `material_ui 1.14.0`, `shared_preferences 2.5.6`, `cupertino_icons 1.0.9`, Flutter test, and Flutter lints. No Firebase, AI, share, or PDF packages are configured.
- `gradlew help --no-daemon`: **passed** with the installed Android SDK path supplied; deprecation warnings noted above. An initial direct Gradle invocation without SDK environment failed SDK discovery.
- `flutter build apk --release`: **passed**, generated `build/app/outputs/flutter-apk/app-release.apk` (49.6 MB).
- APK verification: ZIP archive opened (373 entries); `apksigner verify --verbose --print-certs` passed with APK Signature Scheme v2; packaged release manifest contains `android.permission.INTERNET`.
- Signing certificate is **Android Debug**. Android device install/runtime behavior and production release signing were **not tested**.

## Recommended fixes before APK generation

1. Internet permission is now added to the main Android manifest and verified in the release manifest merge.
2. Replace debug release signing with a secure release keystore/configuration. Keep signing credentials out of source control.
3. Confirm package ID, app label, version name/code, launcher icon, and splash screen for release.
4. Resolve Android SDK discovery for the intended build environment. Migrate deprecated AGP/Kotlin DSL settings and re-run Gradle configuration.
5. Fix or accurately relabel the cultural MatchScore component; add tests proving both matched and unmatched regional cases.
6. Make local preference loading resilient to malformed/old data with validated migration/recovery and a focused regression test.
7. Surface saved studio notes/details and decide whether saved designs should be editable; clarify that the current style/color selection does not visually alter the outfit image.
8. Either implement dedicated couple/family matching and functional export/share/feedback services or keep those actions explicitly labeled as palette inspiration/local preview.
9. Verify all remote image URLs, provide bundled/local fallback artwork if offline behavior matters, and review image usage rights/attribution for distribution.
10. Add tests for filters, customizer values, each studio destination's save flow, contact validation, story/gallery navigation, malformed preferences, and Android back behavior; then run on at least one Android emulator/device at narrow/wide sizes and larger font scales.

## APK generation readiness

**Status: Release-mode APK built and verified; not ready for production distribution.**

- Dart analysis and all widget tests are green. `flutter build apk --release` succeeded and produced `build/app/outputs/flutter-apk/app-release.apk` (49.6 MB).
- The APK opens as a ZIP with 373 entries; `apksigner` verifies its v2 signature. The packaged release manifest includes Internet permission.
- The Android SDK is installed and licenses are accepted, but no connected Android device/emulator was available for runtime verification.
- The APK uses the Android **debug** signing certificate. A production signing key/configuration must be supplied and protected before distribution; do not treat this artifact as the Play Store/release deliverable.
- Production APK installation/runtime, signing, and device checks remain pending. The app's non-APK limitations elsewhere in this review (local-only auth/contact, heuristic MatchScore, studio scope, external imagery, and accessibility gaps) are unchanged.
