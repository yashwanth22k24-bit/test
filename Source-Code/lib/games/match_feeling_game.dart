import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/emotion.dart';
import '../providers/motion_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/emotion_character.dart';
import '../widgets/premium_card.dart';

/// Game 1: Match the Feeling (Prompt 12).
/// Identify the emotion shown by a drawn character and its short scenario.
class MatchFeelingGame extends StatefulWidget {
  const MatchFeelingGame({super.key});

  @override
  State<MatchFeelingGame> createState() => _MatchFeelingGameState();
}

class _MatchFeelingGameState extends State<MatchFeelingGame> {
  static const List<EmotionId> _targets = <EmotionId>[
    EmotionId.happiness,
    EmotionId.sadness,
    EmotionId.anger,
    EmotionId.fear,
    EmotionId.calmness,
  ];

  int _round = 0;
  int _score = 0;
  EmotionId? _picked;
  bool _done = false;
  Timer? _feedbackTimer;

  EmotionId get _target => _targets[_round];

  List<EmotionId> _options() {
    final others = EmotionId.values.where((e) => e != _target).toList()
      ..shuffle(Random(_round + 7));
    final options = <EmotionId>[_target, ...others.take(3)];
    options.shuffle(Random(_round + 29));
    return options;
  }

  void _choose(EmotionId choice) {
    if (_picked != null) return;
    final progress = ProgressController.of(context);
    final isLast = _round + 1 >= _targets.length;
    setState(() {
      _picked = choice;
      if (choice == _target) _score++;
    });
    _feedbackTimer = Timer(const Duration(milliseconds: 800), () async {
      if (!mounted) return;
      if (isLast) {
        await progress.completeGame('match-feeling');
        if (mounted) setState(() => _done = true);
      } else {
        setState(() {
          _round++;
          _picked = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    super.dispose();
  }

  void _restart() {
    setState(() {
      _round = 0;
      _score = 0;
      _picked = null;
      _done = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reducedMotion = MotionController.of(context).reducedMotion;

    return Scaffold(
      appBar: AppBar(title: const Text('Match the Feeling')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              child: _done
                  ? PremiumCard(
                      color: const Color(0xFFFFF0D6),
                      reducedMotion: reducedMotion,
                      child: Column(
                        children: [
                          const Text('🎯', style: TextStyle(fontSize: 56)),
                          const SizedBox(height: 8),
                          Text(
                            'You matched $_score of ${_targets.length} feelings!',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Nice noticing! You earned 2 stars.',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _restart,
                            icon: const Icon(Icons.replay_rounded),
                            label: const Text('Play again'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Round ${_round + 1} of ${_targets.length}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        PremiumCard(
                          color: _target.softColor,
                          reducedMotion: reducedMotion,
                          child: Column(
                            children: [
                              EmotionCharacter(
                                emotion: _target,
                                size: 130,
                                reducedMotion: reducedMotion,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _target.message,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_picked != null) ...[
                          Text(
                            _picked == _target
                                ? 'Yes! That is . ⭐'
                                : 'This one is ${_target.label}. ${_target.message}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Text(
                          'Tap the matching feeling:',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final option in _options())
                              ActionChip(
                                avatar: Text(option.emoji),
                                label: Text(option.label),
                                backgroundColor: option.softColor,
                                onPressed: _picked == null
                                    ? () => _choose(option)
                                    : null,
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
  }
}
