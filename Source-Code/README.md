# ColorSense

An emotional-literacy app for young children that uses colours and short animated stories to teach feelings like joy, anger, fear and sadness. Kids pick a colour for how they feel, learn ways to handle it, and parents receive weekly summaries of the child's emotional patterns.

Package id: `com.example.colorsense` · Version `1.0.0+1` · Flutter `3.50.4` / Dart `3.14.4` · Material 3 light and dark.

## Screens & Features

| Area | What it does |
| --- | --- |
| **Feel** | Four large colour bubbles (Joy, Anger, Fear, Sadness), today's check-ins, **Color Buddy** banner, featured story, daily challenge, 8 emotion characters, rule-based recommendations, and links to games, painting, journal, and **My Rewards**. |
| **Stories** | Three-scene animated tales with coping tips, plus a **Story Library** (10 branching stories) and **Story Player** with explicit `"Video file missing"` / `"Narration audio missing"` fallbacks (asset-free baseline). |
| **Calm** | Guided **Balloon**, **Flower**, and **Starry** breathing loops, breath counter, completion tracking, and reduced-motion support. |
| **Games & Quiz** | **Match the Feeling**, **Colour Sorter**, **Feeling Memory**, **Emotion Detective** (no camera), and **Feelings Quiz**. |
| **Create & Reflect** | **Painting Studio** (normalized vector strokes) and **Daily Journal** (local only). |
| **Rewards & Buddy** | Local stars and badges (**My Rewards**) plus **Dress up Color Buddy** customization. |
| **Parent** | Last-7-day emotional pattern, coloured feeling breakdown, calm-activity rate, sample week loader, clear data, **System / Light / Dark** appearance selector, **Reduced motion** toggle, and adult-check guide. |

All data is stored offline on the device with `shared_preferences` (`colorsense.mood_entries.v1`, `colorsense.theme_mode.v1`, `colorsense.progress.v1`, `colorsense.journal.v1`, `colorsense.motion.v1`, and `colorsense.paintings.v1`). No login, account, camera, or network calls are required at runtime.

## Commands

Run all commands from this folder (`Source-Code/`):

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080 --no-web-resources-cdn
flutter build web --release --no-web-resources-cdn
flutter build apk --release
flutter build appbundle --release
```

`--no-web-resources-cdn` serves CanvasKit from the local Flutter SDK cache so Chrome runs offline.

## Verification Status

- `flutter analyze`: **No issues found**
- `flutter test`: **25 / 25 tests passing** (including end-to-end flow, branching stories, journal/painting, games/buddy, and navigation/wiring tests)
- `flutter build web --release --no-web-resources-cdn`: **Succeeded** (`build/web`)
- Android release builds (`apk`, `appbundle`): **Pending** — Android SDK (`build-tools 36.0.0`, `cmake 3.22.1`, `cmdline-tools latest`, `platforms android-35/36`) and JDK 17 are installed, but `ndk;28.2.13676358` is currently incomplete (missing `build\cmake\android.toolchain.cmake`), which blocks `:jni:configureCMakeRelWithDebInfo[arm64-v8a]` (pulled in by `shared_preferences_android: 2.5.5` → `jni: 1.3.0`).

Development screenshots are in `../assets/screenshots/`.
