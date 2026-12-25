import 'package:material_ui/material_ui.dart';

import '../data/recommendations.dart';
import '../data/stories.dart';
import '../models/emotion.dart';
import '../models/feeling.dart';
import '../models/mood_entry.dart';
import '../providers/motion_controller.dart';
import '../providers/mood_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/color_buddy.dart';
import '../widgets/emotion_character.dart';
import '../widgets/feeling_bubble.dart';
import '../widgets/premium_card.dart';

/// Colour-picker home screen and upgraded learning dashboard (Prompt 03).
/// The original colour bubbles and confirmation card stay at the top so
/// existing navigation and check-in tests remain intact.
class FeelScreen extends StatefulWidget {
  const FeelScreen({
    super.key,
    this.onOpenStory,
    this.onFeelingPicked,
    this.onOpenCalm,
    this.onOpenLibrary,
    this.onOpenBuddy,
    this.onOpenGames,
    this.onOpenJournal,
    this.onOpenPainting,
    this.onOpenRewards,
  });

  final VoidCallback? onOpenStory;
  final ValueChanged<Feeling>? onFeelingPicked;
  final VoidCallback? onOpenCalm;
  final VoidCallback? onOpenLibrary;
  final VoidCallback? onOpenBuddy;
  final VoidCallback? onOpenGames;
  final VoidCallback? onOpenJournal;
  final VoidCallback? onOpenPainting;
  final VoidCallback? onOpenRewards;

  @override
  State<FeelScreen> createState() => _FeelScreenState();
}

class _FeelScreenState extends State<FeelScreen> {
  Feeling? _justPicked;
  int _celebration = 0;
  EmotionId? _featuredEmotion;

  Future<void> _pick(Feeling feeling) async {
    final controller = MoodController.of(context);
    await controller.addEntry(feeling);
    widget.onFeelingPicked?.call(feeling);
    if (!mounted) return;
    setState(() {
      _justPicked = feeling;
      _featuredEmotion = EmotionId.fromFeeling(feeling);
      _celebration++;
    });
  }

  String _greeting(List<MoodEntry> entries) {
    final hour = DateTime.now().hour;
    final timeHello = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Hello'
            : 'Good evening';
    if (entries.isEmpty) {
      return '$timeHello! I am Color Buddy. Pick a colour to show how you feel.';
    }
    final latest = EmotionId.fromFeeling(entries.last.feeling);
    return '$timeHello! I see you felt ${latest.shortLabel.toLowerCase()}. '
        '${latest.message}';
  }

  void _openRecommendation(Recommendation rec) {
    switch (rec.kind) {
      case 'story':
        if (rec.emotion != null) {
          widget.onFeelingPicked?.call(EmotionId.toFeeling(rec.emotion!));
        }
        widget.onOpenStory?.call();
        break;
      case 'calm':
        widget.onOpenCalm?.call();
        break;
      case 'buddy':
        widget.onOpenBuddy?.call();
        break;
      case 'game':
        widget.onOpenGames?.call();
        break;
      case 'journal':
        widget.onOpenJournal?.call();
        break;
      case 'painting':
        widget.onOpenPainting?.call();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = MoodController.of(context);
    final progressController = ProgressController.of(context);
    final reducedMotion = MotionController.of(context).reducedMotion;
    final progress = progressController.snapshot;
    final featured = _featuredEmotion ?? EmotionId.happiness;

    return ListenableBuilder(
      listenable: Listenable.merge([controller, progressController]),
      builder: (context, _) {
        final now = DateTime.now();
        final today = controller.entries.where((entry) {
          return entry.createdAt.year == now.year &&
              entry.createdAt.month == now.month &&
              entry.createdAt.day == now.day;
        }).toList();
        final activeEmotion = _justPicked != null
            ? EmotionId.fromFeeling(_justPicked!)
            : controller.entries.isNotEmpty
                ? EmotionId.fromFeeling(controller.entries.last.feeling)
                : EmotionId.happiness;
        final recommendations = recommendActivities(
          mood: activeEmotion,
          progress: progress,
          checkInsToday: today.length,
        );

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
                  const SizedBox(height: 14),
                  ColorBuddyBanner(
                    message: _greeting(controller.entries),
                    onTap: widget.onOpenBuddy,
                  ),
                  const SizedBox(height: 14),
                  AnimatedSize(
                    duration: reducedMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 260),
                    curve: Curves.easeOut,
                    child: _justPicked == null
                        ? const SizedBox.shrink()
                        : TweenAnimationBuilder<double>(
                            key: ValueKey(_celebration),
                            tween: Tween(begin: 0.86, end: 1),
                            duration: reducedMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 320),
                            curve: Curves.easeOutBack,
                            builder: (context, scale, child) =>
                                Transform.scale(scale: scale, child: child),
                            child: _ConfirmationCard(
                              feeling: _justPicked!,
                              onOpenStory: widget.onOpenStory,
                            ),
                          ),
                  ),
                  if (_justPicked != null) const SizedBox(height: 18),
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
                  const SizedBox(height: 20),
                  _FeaturedStoryCard(
                    emotion: featured,
                    title: stories[EmotionId.toFeeling(featured)]?.title ?? '',
                    reducedMotion: reducedMotion,
                    onOpenStory: widget.onOpenStory,
                    onOpenLibrary: widget.onOpenLibrary,
                  ),
                  const SizedBox(height: 18),
                  PremiumCard(
                    color: const Color(0xFFD9F2E6),
                    reducedMotion: reducedMotion,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('🎯', style: TextStyle(fontSize: 30)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _dailyChallengeTitle(today.length),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _dailyChallengeText(today.length, progress.stars),
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              onPressed: widget.onOpenCalm,
                              icon: const Icon(Icons.air),
                              label: const Text('Take a calm breath'),
                            ),
                            if (widget.onOpenGames != null)
                              OutlinedButton.icon(
                                onPressed: widget.onOpenGames,
                                icon: const Icon(Icons.games_outlined),
                                label: const Text('Play a game'),
                              ),
                            if (widget.onOpenPainting != null)
                              OutlinedButton.icon(
                                onPressed: widget.onOpenPainting,
                                icon: const Icon(Icons.brush_outlined),
                                label: const Text('Paint a feeling'),
                              ),
                            if (widget.onOpenJournal != null)
                              OutlinedButton.icon(
                                onPressed: widget.onOpenJournal,
                                icon: const Icon(Icons.edit_note_outlined),
                                label: const Text('Write in journal'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  PremiumCard(
                    color: const Color(0xFFFFF0D6),
                    reducedMotion: reducedMotion,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('🌟', style: TextStyle(fontSize: 30)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Your learning progress',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _ProgressChip(
                              label: 'Stars',
                              value: '${progress.stars}',
                              icon: '⭐',
                            ),
                            const SizedBox(width: 10),
                            _ProgressChip(
                              label: 'Stories',
                              value: '${progress.completedStories.length}',
                              icon: '📖',
                            ),
                            const SizedBox(width: 10),
                            _ProgressChip(
                              label: 'Today',
                              value: '${today.length}',
                              icon: '🎨',
                            ),
                          ],
                        ),
                        if (widget.onOpenRewards != null) ...[
                          const SizedBox(height: 12),
                          Center(
                            child: TextButton.icon(
                              onPressed: widget.onOpenRewards,
                              icon: const Icon(Icons.emoji_events_outlined),
                              label: const Text('See my rewards'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Meet all the feelings',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 128,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: EmotionId.values.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final emotion = EmotionId.values[index];
                        return Semantics(
                          button: true,
                          label: 'Check in as ${emotion.label}',
                          child: InkWell(
                            onTap: () =>
                                _pick(EmotionId.toFeeling(emotion)),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              width: 96,
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 6,
                              ),
                              decoration: BoxDecoration(
                                color: emotion.softColor,
                                borderRadius: BorderRadius.circular(20),
                                border: activeEmotion == emotion
                                    ? Border.all(
                                        color: emotion.color,
                                        width: 3,
                                      )
                                    : null,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  EmotionCharacter(
                                    emotion: emotion,
                                    size: 68,
                                    reducedMotion: reducedMotion,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    emotion.shortLabel,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Recommended for you',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final rec in recommendations) ...[
                    PremiumCard(
                      color: rec.kind == 'calm'
                          ? const Color(0xFFE3F3E8)
                          : rec.kind == 'game'
                              ? const Color(0xFFFCE4D6)
                              : const Color(0xFFE8E6FB),
                      reducedMotion: reducedMotion,
                      onTap: () => _openRecommendation(rec),
                      child: Row(
                        children: [
                          Text(rec.emoji,
                              style: const TextStyle(fontSize: 30)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  rec.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  rec.reason,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  String _dailyChallengeTitle(int checkIns) => checkIns == 0
      ? "Today's challenge: name your feeling"
      : checkIns < 3
          ? "Today's challenge: try a calm moment"
          : "Today's challenge: explore a new feeling";

  String _dailyChallengeText(int checkIns, int stars) => checkIns == 0
      ? 'Tap a colour bubble to check in. Every colour is welcome!'
      : checkIns < 3
          ? 'You checked in $checkIns ${checkIns == 1 ? 'time' : 'times'} today. '
              'Take three slow breaths and earn a star.'
          : 'Wonderful check-ins today! You have $stars '
              '${stars == 1 ? 'star' : 'stars'}. Try a new feeling character.';
}

String _formatTime(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

class _ProgressChip extends StatelessWidget {
  const _ProgressChip({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final String icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(label, style: theme.textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}

class _FeaturedStoryCard extends StatelessWidget {
  const _FeaturedStoryCard({
    required this.emotion,
    required this.title,
    required this.reducedMotion,
    this.onOpenStory,
    this.onOpenLibrary,
  });

  final EmotionId emotion;
  final String title;
  final bool reducedMotion;
  final VoidCallback? onOpenStory;
  final VoidCallback? onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PremiumCard(
      color: emotion.softColor,
      reducedMotion: reducedMotion,
      child: Row(
        children: [
          EmotionCharacter(
            emotion: emotion,
            size: 82,
            reducedMotion: reducedMotion,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Featured story',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: onOpenStory,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Start story'),
                    ),
                    if (onOpenLibrary != null)
                      TextButton(
                        onPressed: onOpenLibrary,
                        child: const Text('See all stories'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
