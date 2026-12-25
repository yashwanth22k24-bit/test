import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/emotion.dart';
import '../models/reward.dart';

/// Whether a character is resting, showing its feeling, speaking, or celebrating.
enum CharacterMood { idle, expressive, talking, celebrating }

/// Lightweight, asset-free animated character for all eight emotions.
/// Draws a soft 3D-inspired body with radial shading and expression-specific
/// eyes, brows and mouth; no images, Lottie or Rive files are required.
class EmotionCharacter extends StatefulWidget {
  const EmotionCharacter({
    super.key,
    required this.emotion,
    this.size = 120,
    this.mood = CharacterMood.expressive,
    this.playing = true,
    this.reducedMotion = false,
    this.accessory = BuddyAccessory.none,
    this.semanticLabel,
  });

  final EmotionId emotion;
  final double size;
  final CharacterMood mood;
  final bool playing;
  final bool reducedMotion;
  final BuddyAccessory accessory;
  final String? semanticLabel;

  @override
  State<EmotionCharacter> createState() => _EmotionCharacterState();
}

class _EmotionCharacterState extends State<EmotionCharacter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  bool get _animate => widget.playing && !widget.reducedMotion;

  @override
  void initState() {
    super.initState();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(EmotionCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    final wasAnimating = oldWidget.playing && !oldWidget.reducedMotion;
    final moodChanged = oldWidget.mood != widget.mood;
    if (_animate != wasAnimating || (moodChanged && _animate)) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (_animate) {
      final duration = switch (widget.mood) {
        CharacterMood.talking => const Duration(milliseconds: 420),
        CharacterMood.celebrating => const Duration(milliseconds: 900),
        CharacterMood.idle => const Duration(milliseconds: 2600),
        CharacterMood.expressive => const Duration(milliseconds: 1800),
      };
      _controller.duration = duration;
      _controller
        ..value = 0
        ..repeat(
          reverse: true,
          count: widget.mood == CharacterMood.talking ? 4 : 2,
        );
    } else {
      _controller.stop();
      _controller.value = 0.5;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel ??
          '${widget.emotion.shortLabel} character, ${widget.mood.name}',
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _animate ? _controller.value : 0.5;
          return SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _CharacterPainter(
                emotion: widget.emotion,
                mood: widget.mood,
                t: t,
                accessory: widget.accessory,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CharacterPainter extends CustomPainter {
  _CharacterPainter({
    required this.emotion,
    required this.mood,
    required this.t,
    required this.accessory,
  });

  final EmotionId emotion;
  final CharacterMood mood;
  final double t;
  final BuddyAccessory accessory;

  @override
  void paint(Canvas canvas, Size size) {
    final wave = math.sin(t * math.pi * 2);
    final bounce = mood == CharacterMood.idle ? 1.5 : 4.5;
    final cx = size.width / 2;
    final cy = size.height / 2 - bounce * wave;
    final r = math.min(size.width, size.height) * 0.40;
    final scale = mood == CharacterMood.celebrating ? 1 + 0.05 * wave : 1.0;

    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(scale);

    // Soft drop shadow for a gentle 3D-inspired lift.
    final shadow = Paint()
      ..color = const Color(0x26000000)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, r * 1.18),
        width: r * 1.56,
        height: r * 0.32,
      ),
      shadow,
    );

    // Body with radial gradient highlight (top-left light source).
    final bodyPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.4),
        radius: 0.95,
        colors: <Color>[
          Color.lerp(emotion.color, Colors.white, 0.55)!,
          emotion.color,
          Color.lerp(emotion.color, Colors.black, 0.12)!,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: r));
    canvas.drawCircle(Offset.zero, r, bodyPaint);

    // Glossy highlight.
    final gloss = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(-r * 0.34, -r * 0.42),
        width: r * 0.44,
        height: r * 0.24,
      ),
      gloss,
    );

    // Emotion accents around the body.
    _paintAccents(canvas, r, wave);

    // Face features.
    final ink = Paint()
      ..color = const Color(0xFF3A2E2B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, r * 0.075)
      ..strokeCap = StrokeCap.round;
    final eyeX = r * 0.36;
    final eyeY = -r * 0.12;
    final eyeR = r * 0.10;
    final eyeFill = Paint()..color = const Color(0xFF3A2E2B);

    // Cheeks warm slightly while speaking.
    final cheekAlpha = mood == CharacterMood.talking
        ? 0.30 + 0.12 * (0.5 + 0.5 * math.sin(t * math.pi * 6))
        : 0.33;
    final cheek = Paint()
      ..color = Color(0xFFFF8FA3).withValues(alpha: cheekAlpha)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(-r * 0.55, r * 0.18), r * 0.13, cheek);
    canvas.drawCircle(Offset(r * 0.55, r * 0.18), r * 0.13, cheek);

    // A brief blink during idle/expressive cycles, and a gentle brow lift while
    // talking make expressions feel alive without infinite ticker loops.
    final blinking = t > 0.90 && t < 0.96;
    final browLift = mood == CharacterMood.talking
        ? -r * 0.05 * math.sin(t * math.pi * 4)
        : 0.0;

    canvas.save();
    canvas.translate(0, browLift);
    switch (emotion) {
      case EmotionId.happiness:
      case EmotionId.excitement:
        _paintArcEyes(canvas, ink, eyeX, eyeY, eyeR);
        break;
      case EmotionId.sadness:
      case EmotionId.loneliness:
        _paintRoundEye(canvas, ink, eyeFill, Offset(-eyeX, eyeY), eyeR * 0.85, blinking);
        _paintRoundEye(canvas, ink, eyeFill, Offset(eyeX, eyeY), eyeR * 0.85, blinking);
        _paintBrows(canvas, ink, r, -0.35, 0.35, eyeY - r * 0.28);
        break;
      case EmotionId.anger:
        _paintRoundEye(canvas, ink, eyeFill, Offset(-eyeX, eyeY), eyeR * 0.85, blinking);
        _paintRoundEye(canvas, ink, eyeFill, Offset(eyeX, eyeY), eyeR * 0.85, blinking);
        _paintBrows(canvas, ink, r, 0.45, -0.45, eyeY - r * 0.25);
        break;
      case EmotionId.fear:
        if (!blinking) {
          canvas.drawCircle(Offset(-eyeX, eyeY), eyeR * 1.25, Paint()..color = Colors.white);
          canvas.drawCircle(Offset(eyeX, eyeY), eyeR * 1.25, Paint()..color = Colors.white);
        }
        _paintRoundEye(canvas, ink, eyeFill, Offset(-eyeX, eyeY), eyeR * 0.7, blinking);
        _paintRoundEye(canvas, ink, eyeFill, Offset(eyeX, eyeY), eyeR * 0.7, blinking);
        _paintBrows(canvas, ink, r, -0.3, 0.3, eyeY - r * 0.36);
        break;
      case EmotionId.surprise:
        if (!blinking) {
          canvas.drawCircle(Offset(-eyeX, eyeY), eyeR * 1.2, Paint()..color = Colors.white);
          canvas.drawCircle(Offset(eyeX, eyeY), eyeR * 1.2, Paint()..color = Colors.white);
        }
        _paintRoundEye(canvas, ink, eyeFill, Offset(-eyeX, eyeY), eyeR * 0.75, blinking);
        _paintRoundEye(canvas, ink, eyeFill, Offset(eyeX, eyeY), eyeR * 0.75, blinking);
        _paintBrows(canvas, ink, r, -0.25, 0.25, eyeY - r * 0.42);
        break;
      case EmotionId.calmness:
        _paintArcEyes(canvas, ink, eyeX, eyeY, eyeR * 0.9);
        break;
    }
    canvas.restore();

    _paintMouth(canvas, ink, r);
    _paintAccessory(canvas, r);
    canvas.restore();
  }

  void _paintRoundEye(
    Canvas canvas,
    Paint ink,
    Paint eyeFill,
    Offset center,
    double radius,
    bool blinking,
  ) {
    if (blinking) {
      canvas.drawLine(
        center + Offset(-radius, 0),
        center + Offset(radius, 0),
        ink,
      );
    } else {
      canvas.drawCircle(center, radius, eyeFill);
    }
  }

  void _paintArcEyes(Canvas canvas, Paint ink, double eyeX, double eyeY, double eyeR) {
    final rectL = Rect.fromCircle(center: Offset(-eyeX, eyeY + eyeR * 0.6), radius: eyeR * 1.1);
    final rectR = Rect.fromCircle(center: Offset(eyeX, eyeY + eyeR * 0.6), radius: eyeR * 1.1);
    canvas.drawArc(rectL, math.pi * 1.15, math.pi * 0.7, false, ink);
    canvas.drawArc(rectR, math.pi * 1.15, math.pi * 0.7, false, ink);
  }

  void _paintBrows(
    Canvas canvas,
    Paint ink,
    double r,
    double leftTilt,
    double rightTilt,
    double y,
  ) {
    final brow = Paint()
      ..color = ink.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = ink.strokeWidth * 0.85
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(-r * 0.52, y - r * leftTilt * 0.25),
      Offset(-r * 0.20, y + r * leftTilt * 0.25),
      brow,
    );
    canvas.drawLine(
      Offset(r * 0.20, y + r * rightTilt * 0.25),
      Offset(r * 0.52, y - r * rightTilt * 0.25),
      brow,
    );
  }

  void _paintMouth(Canvas canvas, Paint ink, double r) {
    final my = r * 0.28;
    final talk = mood == CharacterMood.talking ? (0.65 + 0.35 * math.sin(t * math.pi * 6)) : 0.0;
    if (mood == CharacterMood.talking) {
      // Animated open/close mouth while speaking.
      final h = r * (0.12 + 0.26 * talk);
      final w = r * (0.26 + 0.10 * (1 - talk));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(0, my + r * 0.04), width: w * 2, height: h * 2),
          Radius.circular(r * 0.2),
        ),
        Paint()..color = const Color(0xFF3A2E2B),
      );
      return;
    }
    switch (emotion) {
      case EmotionId.happiness:
        canvas.drawArc(
          Rect.fromCircle(center: Offset(0, my - r * 0.08), radius: r * 0.32),
          0.15,
          math.pi - 0.3,
          false,
          ink,
        );
        break;
      case EmotionId.excitement:
        canvas.drawCircle(
          Offset(0, my + r * 0.04),
          r * 0.24,
          Paint()..color = const Color(0xFF3A2E2B),
        );
        break;
      case EmotionId.sadness:
      case EmotionId.loneliness:
        canvas.drawArc(
          Rect.fromCircle(center: Offset(0, my + r * 0.28), radius: r * 0.28),
          math.pi + 0.35,
          math.pi - 0.7,
          false,
          ink,
        );
        break;
      case EmotionId.anger:
        canvas.drawArc(
          Rect.fromCircle(center: Offset(0, my + r * 0.28), radius: r * 0.26),
          math.pi + 0.5,
          math.pi - 1.0,
          false,
          ink,
        );
        break;
      case EmotionId.fear:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, my + r * 0.05),
            width: r * 0.28,
            height: r * 0.38,
          ),
          Paint()..color = const Color(0xFF3A2E2B),
        );
        break;
      case EmotionId.surprise:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, my + r * 0.06),
            width: r * 0.34,
            height: r * 0.44,
          ),
          Paint()..color = const Color(0xFF3A2E2B),
        );
        break;
      case EmotionId.calmness:
        canvas.drawArc(
          Rect.fromCircle(center: Offset(0, my - r * 0.06), radius: r * 0.22),
          0.3,
          math.pi - 0.6,
          false,
          ink,
        );
        break;
    }
  }

  void _paintAccents(Canvas canvas, double r, double wave) {
    final accent = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;
    switch (emotion) {
      case EmotionId.happiness:
      case EmotionId.excitement:
        for (var i = 0; i < 3; i++) {
          final angle = -2.4 + i * 0.5;
          final d = r * (1.22 + 0.06 * wave);
          canvas.drawCircle(
            Offset(d * math.cos(angle), d * math.sin(angle)),
            r * 0.08,
            accent,
          );
        }
        break;
      case EmotionId.sadness:
      case EmotionId.loneliness:
        final drop = Paint()
          ..color = const Color(0xFF8AD2FF)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(
          Offset(r * 0.72, -r * 0.5 + r * 0.2 * wave),
          r * 0.09,
          drop,
        );
        break;
      case EmotionId.anger:
        final steam = Paint()
          ..color = const Color(0xFFFFB3A7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.09
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(-r * 0.75, -r * 0.98 - r * 0.12 * wave),
          Offset(-r * 0.75, -r * 1.24 - r * 0.12 * wave),
          steam,
        );
        canvas.drawLine(
          Offset(r * 0.75, -r * 0.98 + r * 0.12 * wave),
          Offset(r * 0.75, -r * 1.24 + r * 0.12 * wave),
          steam,
        );
        break;
      case EmotionId.surprise:
        final sparkle = Paint()
          ..color = const Color(0xFFFFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.06
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(r * 0.95, -r * 1.05), Offset(r * 0.95, -r * 0.75), sparkle);
        canvas.drawLine(Offset(r * 0.80, -r * 0.90), Offset(r * 1.10, -r * 0.90), sparkle);
        break;
      case EmotionId.fear:
        final shake = Paint()
          ..color = const Color(0xFFD6C4F5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.06
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(-r * 1.1 + r * 0.08 * wave, -r * 0.35),
          Offset(-r * 1.22 + r * 0.08 * wave, -r * 0.15),
          shake,
        );
        break;
      case EmotionId.calmness:
        final ring = Paint()
          ..color = const Color(0x558FD3A6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.05;
        canvas.drawCircle(
          Offset.zero,
          r * (1.16 + 0.08 * wave),
          ring,
        );
        break;
    }
  }

  void _paintAccessory(Canvas canvas, double r) {
    if (accessory == BuddyAccessory.none) return;
    final paint = Paint()
      ..color = const Color(0xFF3A2E2B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.06;
    switch (accessory) {
      case BuddyAccessory.bow:
        canvas.drawCircle(Offset(-r * 0.32, -r * 1.05), r * 0.16, Paint()..color = const Color(0xFFFF8FB1));
        canvas.drawCircle(Offset(r * 0.32, -r * 1.05), r * 0.16, Paint()..color = const Color(0xFFFF8FB1));
        canvas.drawCircle(Offset(0, -r * 1.05), r * 0.10, Paint()..color = const Color(0xFFF26B5B));
        break;
      case BuddyAccessory.glasses:
        paint.color = const Color(0xFF3A2E2B);
        canvas.drawCircle(Offset(-r * 0.36, -r * 0.12), r * 0.26, paint);
        canvas.drawCircle(Offset(r * 0.36, -r * 0.12), r * 0.26, paint);
        canvas.drawLine(Offset(-r * 0.10, -r * 0.12), Offset(r * 0.10, -r * 0.12), paint);
        break;
      case BuddyAccessory.crown:
        final gold = Paint()..color = const Color(0xFFFFD24A);
        final path = Path()
          ..moveTo(-r * 0.45, -r * 0.95)
          ..lineTo(-r * 0.45, -r * 1.35)
          ..lineTo(-r * 0.18, -r * 1.12)
          ..lineTo(0, -r * 1.42)
          ..lineTo(r * 0.18, -r * 1.12)
          ..lineTo(r * 0.45, -r * 1.35)
          ..lineTo(r * 0.45, -r * 0.95)
          ..close();
        canvas.drawPath(path, gold);
        break;
      case BuddyAccessory.scarf:
        final scarf = Paint()
          ..color = const Color(0xFF54D6C4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.22
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: r * 0.82),
          0.25,
          math.pi - 0.5,
          false,
          scarf,
        );
        break;
      case BuddyAccessory.starHat:
        canvas.drawLine(Offset(-r * 0.6, -r * 0.92), Offset(r * 0.6, -r * 0.92), paint);
        canvas.drawLine(Offset(-r * 0.35, -r * 0.92), Offset(0, -r * 1.45), paint);
        canvas.drawLine(Offset(r * 0.35, -r * 0.92), Offset(0, -r * 1.45), paint);
        canvas.drawCircle(Offset(0, -r * 1.48), r * 0.09, Paint()..color = const Color(0xFFFFD24A));
        break;
      case BuddyAccessory.none:
        break;
    }
  }

  @override
  bool shouldRepaint(_CharacterPainter oldDelegate) =>
      oldDelegate.emotion != emotion ||
      oldDelegate.mood != mood ||
      oldDelegate.t != t ||
      oldDelegate.accessory != accessory;
}
