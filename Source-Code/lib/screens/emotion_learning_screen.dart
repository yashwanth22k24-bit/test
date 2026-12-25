import 'package:material_ui/material_ui.dart';

import '../data/emotion_learning.dart';
import '../models/emotion.dart';
import '../providers/motion_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/emotion_character.dart';
import '../widgets/premium_card.dart';

/// Child-friendly everyday emotion lessons and a gentle recognition activity.
/// Educational only: names feelings and offers practical coping ideas without
/// any diagnosis, camera use or clinical language.
class EmotionLearningScreen extends StatefulWidget {
  const EmotionLearningScreen({super.key});

  @override
  State<EmotionLearningScreen> createState() => _EmotionLearningScreenState();
}

class _EmotionLearningScreenState extends State<EmotionLearningScreen> {
  int _section = 0; // 0 = everyday cards, 1 = spot the feeling
  int _lessonIndex = 0;
  int _roundIndex = 0;
  int _correct = 0;
  EmotionId? _picked;
  bool _finished = false;

  static const List<EmotionId> _coreEmotions = <EmotionId>[
    EmotionId.happiness,
    EmotionId.sadness,
    EmotionId.anger,
    EmotionId.fear,
    EmotionId.surprise,
    EmotionId.calmness,
  ];

  late final List<EmotionLesson> _lessons = kEmotionLessons
      .where((lesson) => _coreEmotions.contains(lesson.emotion))
      .toList();
  late final List<EmotionRecognitionRound> _rounds = buildRecognitionRounds();

  EmotionLesson get _lesson => _lessons[_lessonIndex];
  EmotionRecognitionRound get _round => _rounds[_roundIndex];

  void _selectRound(EmotionId choice) {
    if (_picked != null) return;
    final right = choice == _round.answer;
    setState(() {
      _picked = choice;
      if (right) _correct++;
    });
  }

  Future<void> _nextRound() async {
    if (_roundIndex + 1 >= _rounds.length) {
      await ProgressController.of(context).completeGame('everyday-feelings');
      if (mounted) setState(() => _finished = true);
      return;
    }
    setState(() {
      _roundIndex++;
      _picked = null;
    });
  }

  void _restartQuiz() {
    setState(() {
      _roundIndex = 0;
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
        title: const Text('Everyday Feelings'),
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
                  Text(
                    'Feelings in everyday moments',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'All feelings are welcome. These ideas help children '
                    'notice feelings and choose gentle next steps.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    children: [
                      ActionChip(
                        label: const Text('Feeling cards'),
                        backgroundColor: _section == 0
                            ? theme.colorScheme.primaryContainer
                            : null,
                        onPressed: () => setState(() => _section = 0),
                      ),
                      ActionChip(
                        label: const Text('Spot the feeling'),
                        backgroundColor: _section == 1
                            ? theme.colorScheme.primaryContainer
                            : null,
                        onPressed: () => setState(() => _section = 1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_section == 0) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < _lessons.length; i++)
                          ChoiceChip(
                            avatar: Text(_lessons[i].emotion.emoji),
                            label: Text(_lessons[i].emotion.shortLabel),
                            selected: _lessonIndex == i,
                            backgroundColor: _lessons[i].emotion.softColor,
                            onSelected: (_) =>
                                setState(() => _lessonIndex = i),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    PremiumCard(
                      color: _lesson.emotion.softColor,
                      reducedMotion: reducedMotion,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Column(
                              children: [
                                EmotionCharacter(
                                  emotion: _lesson.emotion,
                                  size: 116,
                                  reducedMotion: reducedMotion,
                                  semanticLabel:
                                      '${_lesson.title} character',
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${_lesson.emotion.emoji} ${_lesson.title} '
                                  '· ${_lesson.emotion.colorName}',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _lesson.emotion.message,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Everyday examples',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          for (final situation in _lesson.situations) ...[
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(situation.text,
                                        style: theme.textTheme.bodyLarge),
                                    const SizedBox(height: 4),
                                    Text(
                                      situation.feeling,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                          ],
                          const SizedBox(height: 10),
                          Text(
                            'Gentle ideas to try',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          for (final idea in _lesson.copingIdeas)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.auto_awesome_outlined, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      idea.text,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            '💛 ${_lesson.positiveFeedback}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _lessonIndex > 0
                              ? () => setState(() => _lessonIndex--)
                              : null,
                          icon: const Icon(Icons.chevron_left_rounded),
                          label: const Text('Previous'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _lessonIndex + 1 < _lessons.length
                              ? () => setState(() => _lessonIndex++)
                              : null,
                          label: const Text('Next'),
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                  ] else ...[
                    if (_finished) ...[
                      PremiumCard(
                        color: const Color(0xFFFFF0D6),
                        reducedMotion: reducedMotion,
                        child: Column(
                          children: [
                            const Text('🌟', style: TextStyle(fontSize: 52)),
                            const SizedBox(height: 8),
                            Text(
                              'You spotted $_correct of ${_rounds.length} '
                              'everyday feelings!',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Every feeling has a name and a gentle way to '
                              'care for it. You earned 2 stars!',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: _restartQuiz,
                              icon: const Icon(Icons.replay_rounded),
                              label: const Text('Play again'),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Text(
                        'Situation ${_roundIndex + 1} of ${_rounds.length}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      PremiumCard(
                        color: _round.answer.softColor,
                        reducedMotion: reducedMotion,
                        child: Column(
                          children: [
                            const Text('💬', style: TextStyle(fontSize: 44)),
                            const SizedBox(height: 8),
                            Text(
                              _round.situation.text,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_picked != null) ...[
                        Card(
                          color: _picked == _round.answer
                              ? const Color(0xFFD9F2E6)
                              : const Color(0xFFFFF0D6),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _picked == _round.answer
                                      ? 'Yes! This is ${_round.answer.shortLabel}.'
                                      : 'Good try! This is '
                                          '${_round.answer.shortLabel}.',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _round.situation.feeling,
                                  style: theme.textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 10),
                                FilledButton.icon(
                                  onPressed: _nextRound,
                                  icon: const Icon(Icons.arrow_forward_rounded),
                                  label: Text(
                                    _roundIndex + 1 >= _rounds.length
                                        ? 'Finish'
                                        : 'Next situation',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ] else ...[
                        Text(
                          'Which feeling fits this moment?',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final option in _round.options)
                              ActionChip(
                                avatar: Text(option.emoji),
                                label: Text(option.shortLabel),
                                backgroundColor: option.softColor,
                                onPressed: () => _selectRound(option),
                              ),
                          ],
                        ),
                      ],
                    ],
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
