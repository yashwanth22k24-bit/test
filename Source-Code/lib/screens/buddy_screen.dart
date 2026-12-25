import 'package:material_ui/material_ui.dart';

import '../models/emotion.dart';
import '../providers/motion_controller.dart';
import '../providers/mood_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/color_buddy.dart';
import '../widgets/premium_card.dart';

/// Friendly, offline Color Buddy guide (Prompt 10).
/// Talks about feelings using plain, non-diagnostic language and offers
/// simple next steps. Uses only the locally selected mood and saved stars.
class BuddyScreen extends StatefulWidget {
  const BuddyScreen({
    super.key,
    this.onOpenStory,
    this.onOpenCalm,
    this.onOpenGames,
    this.onOpenCustomize,
    this.onOpenJournal,
    this.onOpenPainting,
  });

  final VoidCallback? onOpenStory;
  final VoidCallback? onOpenCalm;
  final VoidCallback? onOpenGames;
  final VoidCallback? onOpenCustomize;
  final VoidCallback? onOpenJournal;
  final VoidCallback? onOpenPainting;

  @override
  State<BuddyScreen> createState() => _BuddyScreenState();
}

class _BuddyScreenState extends State<BuddyScreen> {
  String _message = '';

  void _say(String message) {
    setState(() => _message = message);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mood = MoodController.of(context);
    final progress = ProgressController.of(context);
    final reducedMotion = MotionController.of(context).reducedMotion;
    final snapshot = progress.snapshot;
    final latest = mood.entries.isNotEmpty
        ? EmotionId.fromFeeling(mood.entries.last.feeling)
        : EmotionId.happiness;
    final buddyColor = snapshot.buddyColorIndex == 0
        ? EmotionId.happiness
        : EmotionId.values[
            snapshot.buddyColorIndex % EmotionId.values.length];
    final greeting = mood.entries.isEmpty
        ? 'Hi! I am Color Buddy. Tap a colour on the Feel screen to tell me '
            'how you feel, or ask me anything below.'
        : 'Hi! I noticed you picked ${latest.colorName} last. '
            '${latest.message}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Color Buddy'),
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
                    color: buddyColor.softColor,
                    reducedMotion: reducedMotion,
                    child: ColorBuddy(
                      size: 108,
                      message: _message.isEmpty ? greeting : _message,
                      color: buddyColor,
                      accessory: snapshot.accessory,
                      reducedMotion: reducedMotion,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Talk with Color Buddy',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ActionChip(
                        avatar: const Text('💬'),
                        label: const Text('Tell me about feelings'),
                        onPressed: () => _say(
                          'Every feeling is welcome. ${latest.message} '
                          'Naming your feeling is a brave first step.',
                        ),
                      ),
                      ActionChip(
                        avatar: const Text('🎈'),
                        label: const Text('I need a calm idea'),
                        onPressed: () => _say(
                          'Let us breathe together! Breathe in like smelling '
                          'a flower, then out like blowing a leaf — three times.',
                        ),
                      ),
                      ActionChip(
                        avatar: const Text('📖'),
                        label: const Text('Pick a story for me'),
                        onPressed: () => _say(
                          'The ${latest.shortLabel.toLowerCase()} story is a '
                          'lovely place to start. You can choose what happens '
                          'next in the tale!',
                        ),
                      ),
                      ActionChip(
                        avatar: const Text('⭐'),
                        label: const Text('How am I doing?'),
                        onPressed: () => _say(
                          'You have ${snapshot.stars} '
                          '${snapshot.stars == 1 ? 'star' : 'stars'} and '
                          'finished ${snapshot.completedStories.length} '
                          '${snapshot.completedStories.length == 1 ? 'story' : 'stories'}. '
                          'Trying something new is what matters most!',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Things we can do together',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  PremiumCard(
                    color: const Color(0xFFE8E6FB),
                    reducedMotion: reducedMotion,
                    onTap: widget.onOpenStory,
                    child: _ActionRow(
                      emoji: '📚',
                      title: 'Explore the story library',
                      subtitle: 'Ten gentle tales with choices you make',
                    ),
                  ),
                  const SizedBox(height: 10),
                  PremiumCard(
                    color: const Color(0xFFD9F2E6),
                    reducedMotion: reducedMotion,
                    onTap: widget.onOpenCalm,
                    child: _ActionRow(
                      emoji: '🫧',
                      title: 'Take a calm breath',
                      subtitle: 'Slow balloon breathing, step by step',
                    ),
                  ),
                  const SizedBox(height: 10),
                  PremiumCard(
                    color: const Color(0xFFFFF0D6),
                    reducedMotion: reducedMotion,
                    onTap: widget.onOpenGames,
                    child: _ActionRow(
                      emoji: '🎯',
                      title: 'Play a feeling game',
                      subtitle: 'Match, sort and remember all eight feelings',
                    ),
                  ),
                  if (widget.onOpenPainting != null) ...[
                    const SizedBox(height: 10),
                    PremiumCard(
                      color: const Color(0xFFE3F3E8),
                      reducedMotion: reducedMotion,
                      onTap: widget.onOpenPainting,
                      child: _ActionRow(
                        emoji: '🖌️',
                        title: 'Paint your feelings',
                        subtitle: 'Colours and brush strokes saved on this device',
                      ),
                    ),
                  ],
                  if (widget.onOpenJournal != null) ...[
                    const SizedBox(height: 10),
                    PremiumCard(
                      color: const Color(0xFFFFF4E3),
                      reducedMotion: reducedMotion,
                      onTap: widget.onOpenJournal,
                      child: _ActionRow(
                        emoji: '🗒️',
                        title: 'Write in your journal',
                        subtitle: 'Private words just for you, kept offline',
                      ),
                    ),
                  ],
                  if (widget.onOpenCustomize != null) ...[
                    const SizedBox(height: 10),
                    PremiumCard(
                      color: const Color(0xFFFCE4D6),
                      reducedMotion: reducedMotion,
                      onTap: widget.onOpenCustomize,
                      child: _ActionRow(
                        emoji: '🎨',
                        title: 'Dress up Color Buddy',
                        subtitle: 'Pick colours and accessories you have earned',
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Text(
                    'Color Buddy is a friendly guide, not a doctor or a judge. '
                    'Talk to a trusted grown-up whenever you need help.',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.emoji,
    required this.title,
    required this.subtitle,
  });

  final String emoji;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 30)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
    );
  }
}
