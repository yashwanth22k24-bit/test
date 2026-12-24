import 'package:material_ui/material_ui.dart';

/// The four core feelings taught by ColorSense.
enum Feeling {
  joy('Joy', '😊', Color(0xFFFFC94A), 'Sunny Yellow'),
  anger('Anger', '😠', Color(0xFFF26B5B), 'Fiery Red'),
  fear('Fear', '😨', Color(0xFFB388EB), 'Cloudy Purple'),
  sadness('Sadness', '😢', Color(0xFF5EB6F5), 'Rainy Blue');

  const Feeling(this.label, this.emoji, this.color, this.colorName);

  final String label;
  final String emoji;
  final Color color;
  final String colorName;
}
