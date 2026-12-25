import 'package:material_ui/material_ui.dart';

/// Colourful 3D-inspired card with soft layered shadows and gentle press
/// feedback. Respects reduced motion when [reducedMotion] is true.
class PremiumCard extends StatefulWidget {
  const PremiumCard({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.padding = const EdgeInsets.all(18),
    this.reducedMotion = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final bool reducedMotion;
  final String? semanticLabel;

  @override
  State<PremiumCard> createState() => _PremiumCardState();
}

class _PremiumCardState extends State<PremiumCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = widget.color ?? theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;

    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: AnimatedScale(
        scale: _pressed && widget.onTap != null && !widget.reducedMotion
            ? 0.97
            : 1.0,
        duration: const Duration(milliseconds: 140),
        child: Material(
          color: widget.color ??
              (isDark
                  ? theme.colorScheme.surfaceContainerLow
                  : Colors.white),
          borderRadius: BorderRadius.circular(26),
          elevation: 0,
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                top: -40,
                right: -40,
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: <Color>[
                        accent.withValues(alpha: 0.22),
                        accent.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              InkWell(
                onTap: widget.onTap,
                onTapDown: widget.onTap == null
                    ? null
                    : (_) => setState(() => _pressed = true),
                onTapUp: widget.onTap == null
                    ? null
                    : (_) => setState(() => _pressed = false),
                onTapCancel: widget.onTap == null
                    ? null
                    : () => setState(() => _pressed = false),
                borderRadius: BorderRadius.circular(26),
                child: Container(
                  padding: widget.padding,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.22),
                      width: 1.5,
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: accent.withValues(alpha: isDark ? 0.10 : 0.16),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: widget.child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
