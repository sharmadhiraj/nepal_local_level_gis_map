import 'package:material_ui/material_ui.dart';

enum Province {
  koshi("Koshi", Color(0xFF1E88E5)),
  madhesh("Madhesh", Color(0xFFE53935)),
  bagmati("Bagmati", Color(0xFF8E24AA)),
  gandaki("Gandaki", Color(0xFF00897B)),
  lumbini("Lumbini", Color(0xFFFB8C00)),
  karnali("Karnali", Color(0xFF6D4C41)),
  sudurpashchim("Sudurpashchim", Color(0xFF3949AB));

  const Province(this.label, this.color);

  final String label;
  final Color color;

  static Province fromCode(int code) => values[code - 1];
}
