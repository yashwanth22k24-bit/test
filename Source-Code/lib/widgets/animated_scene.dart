import 'package:material_ui/material_ui.dart';

/// Reusable animated illustration canvas for stories and calm exercises (M3/M4).
class AnimatedScene extends StatelessWidget {
  const AnimatedScene({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(child: child);
  }
}
