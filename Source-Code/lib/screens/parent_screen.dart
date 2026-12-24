import 'package:material_ui/material_ui.dart';

/// Weekly emotional-pattern summary for parents (built in M5).
class ParentScreen extends StatelessWidget {
  const ParentScreen({
    super.key,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Parent')));
  }
}
