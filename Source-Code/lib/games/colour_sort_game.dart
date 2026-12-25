import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/emotion.dart';
import '../providers/motion_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/emotion_character.dart';
import '../widgets/premium_card.dart';

/// Game 2: Colour Sorter (Prompt 12).
/// Sorts feeling colours into friendly energy groups — never into "good" or
/// "bad", because every feeling is welcome.
class ColourSortGame extends StatefulWidget {
  const ColourSortGame({super.key});

  @override
  State<ColourSortGame> createState() => _ColourSortGameState();
}

enum _Group { bright, soft, bold }

extension on _Group {
  String get label => switch (this) {
        _Group.bright => 'Bright & lively',
        _Group.soft => 'Soft & quiet',
        _Group.bold => 'Big & bold',
      };

  String get emoji => switch (this) {
        _Group.bright => '☀️',
        _Group.soft => '🌿',
        _Group.bold => '🌋',
      };
}

_Group _groupOf(EmotionId emotion) => switch (emotion) {
      EmotionId.happiness => _Group.bright,
      EmotionId.excitement => _Group.bright,
      EmotionId.surprise => _Group.bright,
      EmotionId.sadness => _Group.soft,
      EmotionId.calmness => _Group.soft,
      EmotionId.loneliness => _Group.soft,
      EmotionId.anger => _Group.bold,
      EmotionId.fear => _Group.bold,
    };

const List<EmotionId> _cards = <EmotionId>[
  EmotionId.happiness,
  EmotionId.calmness,
  EmotionId.anger,
  EmotionId.excitement,
  EmotionId.sadness,
  EmotionId.fear,
];

class _ColourSortGameState extends State<ColourSortGame> {
  int _index = 0;
  int _score = 0;
  _Group? _picked;
  bool _done = false;
  Timer? _feedbackTimer;

  void _sort(_Group group) {
    if (_picked != null) return;
    final progress = ProgressController.of(context);
    final right = group == _groupOf(_cards[_index]);
    final isLast = _index + 1 >= _cards.length;
    setState(() {
      _picked = group;
      if (right) _score++;
    });
    _feedbackTimer = Timer(const Duration(milliseconds: 800), () async {
      if (!mounted) return;
      if (isLast) {
        await progress.completeGame('colour-sorter');
        if (mounted) setState(() => _done = true);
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
      _index = 0;
      _score = 0;
      _picked = null;
      _done = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reducedMotion = MotionController.of(context).reducedMotion;
    final card = _cards[_index];

    return Scaffold(
      appBar: AppBar(title: const Text('Colour Sorter')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              child: _done
                  ? PremiumCard(
                      color: const Color(0xFFE8E6FB),
                      reducedMotion: reducedMotion,
                      child: Column(
                        children: [
                          const Text('🎨', style: TextStyle(fontSize: 56)),
                          const SizedBox(height: 8),
                          Text(
                            'You sorted $_score of ${_cards.length} colours!',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'All colours belong — some feel bright, some soft, '
                            'and some feel big and bold. +2 stars!',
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
                          'Card ${_index + 1} of ${_cards.length}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Which energy group feels like this colour?',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 14),
                        PremiumCard(
                          color: card.softColor,
                          reducedMotion: reducedMotion,
                          child: Column(
                            children: [
                              EmotionCharacter(
                                emotion: card,
                                size: 120,
                                reducedMotion: reducedMotion,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${card.label} · ${card.colorName}',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (_picked != null) ...[
                          Text(
                            _picked == _groupOf(card)
                                ? 'Yes!  fits . ⭐'
                                : 'This one fits ${_groupOf(card).label}. '
                                    '${card.message}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final group in _Group.values)
                              ActionChip(
                                avatar: Text(group.emoji),
                                label: Text(group.label),
                                onPressed: _picked == null
                                    ? () => _sort(group)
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
