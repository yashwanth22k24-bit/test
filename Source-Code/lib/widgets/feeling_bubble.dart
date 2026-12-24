import 'package:material_ui/material_ui.dart';

import '../models/feeling.dart';

/// Large child-friendly colour bubble for selecting a feeling.
class FeelingBubble extends StatelessWidget {
  const FeelingBubble({
    super.key,
    required this.feeling,
    this.onTap,
    this.selected = false,
  });

  final Feeling feeling;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = feeling == Feeling.fear
        ? Colors.white
        : const Color(0xFF2B211E);

    return Semantics(
      button: onTap != null,
      label: '${feeling.label}, ${feeling.colorName}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: feeling.color,
            borderRadius: BorderRadius.circular(28),
            border: selected
                ? Border.all(color: theme.colorScheme.onSurface, width: 4)
                : null,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: feeling.color.withValues(alpha: 0.45),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(feeling.emoji, style: const TextStyle(fontSize: 44)),
              const SizedBox(height: 8),
              Text(
                feeling.label,
                style: TextStyle(
                  color: foreground,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                feeling.colorName,
                style: TextStyle(
                  color: foreground.withValues(alpha: 0.8),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
