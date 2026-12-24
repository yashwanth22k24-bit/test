import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Root widget for ColorSense. Screens and navigation are added in M1-M5.
class ColorSenseApp extends StatelessWidget {
  const ColorSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ColorSense',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const Scaffold(
        body: Center(child: Text('ColorSense')),
      ),
    );
  }
}
