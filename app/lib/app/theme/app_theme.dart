import 'package:flutter/material.dart';

abstract final class Layout {
  static const double compactMargin = 20;
  static const double wideMargin = 32;
  static const double gap = 16;
  static const double sectionGap = 32;
  static const double radius = 10;
  static const double desktop = 1000;
  static const double tablet = 700;
}

abstract final class AppTheme {
  static final light = _theme(Brightness.light);
  static final dark = _theme(Brightness.dark);

  static ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    Color tone(int light, int night) => Color(dark ? night : light);

    final ink = tone(0xff1d1c16, 0xfff5f0e6);
    final canvas = tone(0xfffef9f0, 0xff181814);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xff435b49),
          brightness: brightness,
        ).copyWith(
          primary: tone(0xff435b49, 0xff9fc2a4),
          onPrimary: tone(0xffffffff, 0xff16291b),
          primaryContainer: tone(0xffe9f4e8, 0xff283d2d),
          onPrimaryContainer: tone(0xff1e3525, 0xffd8ebd9),
          surface: canvas,
          onSurface: ink,
          onSurfaceVariant: tone(0xff424843, 0xffb8b8af),
          surfaceContainerLowest: tone(0xffffffff, 0xff22211c),
          surfaceContainerLow: tone(0xfff8f3ea, 0xff1e1d18),
          surfaceContainer: tone(0xfff2ede5, 0xff26251f),
          outline: tone(0xff737972, 0xff63655d),
          outlineVariant: tone(0xffc3c8c0, 0xff38372f),
          inverseSurface: ink,
          onInverseSurface: canvas,
        );

    TextStyle editorial(double size, double leading, FontWeight weight) =>
        TextStyle(
          fontFamily: 'Playfair',
          fontSize: size,
          height: leading / size,
          fontWeight: weight,
        );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: canvas,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Layout.radius),
    );
    return base.copyWith(
      textTheme: base.textTheme
          .copyWith(
            displaySmall: editorial(44, 50, FontWeight.w700),
            headlineLarge: editorial(36, 42, FontWeight.w600),
            headlineMedium: editorial(26, 32, FontWeight.w600),
            headlineSmall: editorial(22, 28, FontWeight.w600),
            bodyLarge: base.textTheme.bodyLarge?.copyWith(
              fontSize: 16,
              height: 1.5,
            ),
            bodyMedium: base.textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              height: 1.5,
            ),
            bodySmall: base.textTheme.bodySmall?.copyWith(
              fontSize: 12,
              height: 1.5,
            ),
          )
          .apply(bodyColor: ink, displayColor: ink),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: canvas,
          minimumSize: const Size(48, 48),
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: ink,
          side: BorderSide(color: scheme.outline),
          shape: shape,
        ),
      ),
    );
  }
}
