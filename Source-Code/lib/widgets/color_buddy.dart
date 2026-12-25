import 'package:material_ui/material_ui.dart';

import '../models/emotion.dart';
import '../models/reward.dart';
import '../providers/motion_controller.dart';
import '../providers/progress_controller.dart';
import 'emotion_character.dart';
import 'premium_card.dart';

/// Friendly animated guide character (Prompt 10) with customizable look.
class ColorBuddy extends StatelessWidget {
  const ColorBuddy({
    super.key,
    this.size = 96,
    this.message,
    this.accessory = BuddyAccessory.none,
    this.color = EmotionId.happiness,
    this.reducedMotion = false,
    this.expressive = true,
  });

  final double size;
  final String? message;
  final BuddyAccessory accessory;
  final EmotionId color;
  final bool reducedMotion;
  final bool expressive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final character = EmotionCharacter(
      emotion: color,
      size: size,
      mood: expressive ? CharacterMood.expressive : CharacterMood.idle,
      reducedMotion: reducedMotion,
      accessory: accessory,
      semanticLabel: 'Color Buddy',
    );

    if (message == null) return character;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        character,
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              message!,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}

/// Dashboard greeting card that shows Color Buddy with the child's saved look.
class ColorBuddyBanner extends StatelessWidget {
  const ColorBuddyBanner({
    super.key,
    required this.message,
    this.onTap,
    this.size = 72,
  });

  final String message;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final progress = ProgressController.of(context);
    final motion = MotionController.of(context);
    final snapshot = progress.snapshot;
    final buddyColor = snapshot.buddyColorIndex == 0
        ? EmotionId.happiness
        : EmotionId.values[snapshot.buddyColorIndex %
            EmotionId.values.length];

    return PremiumCard(
      onTap: onTap,
      color: buddyColor.softColor,
      reducedMotion: motion.reducedMotion,
      semanticLabel: 'Color Buddy says: $message',
      child: ColorBuddy(
        size: size,
        message: message,
        color: buddyColor,
        accessory: snapshot.accessory,
        reducedMotion: motion.reducedMotion,
      ),
    );
  }
}
