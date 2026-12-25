# ColorSense — Audit & Enhancement Implementation Plan

## 1. Existing project audit (Prompt 01)

- **Project:** `Source-Code/`, package `colorsense`, Android application id `com.example.colorsense`, Flutter 3.50.4 / Dart 3.14.4, Material 3 light + dark.
- **Root shell:** `lib/app/colorsense_app.dart` (`ColorSenseApp` → `MoodScope` → `MaterialApp` → `ColorSenseShell`), 4-tab `BottomNav` (**Feel / Stories / Calm / Parent**), content constrained to `maxWidth: 600`.
- **Import convention:** all UI files use `package:material_ui/material_ui.dart` (pub.dev `material_ui` 1.14.0); preserved throughout the upgrade.
- **Dependencies:** `material_ui ^1.1.0`, `shared_preferences ^2.5.3`, `cupertino_icons ^1.0.8`; dev `flutter_test`, `flutter_lints ^6.0.0`.
- **State & storage:** `MoodController` (ChangeNotifier) + `MoodScope` (InheritedNotifier); `MoodRepository` uses `shared_preferences` keys `colorsense.mood_entries.v1` and `colorsense.theme_mode.v1`. Fully offline, no network/accounts.
- **Models:** `Feeling` (4 values: joy, anger, fear, sadness), `MoodEntry`, `WeeklySummary`; `lib/data/stories.dart` (4 three-scene stories + coping tips); `lib/data/weekly_summary.dart` (7-day aggregation).
- **Screens:** `FeelScreen` (bubble grid + today's check-ins + `_ConfirmationCard`), `StoryScreen` (3-scene manual advance + coping tip), `CalmScreen` (8s balloon breathing + `markActivityDone`), `ParentScreen` (weekly summary, theme selector, sample week / clear data).
- **Widgets / theme:** `FeelingBubble`, `BottomNav`, `AnimatedScene` (asset-free emoji/shape animation), `AppTheme` (`ColorScheme.fromSeed(0xFFF28C68)`).
- **Tests:** 10 tests in `test/` (widget, end-to-end flow, repository, weekly summary) using in-memory repository fakes.
- **Assets:** no `flutter: assets:` entries; **no MP4/MP3/WAV/Lottie/Rive/bundled character images**. Only launcher/web icons and 6 existing PNG screenshots in `assets/screenshots/`.
- **Tooling:** `flutter` / `adb` are not on PATH but installed at `C:\Users\yashw\flutter\bin\flutter.bat` and `C:\Users\yashw\AppData\Local\Android\Sdk\platform-tools\adb.exe`. No attached Android device (`adb devices` empty). JDK 17 on PATH.

## 2. Enhancement architecture (Prompt 02, approved)

### Guiding rules
1. Keep `ColorSenseApp` → `MoodScope` → `MaterialApp` → `ColorSenseShell` and the 4-tab `BottomNav`.
2. Add full-screen features with `Navigator.of(context).push(...)`; never replace existing tab screens wholesale.
3. Preserve existing test strings and storage keys (`colorsense.mood_entries.v1`, `colorsense.theme_mode.v1`).
4. Keep `enum Feeling` (4 core values) unchanged; add `EmotionId` (8 emotions) + `StoryModel` catalog for new content.
5. Asset-free baseline: Flutter-drawn `EmotionCharacter`; explicit "media asset missing" fallbacks for video and narration, never fake media.
6. Offline-first, no camera, no PII collection or transmission, no psychological diagnoses.

### New storage keys (additive)
| Key | Owner | Contents |
|---|---|---|
| `colorsense.progress.v1` | `ProgressController` | stars, badges, completions, customization |
| `colorsense.journal.v1` | `JournalController` | local journal entries |
| `colorsense.motion.v1` | `MotionController` | reduced-motion preference |
| `colorsense.paintings.v1` | `PaintingController` | locally saved vector brush strokes (no `path_provider`, no PNG files) |

### Packages
- Existing: `material_ui`, `shared_preferences`, `cupertino_icons`.
- Asset-free baseline requires **no new packages**; paintings are replayable normalized vector strokes in `shared_preferences`; `video_player` / `just_audio` / `lottie` / `rive` only if real media assets are provided.

### Feature → module map
| Feature | Module |
|---|---|
| Dashboard (03) | `screens/feel_screen.dart`, `widgets/color_buddy.dart`, `widgets/premium_card.dart`, `widgets/recommendations_card.dart` |
| 8 emotion characters (04) | `models/emotion.dart`, `widgets/emotion_character.dart` |
| Video player + fallbacks (05) | `screens/story_player_screen.dart`, `data/story_catalog.dart` |
| Happiness + 7 stories (06–07) | `data/story_catalog.dart`, `models/story_model.dart` |
| Branching choices (08) | `models/story_model.dart`, `screens/story_reader_screen.dart` |
| Narration + fallbacks (09) | `screens/story_player_screen.dart` |
| Color Buddy (10) | `widgets/color_buddy.dart`, `providers/buddy_controller.dart`, `screens/buddy_screen.dart` |
| Emotion recognition (11) | `screens/emotion_recognition_screen.dart` |
| 3 games (12) | `screens/games_screen.dart` |
| Painting studio (13) | `screens/painting_studio_screen.dart` |
| Breathing activities (14) | `screens/calm_screen.dart` |
| Daily journal (15) | `screens/journal_screen.dart`, `models/journal_entry.dart` |
| Rule-based recommendations (16) | `data/recommendations.dart` |
| Rewards & achievements (17) | `models/reward.dart`, `providers/progress_controller.dart`, `screens/rewards_screen.dart` |
| Customization (18) | `screens/customization_screen.dart` |
| Story library (19) | `screens/story_library_screen.dart` |
| Quiz (20) | `screens/quiz_screen.dart`, `models/quiz.dart` |
| Parent/teacher + adult gate (21) | `screens/parent_screen.dart` |
| Polish & reduced motion (22) | `theme/app_theme.dart`, `providers/motion_controller.dart`, `widgets/celebration_overlay.dart` |
| Offline/performance (23) | asset guards, lazy loading, controller disposal |
| Tests & release (24–25) | `test/`, `flutter analyze`, `flutter test`, `flutter build apk --release` |

## 3. Incremental delivery & verification

| Increment | Prompts | Verification |
|---|---|---|
| A | 03–04 | `flutter analyze`, `flutter test` |
| B | 05–09 | `flutter analyze`, `flutter test` |
| C | 10–12 | `flutter analyze`, `flutter test` |
| D | 13–16 | `flutter analyze`, `flutter test` |
| E | 17–21 | `flutter analyze`, `flutter test` |
| F | 22–23 | `flutter analyze`, `flutter test` |
| G | 24–25 | `flutter analyze`, `flutter test`, `flutter build apk --release`, genuine screenshots where possible |

Every increment reports modified files, dependencies, real command output and remaining issues. **No commits or pushes without explicit approval.**
