import 'package:material_ui/material_ui.dart';

import '../models/feeling.dart';
import '../providers/mood_controller.dart';
import '../widgets/feeling_bubble.dart';

/// Colour-picker home screen where the child logs how they feel.
class FeelScreen extends StatefulWidget {
  const FeelScreen({super.key, this.onOpenStory, this.onFeelingPicked});

  final VoidCallback? onOpenStory;
  final ValueChanged<Feeling>? onFeelingPicked;

  @override
  State<FeelScreen> createState() => _FeelScreenState();
}

class _FeelScreenState extends State<FeelScreen> {
  Feeling? _justPicked;
  int _celebration = 0;

  Future<void> _pick(Feeling feeling) async {
    final controller = MoodController.of(context);
    await controller.addEntry(feeling);
    widget.onFeelingPicked?.call(feeling);
    if (!mounted) return;
    setState(() {
      _justPicked = feeling;
      _celebration++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = MoodController.of(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final today = controller.entries.where((entry) {
          final now = DateTime.now();
          return entry.createdAt.year == now.year &&
              entry.createdAt.month == now.month &&
              entry.createdAt.day == now.day;
        }).toList();

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    'ColorSense',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'How does your heart feel today?',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          const Text('🎨', style: TextStyle(fontSize: 36)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Tap a colour to tell us how you feel, then explore a short story and a calm activity.',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOut,
                    child: _justPicked == null
                        ? const SizedBox.shrink()
                        : TweenAnimationBuilder<double>(
                            key: ValueKey(_celebration),
                            tween: Tween(begin: 0.86, end: 1),
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeOutBack,
                            builder: (context, scale, child) =>
                                Transform.scale(scale: scale, child: child),
                            child: _ConfirmationCard(
                              feeling: _justPicked!,
                              onOpenStory: widget.onOpenStory,
                            ),
                          ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Pick your colour',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    children: [
                      for (final feeling in Feeling.values)
                        FeelingBubble(
                          feeling: feeling,
                          selected: _justPicked == feeling,
                          onTap: () => _pick(feeling),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Today's check-ins",
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: today.isEmpty
                          ? Text(
                              'No check-ins yet today. Pick a colour above to begin!',
                              style: theme.textTheme.bodyMedium,
                            )
                          : Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                for (final entry in today)
                                  Chip(
                                    avatar: Text(entry.feeling.emoji),
                                    label: Text(
                                      '${entry.feeling.label} · ${_formatTime(entry.createdAt)}',
                                    ),
                                    backgroundColor: entry.feeling.color
                                        .withValues(alpha: 0.22),
                                    side: BorderSide.none,
                                  ),
                              ],
                            ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

String _formatTime(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

class _ConfirmationCard extends StatelessWidget {
  const _ConfirmationCard({required this.feeling, this.onOpenStory});

  final Feeling feeling;
  final VoidCallback? onOpenStory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: feeling.color.withValues(alpha: 0.22),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(feeling.emoji, style: const TextStyle(fontSize: 34)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'You picked ${feeling.label}!',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Naming your feeling is a brave first step. Want to see a short story about it?',
              style: theme.textTheme.bodyMedium,
            ),
            if (onOpenStory != null) ...[
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onOpenStory,
                icon: const Icon(Icons.auto_stories),
                label: const Text('Watch a story'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
