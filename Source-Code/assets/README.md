# Local media assets

ColorSense runs fully offline. This folder holds optional, locally bundled media
for stories and characters. **No fake, generated, or copyrighted media is
included in this repository** — the app ships with Flutter-drawn animated scenes
and characters, and reports missing video/narration honestly.

## Folder layout

- `videos/` — local story MP4 files, e.g. `sunny-the-spark.mp4`
- `audio/` — local narration MP3/WAV files, e.g. `sunny-the-spark.mp3`
- `images/` — local PNG/JPG illustrations
- `animations/` — Lottie `.json` or Rive `.riv` animations
- `characters/` — optional character animation assets

## Adding real media

1. Place licensed, child-appropriate files in the matching folder above.
2. Register the files (or the non-empty folders) under `flutter: assets:` in
   `pubspec.yaml`, for example:

```yaml
flutter:
  assets:
    - assets/videos/sunny-the-spark.mp4
    - assets/audio/sunny-the-spark.mp3
```

3. Add the relative paths to `StoryMediaManifest` in
   `lib/data/story_media_manifest.dart` (or pass a local file path to
   `StoryMediaController` at runtime).

The player initializes each configured file and falls back to the animated
`StorySceneVisual` plus readable subtitles when a file is missing, undecodable,
or unavailable. No network fetch or extra Android permission is needed.
