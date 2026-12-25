import 'package:material_ui/material_ui.dart';

import '../models/emotion.dart';
import '../models/reward.dart';
import '../providers/motion_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/color_buddy.dart';
import '../widgets/premium_card.dart';

/// Lets children personalize Color Buddy with locally earned stars (Prompt 18).
/// No purchases, no accounts, no advertising.
class CustomizationScreen extends StatefulWidget {
  const CustomizationScreen({super.key});

  @override
  State<CustomizationScreen> createState() => _CustomizationScreenState();
}

class _CustomizationScreenState extends State<CustomizationScreen> {
  static const List<String> _backgroundNames = <String>[
    'Sunny meadow',
    'Soft sky',
    'Lavender dusk',
    'Mint garden',
  ];

  static const List<Color> _backgroundColors = <Color>[
    Color(0xFFFFF0D6),
    Color(0xFFE3F1FF),
    Color(0xFFEDE6FB),
    Color(0xFFDFF4E8),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = ProgressController.of(context);
    final reducedMotion = MotionController.of(context).reducedMotion;

    return ListenableBuilder(
      listenable: progress,
      builder: (context, _) {
        final snapshot = progress.snapshot;
        final buddyColor = snapshot.buddyColorIndex == 0
            ? EmotionId.happiness
            : EmotionId.values[
                snapshot.buddyColorIndex % EmotionId.values.length];
        final backgroundIndex =
            snapshot.backgroundIndex % _backgroundColors.length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Dress up Color Buddy'),
            leading: const BackButton(),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PremiumCard(
                        color: _backgroundColors[backgroundIndex],
                        reducedMotion: reducedMotion,
                        child: Column(
                          children: [
                            ColorBuddy(
                              size: 116,
                              message: 'I love my new look!',
                              color: buddyColor,
                              accessory: snapshot.accessory,
                              reducedMotion: reducedMotion,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              ' ⭐ earned',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Buddy colour',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final emotion in EmotionId.values)
                            ChoiceChip(
                              avatar: Text(emotion.emoji),
                              label: Text(emotion.shortLabel),
                              selected: buddyColor == emotion,
                              showCheckmark: false,
                              onSelected: (_) => progress.setBuddyColor(
                                emotion.index,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Accessories',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Unlock new accessories by earning stars. '
                        'Nothing ever expires or gets taken away.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final item in BuddyAccessory.values)
                            _AccessoryChip(
                              item: item,
                              stars: snapshot.stars,
                              selected: snapshot.accessory == item,
                              onTap: () => progress.selectAccessory(item),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Background',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (var i = 0; i < _backgroundNames.length; i++)
                            ChoiceChip(
                              label: Text(_backgroundNames[i]),
                              selected: backgroundIndex == i,
                              showCheckmark: false,
                              onSelected: (_) => progress.setBackground(i),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AccessoryChip extends StatelessWidget {
  const _AccessoryChip({
    required this.item,
    required this.stars,
    required this.selected,
    required this.onTap,
  });

  final BuddyAccessory item;
  final int stars;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unlocked = stars >= item.starsRequired;
    return ActionChip(
      avatar: Text(unlocked ? item.emoji : '🔒'),
      label: Text(
        unlocked
            ? item.label
            : '${item.label} ( ⭐)',
      ),
      backgroundColor: selected
          ? Theme.of(context).colorScheme.primaryContainer
          : null,
      onPressed: unlocked ? onTap : null,
    );
  }
}
