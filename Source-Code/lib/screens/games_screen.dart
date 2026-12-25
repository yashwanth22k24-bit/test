import 'package:material_ui/material_ui.dart';

import '../games/colour_sort_game.dart';
import '../games/feeling_memory_game.dart';
import '../games/match_feeling_game.dart';
import '../providers/motion_controller.dart';
import '../providers/progress_controller.dart';
import '../screens/quiz_screen.dart';
import '../widgets/premium_card.dart';
import 'emotion_learning_screen.dart';
import 'emotion_recognition_screen.dart';

/// Offline games hub with five gentle feeling activities (Prompts 11–12 & 20).
class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reducedMotion = MotionController.of(context).reducedMotion;
    final snapshot = ProgressController.of(context).snapshot;
    final completed = snapshot.completedGames;
    final quizzes = snapshot.completedQuizzes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Feeling Games'),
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
                    'Play and learn about feelings',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'No scores to worry about — every game is a chance to '
                    'notice colours and expressions, and earn stars.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  _GameCard(
                    emoji: '🎯',
                    title: 'Match the Feeling',
                    subtitle: 'Find the feeling that fits the character and clue',
                    color: const Color(0xFFFCE4D6),
                    done: completed.contains('match-feeling'),
                    reducedMotion: reducedMotion,
                    onTap: () => _push(context, const MatchFeelingGame()),
                  ),
                  const SizedBox(height: 12),
                  _GameCard(
                    emoji: '🎨',
                    title: 'Colour Sorter',
                    subtitle: 'Sort feeling colours by their gentle energy',
                    color: const Color(0xFFE8E6FB),
                    done: completed.contains('colour-sorter'),
                    reducedMotion: reducedMotion,
                    onTap: () => _push(context, const ColourSortGame()),
                  ),
                  const SizedBox(height: 12),
                  _GameCard(
                    emoji: '🃏',
                    title: 'Feeling Memory',
                    subtitle: 'Pair each drawn character with its feeling name',
                    color: const Color(0xFFD9F2E6),
                    done: completed.contains('feeling-memory'),
                    reducedMotion: reducedMotion,
                    onTap: () => _push(context, const FeelingMemoryGame()),
                  ),
                  const SizedBox(height: 12),
                  _GameCard(
                    emoji: '🕵️',
                    title: 'Emotion Detective',
                    subtitle: 'Guess feelings from drawn clues — no camera used',
                    color: const Color(0xFFFFF0D6),
                    done: completed.contains('emotion-detective'),
                    reducedMotion: reducedMotion,
                    onTap: () =>
                        _push(context, const EmotionRecognitionScreen()),
                  ),
                  const SizedBox(height: 12),
                  _GameCard(
                    emoji: '❓',
                    title: 'Feelings Quiz',
                    subtitle: 'Eight gentle questions about feelings and coping',
                    color: const Color(0xFFE3F1FF),
                    done: quizzes.contains('feelings-quiz'),
                    reducedMotion: reducedMotion,
                    onTap: () => _push(context, const QuizScreen()),
                  ),
                  const SizedBox(height: 12),
                  _GameCard(
                    emoji: '🌈',
                    title: 'Everyday Feelings',
                    subtitle: 'Real-life moments, coping ideas and feeling clues',
                    color: const Color(0xFFF2E8FF),
                    done: completed.contains('everyday-feelings'),
                    reducedMotion: reducedMotion,
                    onTap: () =>
                        _push(context, const EmotionLearningScreen()),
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

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.done,
    required this.reducedMotion,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final bool done;
  final bool reducedMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PremiumCard(
      color: color,
      reducedMotion: reducedMotion,
      onTap: onTap,
      semanticLabel: title,
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 32)),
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
                if (done)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '⭐ Played',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
