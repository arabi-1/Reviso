import 'package:flutter/material.dart';

/// Minimal, replaceable theme foundation for Phase 1.
/// Final design tokens will be introduced in Phase 2 via Google Stitch.
abstract final class AppTheme {
  static const Color _ivoryBackground = Color(0xFFFAF8F5);
  static const Color _charcoalText = Color(0xFF1F2421);
  static const Color _darkBackground = Color(0xFF141615);

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: _ivoryBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _charcoalText,
      brightness: Brightness.light,
      surface: _ivoryBackground,
    ),
  );

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: _darkBackground,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _ivoryBackground,
      brightness: Brightness.dark,
      surface: _darkBackground,
    ),
  );
}
