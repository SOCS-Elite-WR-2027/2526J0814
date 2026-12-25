# Attirra

Attirra is a responsive Flutter app for Indian wedding outfit inspiration and planning. Browse bridal, groom, guest and family looks; filter by occasion and colour; customize and save designs; coordinate palettes; plan wedding occasions; and keep a local checklist and wishlist.

The current upgrade adds a locally saved Style DNA profile, regional wedding-attire inspiration for Tamil Nadu, Kerala, Telugu, and Karnataka traditions, a complete-look composer, explainable coordination MatchScore, and a palette vault with side-by-side comparison. Event plans now save an outfit, accessory, and palette per occasion. The studio collection links 16 areas—including digital wardrobe, jewellery, beauty, invitations, textiles, florals, gifting, heritage, and moodboards—while reusing the existing planner, cultural studio, and gallery rather than duplicating them.

Reusable notifications and reduced-motion wedding sticker badges provide feedback across the app. Invitation drafts have a preview and copy action; browser print can be used to print the preview or save it as PDF. Composer results can be saved, edited, cleared, compared, and copied as text; saved designs can be deleted.

## Run and verify

Run these commands from `Source-Code/`:

```powershell
flutter pub get
flutter run -d chrome --web-port=8080
flutter analyze
flutter test
flutter build web --release --output build\attirra-phase3-release
```

The production web bundle is generated in the selected output folder (the verified build is in `build/attirra-phase3-release`). To run the Android app, use `flutter run` with a connected device or emulator.

## Local preview behavior

Wishlist items, saved outfit designs, checklist progress and profile details are stored on the current device using `shared_preferences`. Sign-in and sign-up are UI previews only; they do not authenticate with a server. The contact form validates input but does not transmit messages. Connect these features to secure backend services before using the app for real accounts or communications.

Firebase authentication, protected server data, password-reset delivery, cloud AI, downloadable PDF reports, and direct device sharing are not configured in this project. Sign-in remains a device-only preview and must not be used for real credentials. See [ATTIRRA_PROGRESS.md](ATTIRRA_PROGRESS.md) for completed and deferred upgrade work.
