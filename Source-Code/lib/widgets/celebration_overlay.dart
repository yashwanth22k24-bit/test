import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Brief, lightweight star celebration shown when a child finishes an activity.
/// Renders a plain positive message when reduced motion is enabled.
class CelebrationOverlay extends StatefulWidget {
  const CelebrationOverlay({
    super.key,
    required this.message,
    this.reducedMotion = false,
    this.onDone,
  });

  final String message;
  final bool reducedMotion;
  final VoidCallback? onDone;

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  Timer? _staticTimer;

  static const List<String> _stars = <String>['⭐', '✨', '🌟', '🎉', '💫', '🌈'];

  @override
  void initState() {
    super.initState();
    if (widget.reducedMotion) {
      _controller.value = 1;
      _staticTimer = Timer(const Duration(milliseconds: 900), () {
        widget.onDone?.call();
      });
    } else {
      _controller.forward().whenComplete(() => widget.onDone?.call());
    }
  }

  @override
  void dispose() {
    _staticTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Positioned.fill(
          child: IgnorePointer(
            child: Container(
              color: const Color(0x33000000),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!widget.reducedMotion)
                    SizedBox(
                      width: 220,
                      height: 140,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          for (var i = 0; i < _stars.length; i++)
                            Transform.translate(
                              offset: Offset(
                                math.cos(i * math.pi / 3) * (30 + 70 * t),
                                math.sin(i * math.pi / 3) * (20 + 50 * t) -
                                    20 * t,
                              ),
                              child: Opacity(
                                opacity: (1 - t * 0.7).clamp(0.0, 1.0),
                                child: Text(
                                  _stars[i],
                                  style: TextStyle(fontSize: 26 + 10 * (1 - t)),
                                ),
                              ),
                            ),
                          Text('🌟', style: TextStyle(fontSize: 56 + 14 * t)),
                        ],
                      ),
                    )
                  else
                    const Text('🌟', style: TextStyle(fontSize: 56)),
                  const SizedBox(height: 10),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 32),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.message,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
