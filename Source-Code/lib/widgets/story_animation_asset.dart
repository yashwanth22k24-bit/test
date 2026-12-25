import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart' as rive;

import '../data/story_media_manifest.dart';

/// Displays an optional locally bundled Lottie (`.json`) or Rive (`.riv`)
/// animation, always falling back to Flutter-drawn [fallback] when no real
/// asset is configured or a file fails to load.
///
/// Uses Rive's Flutter renderer (`Factory.flutter`) so no native plugin or
/// network access is required.
class StoryAnimationAsset extends StatelessWidget {
  const StoryAnimationAsset({
    super.key,
    required this.entry,
    required this.fallback,
    this.playing = true,
    this.reducedMotion = false,
  });

  final StoryMediaEntry entry;
  final Widget fallback;
  final bool playing;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final riveAsset = entry.riveAsset;
    if (riveAsset != null && riveAsset.isNotEmpty) {
      return rive.RiveWidgetBuilder(
        fileLoader: rive.FileLoader.fromAsset(
          riveAsset,
          riveFactory: rive.Factory.flutter,
        ),
        builder: (context, state) => switch (state) {
          rive.RiveLoaded(:final controller) => rive.RiveWidget(
              controller: controller,
              fit: rive.Fit.cover,
            ),
          _ => fallback,
        },
      );
    }

    final lottieAsset = entry.lottieAsset;
    if (lottieAsset != null && lottieAsset.isNotEmpty) {
      return Lottie.asset(
        lottieAsset,
        fit: BoxFit.cover,
        animate: playing && !reducedMotion,
        repeat: playing && !reducedMotion,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }

    return fallback;
  }
}
