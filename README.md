# ColorSense

An offline-first emotional-literacy app for young children built with Flutter and Material 3 (light and dark themes). Kids pick a colour for how they feel, explore animated stories and gentle activities, and parents view weekly emotional-pattern summaries on the device.

- **Package ID:** `com.example.colorsense`
- **Version:** `1.0.0+1`
- **Framework:** Flutter `3.50.4` / Dart `3.14.4` / Material 3 (`material_ui`)
- **Baseline:** Asset-free, offline-first, no login, no camera, no network calls at runtime, and no psychological diagnosis.

## Implemented Features

| Area | What it includes |
| --- | --- |
| **Feel (Home)** | Four core colour bubbles (**Joy**, **Anger**, **Fear**, **Sadness**), today's check-ins, **Color Buddy** greeting banner, featured story, daily challenge, 8 emotion characters, rule-based recommendations, and quick links to story/calm/games/painting/journal/rewards. |
| **Stories** | Three-scene animated tales with coping tips, a **Story Library** (10 branching stories with choices), and an animated **Story Player** that explicitly reports missing video/narration media in this asset-free baseline (`Video file missing` / `Narration audio missing`) instead of faking media. |
| **Calm** | Guided breathing activities (**Balloon**, **Flower**, **Starry**) with breath counter, completion tracking, and reduced-motion support. |
| **Games & Quiz** | **Match the Feeling**, **Colour Sorter**, **Feeling Memory**, **Emotion Detective** (drawn clues, no camera), and **Feelings Quiz** (8 gentle questions). |
| **Create & Reflect** | **Painting Studio** (normalized vector brush strokes stored locally) and **Daily Journal** (local-only entries, deletable). |
| **Rewards & Buddy** | Local-only stars and badges (**My Rewards**) and **Dress up Color Buddy** customization (colours, accessories, backgrounds). Stars are earned, never lost. |
| **Parent View** | Last-7-day emotional pattern summary, feeling breakdown, sample week / clear data, **System / Light / Dark** appearance selector, **Reduced motion** toggle, and an adult-check guide with on-device data controls. |

## Screenshots

Existing development screenshots (not recaptured during this verification pass):

| Scaffold | Feel Picker | Animated Story |
| :---: | :---: | :---: |
| ![Scaffold](assets/screenshots/01-scaffold.png) | ![Feel Picker](assets/screenshots/02-feel-picker.png) | ![Animated Story](assets/screenshots/03-animated-story.png) |

| Calm Breathing | Parent Summary | Dark Mode |
| :---: | :---: | :---: |
| ![Calm Breathing](assets/screenshots/04-calm-breathing.png) | ![Parent Summary](assets/screenshots/05-parent-summary.png) | ![Dark Mode](assets/screenshots/06-dark-mode.png) |

## Project Layout

- `Source-Code/` - Flutter application (`lib/`, `test/`, `android/`, `web/`)
- `assets/screenshots/` - Development screenshots
- `apk/` - Release `.apk` / `.aab` output folder (artifacts are not committed by default)
- `ENHANCEMENT_PLAN.md` - Enhancement audit and incremental plan
- `IMPLEMENTATION_PLAN.md` - Initial milestone plan
- `CHANGELOG.md` - Commit-by-commit progression log

## Running & Testing

Run Flutter commands from `Source-Code/`:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080 --no-web-resources-cdn
flutter build web --release --no-web-resources-cdn
```

## Android Release Builds

```powershell
cd Source-Code
flutter build apk --release
flutter build appbundle --release
```

## Offline Storage Keys

All state is stored locally via `shared_preferences`:
- `colorsense.mood_entries.v1` - check-ins and calm completion flags
- `colorsense.theme_mode.v1` - appearance mode (`system` / `light` / `dark`)
- `colorsense.progress.v1` - stars, completed stories/games/quizzes, customization
- `colorsense.journal.v1` - local journal entries
- `colorsense.motion.v1` - reduced-motion preference
- `colorsense.paintings.v1` - saved vector brush strokes

## Verification Status (actual, 2026-12-25)

- `flutter analyze`: **No issues found** (`ran in 13.0s`, `Source-Code/`).
- `flutter test`: **25 / 25 tests passed** (`All tests passed!`).
- `flutter build apk --release`: **Succeeded** (`? Built build\app\outputs\flutter-apk\app-release.apk (48.5MB)`, Gradle task 705.1s). Note: PowerShell reported exit code 1 because Flutter emitted an SDK XML version warning to stderr; the APK artifact was produced successfully.
- `flutter build appbundle --release`: **Succeeded** (`? Built build\app\outputs\bundle\release\app-release.aab (48.3MB)`, Gradle task 95.9s).
- APK artifact: `Source-Code/build/app/outputs/flutter-apk/app-release.apk` (50,894,657 bytes / 48.54 MB).
- AAB artifact: `Source-Code/build/app/outputs/bundle/release/app-release.aab` (50,650,009 bytes / 48.30 MB).
- Android environment: SDK 36.0.0, build-tools 36.0.0, platforms android-35/36, NDK 28.2.13676358 installed (`android.toolchain.cmake` present), JDK 17 (Microsoft 17.0.10+7 LTS), AGP 9.3.1 / Kotlin 2.4.20. Release signing uses debug config (`android/app/build.gradle.kts` TODO).
- Device install testing: **Not possible** (no Android device/emulator connected; `adb devices` returned only `List of devices attached`).
- Screenshots: **Not captured during this verification pass** (no connected device/emulator). Existing screenshots remain in `assets/screenshots/`.
