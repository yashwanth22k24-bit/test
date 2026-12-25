import 'package:material_ui/material_ui.dart';

import '../data/stories.dart';
import '../models/feeling.dart';
import '../providers/motion_controller.dart';
import '../widgets/animated_scene.dart';

/// Three-scene animated story player with a coping tip for each feeling.
class StoryScreen extends StatefulWidget {
  const StoryScreen({
    super.key,
    this.feeling = Feeling.joy,
    this.onFeelingChanged,
    this.onOpenCalm,
    this.onOpenLibrary,
  });

  final Feeling feeling;
  final ValueChanged<Feeling>? onFeelingChanged;
  final VoidCallback? onOpenCalm;
  final VoidCallback? onOpenLibrary;

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  int _scene = 0;
  bool _showTip = false;

  void _selectFeeling(Feeling feeling) {
    widget.onFeelingChanged?.call(feeling);
    setState(() {
      _scene = 0;
      _showTip = false;
    });
  }

  void _advance(int sceneCount) {
    setState(() {
      if (_scene < sceneCount - 1) {
        _scene++;
      } else {
        _showTip = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final story = stories[widget.feeling]!;
    final scene = story.scenes[_scene];
    final reducedMotion = MotionController.of(context).reducedMotion;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Short Stories',
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Watch a tiny tale about your feeling.',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 18),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final feeling in Feeling.values) ...[
                  ChoiceChip(
                    avatar: Text(feeling.emoji),
                    label: Text(feeling.label),
                    selected: feeling == widget.feeling,
                    selectedColor: feeling.color.withValues(alpha: 0.35),
                    onSelected: (_) => _selectFeeling(feeling),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            story.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < story.scenes.length; i++) ...[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  width: i == _scene ? 28 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: i == _scene
                        ? widget.feeling.color
                        : theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                if (i < story.scenes.length - 1) const SizedBox(width: 6),
              ],
              const Spacer(),
              Text(
                'Scene ${_scene + 1} of ${story.scenes.length}',
                style: theme.textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            color: widget.feeling.color.withValues(alpha: 0.14),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                children: [
                  AnimatedSwitcher(
                    duration: reducedMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 360),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(scale: animation, child: child),
                    ),
                    child: AnimatedScene(
                      key: ValueKey('${widget.feeling.name}-$_scene'),
                      feeling: widget.feeling,
                      emoji: scene.emoji,
                      reducedMotion: reducedMotion,
                    ),
                  ),
                  Text(
                    scene.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    scene.caption,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (!_showTip)
            FilledButton.icon(
              onPressed: () => _advance(story.scenes.length),
              icon: const Icon(Icons.arrow_forward),
              label: Text(
                _scene < story.scenes.length - 1
                    ? 'Next scene'
                    : 'See a coping tip',
              ),
            )
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('??', style: TextStyle(fontSize: 30)),
                        const SizedBox(width: 10),
                        Text(
                          'A gentle idea',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(story.copingTip, style: theme.textTheme.bodyLarge),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                if (widget.onOpenCalm != null)
                  FilledButton.icon(
                    onPressed: widget.onOpenCalm,
                    icon: const Icon(Icons.self_improvement),
                    label: const Text('Try a calm activity'),
                  ),
                OutlinedButton.icon(
                  onPressed: () => setState(() {
                    _scene = 0;
                    _showTip = false;
                  }),
                  icon: const Icon(Icons.replay),
                  label: const Text('Read again'),
                ),
              ],
            ),
          ],
          if (widget.onOpenLibrary != null) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: widget.onOpenLibrary,
              icon: const Icon(Icons.library_books_outlined),
              label: const Text('Explore story library'),
            ),
          ],
        ],
      ),
    );
  }
}
