import 'package:material_ui/material_ui.dart';

/// Material 3 light and dark palettes for ColorSense.
abstract final class AppTheme {
  static const Color seed = Color(0xFFF28C68);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      );
}
