import 'package:material_ui/material_ui.dart';

import '../models/quiz.dart';
import '../providers/motion_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/celebration_overlay.dart';
import '../widgets/premium_card.dart';

/// Friendly feelings quiz with gentle explanations and stars (Prompt 20).
/// This is a learning game, not a psychological assessment.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int _score = 0;
  int? _picked;
  bool _finished = false;
  bool _showCelebration = false;

  Future<void> _answer(int option) async {
    if (_picked != null) return;
    final isRight = option == kQuizQuestions[_index].answerIndex;
    final progress = ProgressController.of(context);
    setState(() {
      _picked = option;
      if (isRight) _score++;
    });
    if (!mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    if (_index + 1 >= kQuizQuestions.length) {
      await progress.completeQuiz('feelings-quiz');
      if (!mounted) return;
      setState(() {
        _finished = true;
        _showCelebration = true;
      });
    } else {
      setState(() {
        _index++;
        _picked = null;
      });
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _picked = null;
      _finished = false;
      _showCelebration = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reducedMotion = MotionController.of(context).reducedMotion;
    final question = kQuizQuestions[_index];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Feelings Quiz'),
        leading: const BackButton(),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                  child: _finished
                      ? PremiumCard(
                          color: const Color(0xFFFFF0D6),
                          reducedMotion: reducedMotion,
                          child: Column(
                            children: [
                              const Text('🏆', style: TextStyle(fontSize: 56)),
                              const SizedBox(height: 8),
                              Text(
                                'You got $_score of ${kQuizQuestions.length}!',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'You learned about all eight feelings and '
                                'earned 2 stars. Well done, feelings explorer!',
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
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'A little quiz about feelings',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'This is just for fun and learning ? there are '
                              'no right or wrong feelings.',
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Question ${_index + 1} of ${kQuizQuestions.length}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 10),
                            PremiumCard(
                              color: const Color(0xFFE8E6FB),
                              reducedMotion: reducedMotion,
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    question.prompt,
                                    style: theme.textTheme.titleLarge
                                        ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  for (var i = 0;
                                      i < question.options.length;
                                      i++) ...[
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 8),
                                      child: _QuizOption(
                                        label: question.options[i],
                                        picked: _picked == i,
                                        correct:
                                            i == question.answerIndex,
                                        answered: _picked != null,
                                        onTap: () => _answer(i),
                                      ),
                                    ),
                                  ],
                                  if (_picked != null) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      question.explanation,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
            if (_showCelebration)
              CelebrationOverlay(
                message: 'You finished the quiz! ?',
                reducedMotion: reducedMotion,
                onDone: () {
                  if (mounted) setState(() => _showCelebration = false);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _QuizOption extends StatelessWidget {
  const _QuizOption({
    required this.label,
    required this.picked,
    required this.correct,
    required this.answered,
    required this.onTap,
  });

  final String label;
  final bool picked;
  final bool correct;
  final bool answered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = answered
        ? correct
            ? const Color(0xFFD9F2E6)
            : picked
                ? const Color(0xFFFFF0D6)
                : null
        : null;
    return FilledButton.tonal(
      style: FilledButton.styleFrom(
        backgroundColor: color,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      onPressed: answered ? null : onTap,
      child: Row(
        children: [
          Expanded(child: Text(label, textAlign: TextAlign.left)),
          if (answered && correct) const Text('?'),
        ],
      ),
    );
  }
}
