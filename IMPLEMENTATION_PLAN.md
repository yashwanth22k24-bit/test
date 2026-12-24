# ColorSense — Implementation Plan

## Goal

**App name:** ColorSense (`com.example.colorsense`)

**Statement:** An emotional-literacy app for young children that uses colours and short animated stories to teach feelings like joy, anger, fear and sadness. Kids pick a colour for how they feel, learn ways to handle it, and parents receive weekly summaries of the child's emotional patterns.

**Outcome:** Opening the app shows a playful colour-picker where a child chooses a feeling, watches a short animated story and tries a simple calming activity; the Parent tab turns those check-ins into weekly emotional-pattern summaries, all offline.

## Screens and bottom navigation

Bottom navigation has 4 items: **Feel**, **Stories**, **Calm**, **Parent**.

| Screen | Purpose |
|---|---|
| Feel (home) | Large colour bubbles (joy / anger / fear / sadness) with friendly faces; tap to log a feeling, see today's check-ins, and continue to a story |
| Stories | Short animated story for each feeling, told in 3 simple animated scenes with a gentle coping message and a "Try a calming activity" action |
| Calm | Interactive coping exercise matched to the chosen feeling (breathing / settling / drifting / celebrating) with an animated visual and a completion marker |
| Parent | Weekly summary: counts and daily bar chart per emotion, dominant feeling, check-in streak, practical insights, light/dark theme toggle, plus optional "Load sample week" and "Clear data" |

## Data model and local persistence (offline-first)

- `Feeling` enum: `joy`, `anger`, `fear`, `sadness` — each with label, color, emoji, short story scenes and coping steps.
- `MoodEntry`: `id`, `feeling`, `createdAt`, `activityCompleted`.
- `WeeklySummary`: computed from entries in the last 7 days — counts per feeling, total check-ins, dominant feeling, daily buckets, streak of days with a check-in, and comparison with the previous week.
- `MoodRepository` + `MoodController` (`ChangeNotifier`): JSON persisted with `shared_preferences` (localStorage on web, SharedPreferences on Android). No network calls, no login, no backend. Empty state is real (no fabricated check-ins); the Parent tab offers an explicit "Load sample week" action for demonstration.

## Theme and folder structure

Material 3, light + dark themes with `ThemeMode.system` and a manual toggle in Parent. Warm cream light palette and soft deep-indigo dark palette via `ColorScheme.fromSeed`; large child-friendly tap targets (>= 56dp), clear labels and Semantics for accessibility.

```text
Source-Code/
  lib/
    main.dart
    app/colorsense_app.dart
    theme/app_theme.dart
    models/feeling.dart
    models/mood_entry.dart
    models/weekly_summary.dart
    data/mood_repository.dart
    providers/mood_controller.dart
    widgets/feeling_bubble.dart
    widgets/bottom_nav.dart
    widgets/animated_scene.dart
    screens/feel_screen.dart
    screens/story_screen.dart
    screens/calm_screen.dart
    screens/parent_screen.dart
  test/
    widget_test.dart
    models/weekly_summary_test.dart
    data/mood_repository_test.dart
```

## Milestones, screenshots and verification

| Milestone | Delivers | Screenshot | Verification |
|---|---|---|---|
| M1 | `flutter create`, folder skeleton, Material 3 light/dark theme, bottom nav, models + offline repository, Feel shell | `assets/screenshots/01-scaffold.png` | `flutter analyze`, `flutter test` |
| M2 | Feel screen: colour bubbles, mood logging, animated selection feedback, today's check-ins | `assets/screenshots/02-feel-picker.png` | `flutter analyze`, `flutter test` |
| M3 | Stories: animated 3-scene story player per feeling, coping message, link from Feel | `assets/screenshots/03-animated-story.png` | `flutter analyze`, `flutter test` |
| M4 | Calm: interactive animated coping exercise per feeling, completion recorded on the entry | `assets/screenshots/04-calm-activity.png` | `flutter analyze`, `flutter test` |
| M5 | Parent: weekly summary chart, insights, streak, theme toggle, sample week / clear data | `assets/screenshots/05-parent-summary.png` | `flutter analyze`, `flutter test` |
| M6 | Dark-mode polish, accessibility semantics, empty states, unit + widget tests, README | `assets/screenshots/06-dark-mode.png` | `flutter analyze`, `flutter test` |

Each milestone ends with a real Chrome screenshot captured from `flutter run -d chrome --web-port=8080` and a commit checkpoint (change commit + `docs(changelog)` commit + push).

Target: >= 20 commits across 10 checkpoints (Step 1, Step 2, Step 3, M1–M6, Step 5), no padding commits.

## Risks / open questions

- Flutter SDK was missing at audit time and is being installed locally; `adb` and the Android SDK are also missing, which may block `flutter build apk/appbundle` at Step 5 (JDK 17 is present). Will report plainly if Android tooling is unavailable rather than fake build results.
- Chrome screenshots capture the whole primary screen; Chrome must be focused and maximized before each capture.
- `shared_preferences` on web stores data in browser localStorage, so check-ins persist offline in Chrome as well as on Android.
- No authentication or PIN gate is planned (not requested); Parent is a clearly labelled parent corner, not a secured account.
- No external images, video or network assets: all story animation is drawn with Flutter widgets and `AnimationController`, keeping the app fully offline.
