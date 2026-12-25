import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/emotion.dart';
import '../providers/motion_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/emotion_character.dart';
import '../widgets/premium_card.dart';

/// One round of the offline "Emotion Detective" activity.
class _Clue {
  const _Clue(this.emotion, this.situation);

  final EmotionId emotion;
  final String situation;
}

const List<_Clue> _clues = <_Clue>[
  _Clue(EmotionId.happiness, 'A friend shared a giggle and a big smile.'),
  _Clue(EmotionId.sadness, 'A favourite toy broke and tears came to their eyes.'),
  _Clue(EmotionId.anger, 'The block tower fell after a long afternoon of building.'),
  _Clue(EmotionId.fear, 'The room is new and dark, so they hold a grown-up\'s hand.'),
  _Clue(EmotionId.surprise, 'A wrapped box popped open with a paper butterfly!'),
  _Clue(EmotionId.excitement, 'Today is parade day and they cannot stop bouncing!'),
  _Clue(EmotionId.calmness, 'They sit by a quiet pond and breathe slowly.'),
  _Clue(EmotionId.loneliness, 'They wish a friend were nearby to play with.'),
];

/// Teaches children to notice drawn facial expressions and body cues.
/// Explicitly uses no camera, no photos and no facial recognition (Prompt 11).
class EmotionRecognitionScreen extends StatefulWidget {
  const EmotionRecognitionScreen({super.key});

  @override
  State<EmotionRecognitionScreen> createState() =>
      _EmotionRecognitionScreenState();
}

class _EmotionRecognitionScreenState extends State<EmotionRecognitionScreen> {
  late final List<_Clue> _rounds = _shuffledClues();
  int _index = 0;
  int _correct = 0;
  EmotionId? _picked;
  bool _finished = false;
  Timer? _feedbackTimer;

  List<_Clue> _shuffledClues() {
    final list = List<_Clue>.from(_clues);
    list.shuffle(Random(2026));
    return list;
  }

  List<EmotionId> _options(_Clue clue) {
    final others = EmotionId.values
        .where((e) => e != clue.emotion)
        .toList()
      ..shuffle(Random(_index + 17));
    final choices = <EmotionId>[clue.emotion, ...others.take(3)];
    choices.shuffle(Random(_index + 41));
    return choices;
  }

  void _answer(EmotionId choice) {
    if (_picked != null) return;
    final clue = _rounds[_index];
    final isRight = choice == clue.emotion;
    final isLast = _index + 1 >= _rounds.length;
    final progress = ProgressController.of(context);
    setState(() {
      _picked = choice;
      if (isRight) _correct++;
    });
    _feedbackTimer = Timer(const Duration(milliseconds: 900), () async {
      if (!mounted) return;
      if (isLast) {
        await progress.completeGame('emotion-detective');
        if (mounted) setState(() => _finished = true);
      } else {
        setState(() {
          _index++;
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
      _rounds
        ..clear()
        ..addAll(_shuffledClues());
      _index = 0;
      _correct = 0;
      _picked = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reducedMotion = MotionController.of(context).reducedMotion;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emotion Detective'),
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
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'No camera is used. Look at the drawn character and '
                      'the clue, then guess the feeling!',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_finished) ...[
                    PremiumCard(
                      color: const Color(0xFFFFF0D6),
                      reducedMotion: reducedMotion,
                      child: Column(
                        children: [
                          const Text('🕵️', style: TextStyle(fontSize: 56)),
                          const SizedBox(height: 8),
                          Text(
                            'You noticed $_correct of ${_rounds.length} feelings!',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Every feeling gives us a clue. Well done for '
                            'looking closely and earning 2 stars!',
                            textAlign: TextAlign.center,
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
                    ),
                  ] else ...[
                    Text(
                      'Clue ${_index + 1} of ${_rounds.length}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    PremiumCard(
                      color: _rounds[_index].emotion.softColor,
                      reducedMotion: reducedMotion,
                      child: Column(
                        children: [
                          EmotionCharacter(
                            emotion: _rounds[_index].emotion,
                            size: 140,
                            reducedMotion: reducedMotion,
                            semanticLabel: 'Drawn character showing a feeling',
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _rounds[_index].situation,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_picked != null) ...[
                      Card(
                        color: _picked == _rounds[_index].emotion
                            ? const Color(0xFFD9F2E6)
                            : const Color(0xFFFFF0D6),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            _picked == _rounds[_index].emotion
                                ? 'Yes! This is ${_rounds[_index].emotion.shortLabel}. '
                                    '${_rounds[_index].emotion.message}'
                                : 'Good try! This is '
                                    '${_rounds[_index].emotion.shortLabel}. '
                                    '${_rounds[_index].emotion.message}',
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    Text(
                      'Which feeling is it?',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final option in _options(_rounds[_index]))
                          ActionChip(
                            avatar: Text(option.emoji),
                            label: Text(option.shortLabel),
                            backgroundColor: option.softColor,
                            onPressed: _picked == null
                                ? () => _answer(option)
                                : null,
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
    );
  }
}
