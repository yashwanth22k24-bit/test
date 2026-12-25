import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/feeling.dart';

/// Looping, asset-free animated illustration for story scenes and calm activities.
class AnimatedScene extends StatefulWidget {
  const AnimatedScene({
    super.key,
    required this.feeling,
    required this.emoji,
    this.height = 220,
    this.playing = true,
    this.reducedMotion = false,
  });

  final Feeling feeling;
  final String emoji;
  final double height;
  final bool playing;
  final bool reducedMotion;

  @override
  State<AnimatedScene> createState() => _AnimatedSceneState();
}

class _AnimatedSceneState extends State<AnimatedScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void initState() {
    super.initState();
    if (widget.playing && !widget.reducedMotion) {
      _controller.repeat(reverse: true);
    } else {
      _controller.value = 0.5;
    }
  }

  @override
  void didUpdateWidget(AnimatedScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing != oldWidget.playing ||
        widget.reducedMotion != oldWidget.reducedMotion) {
      if (widget.playing && !widget.reducedMotion) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
        _controller.value = 0.5;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final wave = math.sin(t * math.pi * 2);
        return SizedBox(
          height: widget.height,
          child: Center(
            child: switch (widget.feeling) {
              Feeling.joy => _joyScene(t, wave),
              Feeling.anger => _angerScene(t, wave),
              Feeling.fear => _fearScene(wave),
              Feeling.sadness => _sadnessScene(t),
            },
          ),
        );
      },
    );
  }

  Widget _joyScene(double t, double wave) => Stack(
    alignment: Alignment.center,
    children: [
      Transform.rotate(
        angle: t * 0.6,
        child: Text('🌞', style: TextStyle(fontSize: 130 + wave * 8)),
      ),
      Transform.translate(
        offset: Offset(0, -14 * wave),
        child: Text(widget.emoji, style: const TextStyle(fontSize: 72)),
      ),
    ],
  );

  Widget _angerScene(double t, double wave) => Stack(
    alignment: Alignment.center,
    children: [
      Transform.scale(
        scale: 1 + 0.06 * wave,
        child: Container(
          width: 170,
          height: 170,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Feeling.anger.color.withValues(alpha: 0.22),
          ),
        ),
      ),
      Text(widget.emoji, style: const TextStyle(fontSize: 84)),
      for (var i = 0; i < 3; i++)
        Positioned(
          left: 44 + i * 42,
          top: 8 - (((t + i / 3) % 1) * 34),
          child: Opacity(
            opacity: 0.35 + 0.45 * (1 - ((t + i / 3) % 1)),
            child: const Text('💨', style: TextStyle(fontSize: 26)),
          ),
        ),
    ],
  );

  Widget _fearScene(double wave) => Stack(
    alignment: Alignment.center,
    children: [
      Transform.translate(
        offset: Offset(0, -16 * wave),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.emoji, style: const TextStyle(fontSize: 86)),
            Container(width: 2, height: 46, color: Colors.grey.shade500),
          ],
        ),
      ),
      const Positioned(
        left: 40,
        top: 50,
        child: Text('✨', style: TextStyle(fontSize: 24)),
      ),
      const Positioned(
        right: 36,
        bottom: 40,
        child: Text('⭐', style: TextStyle(fontSize: 22)),
      ),
    ],
  );

  Widget _sadnessScene(double t) {
    final theme = Theme.of(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 12,
          child: Transform.translate(
            offset: Offset(10 * math.sin(t * math.pi * 2), 0),
            child: Text(widget.emoji, style: const TextStyle(fontSize: 84)),
          ),
        ),
        for (var i = 0; i < 4; i++)
          Positioned(
            left: 62 + i * 34,
            bottom: 8 + (((t + i / 4) % 1) * 86),
            child: Opacity(
              opacity: 0.35 + 0.5 * (1 - ((t + i / 4) % 1)),
              child: Icon(
                Icons.water_drop_rounded,
                size: 20,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
      ],
    );
  }
}
