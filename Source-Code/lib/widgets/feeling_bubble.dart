import 'package:material_ui/material_ui.dart';

import '../models/feeling.dart';

/// Large child-friendly colour bubble for selecting a feeling (M2).
class FeelingBubble extends StatelessWidget {
  const FeelingBubble({super.key, required this.feeling, this.onTap});

  final Feeling feeling;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: feeling.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Card(
          color: feeling.color,
          child: Center(child: Text(feeling.emoji)),
        ),
      ),
    );
  }
}
