import 'package:material_ui/material_ui.dart';

import '../models/reward.dart';
import '../providers/motion_controller.dart';
import '../providers/mood_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/color_buddy.dart';
import '../widgets/premium_card.dart';

/// Positive, local-only stars and achievements (Prompt 17).
/// Stars can only be earned, never lost, and nothing is compared with other children.
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key, this.onOpenCustomize});

  final VoidCallback? onOpenCustomize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = ProgressController.of(context);
    final mood = MoodController.of(context);
    final reducedMotion = MotionController.of(context).reducedMotion;

    return ListenableBuilder(
      listenable: Listenable.merge([progress, mood]),
      builder: (context, _) {
        final snapshot = progress.snapshot;
        final checkIns = mood.entries.length;
        const allBadges = kAchievementBadges;
        final earned = snapshot.earnedBadges(checkIns: checkIns);
        final counts = snapshot.counts;

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Rewards'),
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
                        color: const Color(0xFFFFF0D6),
                        reducedMotion: reducedMotion,
                        child: Column(
                          children: [
                            ColorBuddy(
                              size: 90,
                              message: 'You earned ${snapshot.stars} stars!',
                              accessory: snapshot.accessory,
                              reducedMotion: reducedMotion,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${snapshot.stars} ? earned',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Every story, game, breath and word you write '
                              'helps you learn about feelings.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium,
                            ),
                            if (onOpenCustomize != null) ...[
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: onOpenCustomize,
                                icon: const Icon(Icons.style_outlined),
                                label: const Text('Dress up Color Buddy'),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'My badges (${earned.length} of ${allBadges.length})',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final badge in allBadges) ...[
                        _BadgeCard(
                          badge: badge,
                          earned: earned.contains(badge),
                          current: counts[badge.category] ?? 0,
                        ),
                        const SizedBox(height: 10),
                      ],
                      Text(
                        'All progress is saved only on this device. No streaks '
                        'to break and no scores to lose.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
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

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({
    required this.badge,
    required this.earned,
    required this.current,
  });

  final AchievementBadge badge;
  final bool earned;
  final int current;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: earned
          ? const Color(0xFFD9F2E6)
          : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Text(
              earned ? badge.emoji : '??',
              style: const TextStyle(fontSize: 30),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    badge.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(badge.description, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    earned ? 'Earned!' : '$current of ${badge.requiredCount}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
