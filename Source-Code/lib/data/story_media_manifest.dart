/// Optional local media paths for a story.
///
/// All fields are null in the asset-free baseline: ColorSense ships no fake,
/// generated or copyrighted media. Add paths only for real, licensed files
/// placed under `assets/` (see `assets/README.md`).
class StoryMediaEntry {
  const StoryMediaEntry({
    this.videoAsset,
    this.narrationAsset,
    this.lottieAsset,
    this.riveAsset,
  });

  /// Relative asset path to a local MP4, e.g. `assets/videos/sunny.mp4`.
  final String? videoAsset;

  /// Relative asset path to a local MP3 or WAV narration.
  final String? narrationAsset;

  /// Relative asset path to a local Lottie `.json` animation.
  final String? lottieAsset;

  /// Relative asset path to a local Rive `.riv` animation.
  final String? riveAsset;

  bool get hasAnimation =>
      (lottieAsset != null && lottieAsset!.isNotEmpty) ||
      (riveAsset != null && riveAsset!.isNotEmpty);
}

/// Declarative registry of bundled local media for story IDs.
///
/// Keep this map empty until real media files exist; the player falls back to
/// Flutter-drawn animated scenes and explicit missing-media notices otherwise.
class StoryMediaManifest {
  const StoryMediaManifest._();

  static const Map<String, StoryMediaEntry> entries = <String, StoryMediaEntry>{};

  static StoryMediaEntry forStory(String storyId) =>
      entries[storyId] ?? const StoryMediaEntry();

  static bool get hasBundledMedia => entries.isNotEmpty;
}
