import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/emotion.dart';
import '../providers/motion_controller.dart';
import '../providers/progress_controller.dart';
import '../widgets/emotion_character.dart';
import '../widgets/premium_card.dart';

/// Game 3: Feeling Memory (Prompt 12).
/// Matches each drawn emotion character with its name and emoji.
class FeelingMemoryGame extends StatefulWidget {
  const FeelingMemoryGame({super.key});

  @override
  State<FeelingMemoryGame> createState() => _FeelingMemoryGameState();
}

class _MemoryCard {
  const _MemoryCard(this.emotion, this.kind);

  final EmotionId emotion;
  final bool kind; // false = character, true = name/emoji
}

class _FeelingMemoryGameState extends State<FeelingMemoryGame> {
  static const List<EmotionId> _pairs = <EmotionId>[
    EmotionId.happiness,
    EmotionId.sadness,
    EmotionId.anger,
    EmotionId.calmness,
  ];

  late List<_MemoryCard> _deck = _buildDeck();
  final List<int> _flipped = <int>[];
  final Set<int> _matched = <int>{};
  int _moves = 0;
  bool _busy = false;
  Timer? _flipTimer;

  List<_MemoryCard> _buildDeck() {
    final cards = <_MemoryCard>[
      for (final emotion in _pairs) ...[
        _MemoryCard(emotion, false),
        _MemoryCard(emotion, true),
      ],
    ];
    cards.shuffle(Random(42));
    return cards;
  }

  void _flip(int index) {
    if (_busy || _matched.contains(index) || _flipped.contains(index)) {
      return;
    }
    setState(() => _flipped.add(index));
    if (_flipped.length < 2) return;

    final progress = ProgressController.of(context);
    final first = _deck[_flipped[0]];
    final second = _deck[_flipped[1]];
    setState(() {
      _busy = true;
      _moves++;
    });

    if (first.emotion == second.emotion && first.kind != second.kind) {
      setState(() {
        _matched.add(_flipped[0]);
        _matched.add(_flipped[1]);
        _flipped.clear();
        _busy = false;
      });
      if (_matched.length == _deck.length) {
        progress.completeGame('feeling-memory');
      }
      return;
    }

    _flipTimer = Timer(const Duration(milliseconds: 750), () {
      if (!mounted) return;
      setState(() {
        _flipped.clear();
        _busy = false;
      });
    });
  }

  @override
  void dispose() {
    _flipTimer?.cancel();
    super.dispose();
  }

  void _restart() {
    setState(() {
      _deck = _buildDeck();
      _flipped.clear();
      _matched.clear();
      _moves = 0;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reducedMotion = MotionController.of(context).reducedMotion;
    final complete = _matched.length == _deck.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Feeling Memory')),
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
                    'Match the character with its feeling name!',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pairs found: ${_matched.length ~/ 2} of ${_pairs.length} · '
                    'Turns: $_moves',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.82,
                    ),
                    itemCount: _deck.length,
                    itemBuilder: (context, index) {
                      final card = _deck[index];
                      final faceUp = _flipped.contains(index) ||
                          _matched.contains(index);
                      return Semantics(
                        button: true,
                        label: faceUp
                            ? '${card.emotion.label} ${card.kind ? 'name' : 'character'}'
                            : 'Hidden memory card ${index + 1}',
                        child: InkWell(
                          onTap: faceUp ? null : () => _flip(index),
                          borderRadius: BorderRadius.circular(18),
                          child: AnimatedSwitcher(
                            duration: reducedMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 200),
                            child: faceUp
                                ? Container(
                                    key: ValueKey('up-$index'),
                                    decoration: BoxDecoration(
                                      color: card.emotion.softColor,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: card.emotion.color,
                                        width: 2,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        if (!card.kind)
                                          EmotionCharacter(
                                            emotion: card.emotion,
                                            size: 52,
                                            reducedMotion: reducedMotion,
                                          )
                                        else
                                          Text(card.emotion.emoji,
                                              style: const TextStyle(
                                                  fontSize: 34)),
                                        if (card.kind) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            card.emotion.shortLabel,
                                            textAlign: TextAlign.center,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  )
                                : Container(
                                    key: ValueKey('down-$index'),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: const Center(
                                      child: Text('🌈',
                                          style: TextStyle(fontSize: 32)),
                                    ),
                                  ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (complete) ...[
                    const SizedBox(height: 18),
                    PremiumCard(
                      color: const Color(0xFFFFF0D6),
                      reducedMotion: reducedMotion,
                      child: Column(
                        children: [
                          Text(
                            'You found every pair in  turns! ⭐',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: _restart,
                            icon: const Icon(Icons.replay_rounded),
                            label: const Text('Play again'),
                          ),
                        ],
                      ),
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
