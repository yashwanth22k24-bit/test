import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/emotion.dart';
import 'emotion_character.dart';

/// Asset-free, lightweight cartoon story backdrop drawn with a single
/// [CustomPainter] so Android stays smooth. All motion is driven by one
/// controller that is stopped when [playing] is false or [reducedMotion] is on.
class StorySceneVisual extends StatefulWidget {
  const StorySceneVisual({
    super.key,
    required this.emotion,
    required this.beatId,
    this.title,
    this.emoji,
    this.height = 210,
    this.playing = true,
    this.reducedMotion = false,
    this.characterMood = CharacterMood.talking,
  });

  final EmotionId emotion;
  final String beatId;
  final String? title;
  final String? emoji;
  final double height;
  final bool playing;
  final bool reducedMotion;
  final CharacterMood characterMood;

  @override
  State<StorySceneVisual> createState() => _StorySceneVisualState();
}

class _StorySceneVisualState extends State<StorySceneVisual>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );

  bool get _animate => widget.playing && !widget.reducedMotion;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(StorySceneVisual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_animate != (oldWidget.playing && !oldWidget.reducedMotion) ||
        widget.emotion != oldWidget.emotion) {
      _sync();
    }
  }

  void _sync() {
    if (_animate) {
      _controller
        ..value = 0
        ..repeat(count: 4);
    } else {
      _controller.stop();
      _controller.value = 0.35;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: widget.reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 360),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: widget.reducedMotion
            ? child
            : SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        key: ValueKey<String>('${widget.emotion.name}:${widget.beatId}'),
        builder: (context, _) {
          final t = _animate ? _controller.value : 0.35;
          return ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: widget.height,
              width: double.infinity,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _StoryBackdropPainter(
                        emotion: widget.emotion,
                        t: t,
                        animate: _animate,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    child: EmotionCharacter(
                      emotion: widget.emotion,
                      size: math.min(widget.height * 0.68, 136),
                      mood: widget.reducedMotion || !widget.playing
                          ? CharacterMood.expressive
                          : widget.characterMood,
                      playing: widget.playing,
                      reducedMotion: widget.reducedMotion,
                      semanticLabel: '${widget.emotion.shortLabel} story character',
                    ),
                  ),
                  if (widget.emoji != null && widget.emoji!.isNotEmpty)
                    Positioned(
                      top: 12,
                      right: 16,
                      child: Text(
                        widget.emoji!,
                        style: const TextStyle(fontSize: 34),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StoryBackdropPainter extends CustomPainter {
  _StoryBackdropPainter({
    required this.emotion,
    required this.t,
    required this.animate,
  });

  final EmotionId emotion;
  final double t;
  final bool animate;

  Color get _skyTop => Color.lerp(emotion.softColor, Colors.white, 0.55)!;
  Color get _skyBottom => Color.lerp(emotion.color, Colors.white, 0.72)!;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[_skyTop, _skyBottom],
        ).createShader(Offset.zero & size),
    );

    final wave = math.sin(t * math.pi * 2);
    final drift = animate ? t * w * 0.25 : w * 0.04;

    // Sun / moon glow.
    final sunCenter = Offset(w * 0.76, h * 0.24);
    final glowRadius = h * (0.24 + 0.025 * wave);
    canvas.drawCircle(
      sunCenter,
      glowRadius,
      Paint()..color = Colors.white.withValues(alpha: 0.30),
    );
    canvas.drawCircle(
      sunCenter,
      glowRadius * 0.55,
      Paint()..color = Color.lerp(emotion.color, Colors.white, 0.25)!,
    );

    // Soft drifting clouds.
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.65);
    for (var i = 0; i < 3; i++) {
      final cx = ((drift * (0.7 + i * 0.3) + i * w * 0.42) % (w + 90)) - 45;
      final cy = h * (0.16 + i * 0.10);
      final r = h * (0.055 + i * 0.012);
      canvas.drawCircle(Offset(cx, cy), r, cloudPaint);
      canvas.drawCircle(Offset(cx + r * 0.9, cy + r * 0.15), r * 0.8, cloudPaint);
      canvas.drawCircle(Offset(cx - r * 0.8, cy + r * 0.2), r * 0.7, cloudPaint);
    }

    // Rolling hills.
    final hillBack = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.74)
      ..quadraticBezierTo(w * 0.25, h * 0.62, w * 0.52, h * 0.76)
      ..quadraticBezierTo(w * 0.78, h * 0.88, w, h * 0.70)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      hillBack,
      Paint()..color = Color.lerp(emotion.color, Colors.white, 0.55)!,
    );
    final hillFront = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.86)
      ..quadraticBezierTo(w * 0.30, h * 0.78, w * 0.62, h * 0.88)
      ..quadraticBezierTo(w * 0.85, h * 0.94, w, h * 0.84)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      hillFront,
      Paint()..color = Color.lerp(emotion.color, Colors.white, 0.35)!,
    );

    _paintEmotionProps(canvas, w, h, wave);
  }

  void _paintEmotionProps(Canvas canvas, double w, double h, double wave) {
    switch (emotion) {
      case EmotionId.happiness:
      case EmotionId.excitement:
        final ray = Paint()
          ..color = Colors.white.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
        final center = Offset(w * 0.76, h * 0.24);
        for (var i = 0; i < 6; i++) {
          final angle = i * math.pi / 3 + (animate ? t * math.pi * 0.4 : 0);
          final inner = h * (0.15 + 0.012 * wave);
          final outer = h * (0.20 + 0.025 * wave);
          canvas.drawLine(
            center + Offset(math.cos(angle) * inner, math.sin(angle) * inner),
            center + Offset(math.cos(angle) * outer, math.sin(angle) * outer),
            ray,
          );
        }
        break;
      case EmotionId.sadness:
      case EmotionId.loneliness:
        final drop = Paint()..color = const Color(0xAA8AD2FF);
        for (var i = 0; i < 6; i++) {
          final phase = ((t + i / 6) % 1);
          canvas.drawCircle(
            Offset(w * (0.12 + i * 0.15), h * (0.08 + phase * 0.62)),
            2.5,
            drop,
          );
        }
        break;
      case EmotionId.anger:
        final steam = Paint()
          ..color = const Color(0xAAFFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 3; i++) {
          final phase = ((t + i / 3) % 1);
          final x = w * (0.2 + i * 0.3);
          canvas.drawLine(
            Offset(x, h * (0.52 - phase * 0.28)),
            Offset(x + 6 * wave, h * (0.45 - phase * 0.28)),
            steam,
          );
        }
        break;
      case EmotionId.fear:
        final star = Paint()..color = Colors.white.withValues(alpha: 0.75);
        for (var i = 0; i < 5; i++) {
          final x = w * (0.12 + i * 0.19);
          final y = h * (0.22 + 0.07 * math.sin(i + wave));
          canvas.drawCircle(Offset(x, y), 2.2 + 0.8 * wave, star);
        }
        break;
      case EmotionId.surprise:
        final spark = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 4; i++) {
          final x = w * (0.14 + i * 0.24);
          final y = h * (0.25 + (i % 2) * 0.14);
          final len = 4 + 3 * wave;
          canvas.drawLine(Offset(x - len, y), Offset(x + len, y), spark);
          canvas.drawLine(Offset(x, y - len), Offset(x, y + len), spark);
        }
        break;
      case EmotionId.calmness:
        final leaf = Paint()..color = Colors.white.withValues(alpha: 0.60);
        for (var i = 0; i < 4; i++) {
          final phase = ((t + i / 4) % 1);
          final x = w * (0.15 + i * 0.22) + 10 * wave;
          final y = h * (0.2 + phase * 0.5);
          canvas.drawOval(
            Rect.fromCenter(center: Offset(x, y), width: 10, height: 5),
            leaf,
          );
        }
        break;
    }
  }

  @override
  bool shouldRepaint(_StoryBackdropPainter oldDelegate) =>
      oldDelegate.emotion != emotion ||
      oldDelegate.t != t ||
      oldDelegate.animate != animate;
}
