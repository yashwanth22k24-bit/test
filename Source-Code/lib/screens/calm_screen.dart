import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/stories.dart';
import '../models/feeling.dart';
import '../providers/mood_controller.dart';
import '../widgets/animated_scene.dart';

/// Guided breathing activity that helps a child settle a big feeling.
class CalmScreen extends StatefulWidget {
  const CalmScreen({super.key, this.feeling = Feeling.joy});

  final Feeling feeling;

  @override
  State<CalmScreen> createState() => _CalmScreenState();
}

class _CalmScreenState extends State<CalmScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );
  Timer? _cycleTimer;
  bool _running = false;
  int _cycles = 0;
  bool _completed = false;

  @override
  void dispose() {
    _cycleTimer?.cancel();
    _breath.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_running) {
      _cycleTimer?.cancel();
      _breath.stop();
      setState(() => _running = false);
      return;
    }
    _breath.repeat();
    _cycleTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (!mounted) return;
      setState(() => _cycles++);
    });
    setState(() {
      _running = true;
      _completed = false;
    });
  }

  Future<void> _finish() async {
    _cycleTimer?.cancel();
    _breath.stop();
    final controller = MoodController.of(context);
    final entry = controller.entries.isNotEmpty
        ? controller.entries.last
        : null;
    if (entry != null && !entry.activityCompleted) {
      await controller.markActivityDone(entry.id);
    }
    if (!mounted) return;
    setState(() {
      _running = false;
      _completed = true;
    });
  }

  String get _phase {
    final value = _breath.value;
    if (!_running) return 'Ready when you are';
    if (value < 0.5) return 'Breathe in…';
    return 'Breathe out…';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final story = stories[widget.feeling]!;
    final controller = MoodController.of(context);
    final latestDone =
        controller.entries.isNotEmpty &&
        controller.entries.last.activityCompleted;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Calm Corner',
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Slow down together with ${widget.feeling.label.toLowerCase()}',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 18),
          Card(
            color: widget.feeling.color.withValues(alpha: 0.14),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                children: [
                  AnimatedScene(
                    feeling: widget.feeling,
                    emoji: story.scenes.first.emoji,
                    height: 130,
                    playing: _running,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Balloon breathing',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    story.copingTip,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _breath,
                    builder: (context, _) {
                      final t = _breath.value;
                      final scale = _running ? 0.78 + 0.38 * t : 0.9;
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 132,
                          height: 132,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.feeling.color.withValues(alpha: 0.35),
                            border: Border.all(
                              color: widget.feeling.color,
                              width: 3,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '🎈',
                            style: const TextStyle(fontSize: 54),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _phase,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Breaths completed: $_cycles',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _toggle,
            icon: Icon(
              _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
            ),
            label: Text(_running ? 'Pause breathing' : 'Start breathing'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _finish,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('I did it!'),
          ),
          if (_completed || latestDone) ...[
            const SizedBox(height: 14),
            Text(
              'Nice work! Your calm activity is saved for your parent.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
