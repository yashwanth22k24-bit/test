# ColorSense

An emotional-literacy app for young children that uses colours and short animated stories to teach feelings like joy, anger, fear and sadness. Kids pick a colour for how they feel, learn ways to handle it, and parents receive weekly summaries of the child's emotional patterns.

Package id: `com.example.colorsense` · Flutter 3.50.4 / Dart 3.14.4 · Material 3 light and dark.

## Screens

| Tab | What it does |
| --- | --- |
| **Feel** | Four large colour bubbles (Joy, Anger, Fear, Sadness); picking one logs an offline check-in. |
| **Stories** | Three-scene animated tale plus a coping tip matched to the chosen feeling. |
| **Calm** | Guided balloon breathing loop, breath counter and "I did it!" completion tracking. |
| **Parent** | Last-7-day emotional pattern, coloured feeling breakdown, calm-activity rate, sample week loader, clear data, and System/Light/Dark appearance selector. |

All data is stored offline on the device with `shared_preferences` (`colorsense.mood_entries.v1` and `colorsense.theme_mode.v1`). No login, account or network calls are required at runtime.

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

## Verification status

- `flutter analyze`: no issues.
- `flutter test`: 10 tests passing, including an end-to-end child-to-parent flow.
- `flutter build web --release --no-web-resources-cdn`: succeeded (`build/web`, 42 files, ~40 MB).
- Android release builds (`apk`, `appbundle`) require a complete Android SDK (cmdline-tools/platforms) and access to download the Gradle distribution; this environment reported `cmdline-tools component is missing` and Gradle wrapper download timeouts, so no APK/AAB was produced here.

Development screenshots are in `../assets/screenshots/`.
