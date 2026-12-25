import 'package:material_ui/material_ui.dart';

import '../data/story_session.dart';
import '../models/story_model.dart';
import '../providers/motion_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/celebration_overlay.dart';
import '../widgets/emotion_character.dart';
import '../widgets/premium_card.dart';
import 'story_player_screen.dart';

/// Interactive, branching story reader with child-friendly choices (Prompt 08).
/// Choices are stored only for the current session; completion awards stars
/// locally via [ProgressController].
class StoryReaderScreen extends StatefulWidget {
  const StoryReaderScreen({
    super.key,
    required this.story,
    this.onOpenPlayer,
  });

  final StoryModel story;
  final VoidCallback? onOpenPlayer;

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  late final StorySession _session = StorySession(widget.story);
  bool _showCelebration = false;

  StoryBeat get _beat => _session.beat;
  String? get _outcome => _session.outcome;
  String? get _chosenLabel => _session.chosenLabel;

  Future<void> _choose(StoryChoice choice) async {
    final controller = ProgressController.of(context);
    final ended = _session.choose(choice);
    setState(() {});
    if (ended) {
      await controller.completeStory(widget.story.id);
      if (!mounted) return;
      if (!MotionController.of(context).reducedMotion) {
        setState(() => _showCelebration = true);
      }
    }
  }

  void _restart() {
    setState(() {
      _session.restart();
      _showCelebration = false;
    });
  }

  void _openPlayer() {
    if (widget.onOpenPlayer != null) {
      widget.onOpenPlayer!();
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => StoryPlayerScreen(story: widget.story),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reducedMotion = MotionController.of(context).reducedMotion;
    final beat = _beat;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.story.title),
        leading: const BackButton(),
        actions: [
          IconButton(
            onPressed: _openPlayer,
            icon: const Icon(Icons.play_circle_outline),
            tooltip: 'Open animated player',
          ),
        ],
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.story.category,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                          Text(
                            _stepLabel(),
                            style: theme.textTheme.labelLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      PremiumCard(
                        color: widget.story.emotion.softColor,
                        reducedMotion: reducedMotion,
                        child: Column(
                          children: [
                            EmotionCharacter(
                              emotion: widget.story.emotion,
                              size: 150,
                              reducedMotion: reducedMotion,
                              semanticLabel: '${widget.story.title} character',
                            ),
                            Text(
                              beat.emoji,
                              style: const TextStyle(fontSize: 38),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              beat.title,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              beat.subtitle,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ],
                        ),
                      ),
                      if (_outcome != null) ...[
                        const SizedBox(height: 14),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'You chose: $_chosenLabel',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(_outcome!, style: theme.textTheme.bodyLarge),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      if (beat.choices.isEmpty && !beat.isEnding)
                        FilledButton.icon(
                          onPressed: () => _goTo('middle'),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Continue'),
                        ),
                      if (beat.choices.isNotEmpty) ...[
                        Text(
                          'What would you like to do?',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (final choice in beat.choices) ...[
                          PremiumCard(
                            onTap: () => _choose(choice),
                            reducedMotion: reducedMotion,
                            semanticLabel: choice.label,
                            child: Row(
                              children: [
                                const Icon(Icons.touch_app_outlined),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    choice.label,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                      if (beat.isEnding) ...[
                        const SizedBox(height: 6),
                        Card(
                          color: widget.story.emotion.softColor,
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text('⭐', style: TextStyle(fontSize: 28)),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Story complete! +2 stars',
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'What we learned: ${beat.learningPoint ?? widget.story.learningPoint}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Gentle idea: ${widget.story.copingTip}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _restart,
                              icon: const Icon(Icons.replay_rounded),
                              label: const Text('Try a different choice'),
                            ),
                            FilledButton.icon(
                              onPressed: _openPlayer,
                              icon: const Icon(Icons.subtitles_outlined),
                              label: const Text('Watch subtitles'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_showCelebration)
            CelebrationOverlay(
              message: 'You finished the story! ⭐',
              reducedMotion: reducedMotion,
              onDone: () {
                if (mounted) setState(() => _showCelebration = false);
              },
            ),
        ],
      ),
    );
  }

  String _stepLabel() {
    if (_beat.isEnding) return 'Ending';
    if (_session.isStart) return 'Beginning';
    return 'Your choice';
  }

  void _goTo(String id) {
    setState(() => _session.goTo(id));
  }
}
