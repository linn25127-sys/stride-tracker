import 'package:material_ui/material_ui.dart';

class StrideColors {
  static const obsidian = Color(0xFF0E0F12);
  static const graphite = Color(0xFF191B20);
  static const graphiteLight = Color(0xFF23262E);
  static const hairline = Color(0xFF2A2D36);
  static const volt = Color(0xFFC8F542);
  static const voltMuted = Color(0x22C8F542);
  static const white = Color(0xFFFFFFFF);
  static const inkMuted = Color(0xFF8C919D);
  static const inkOnVolt = Color(0xFF0E0F12);
}

class StrideTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: StrideColors.volt,
      onPrimary: StrideColors.inkOnVolt,
      surface: StrideColors.graphite,
      onSurface: StrideColors.white,
      outlineVariant: StrideColors.hairline,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: StrideColors.obsidian,
      splashFactory: InkSparkle.splashFactory,
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 56,
          fontWeight: FontWeight.w800,
          letterSpacing: -2.2,
          color: StrideColors.white,
          height: 1.0,
        ),
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.0,
          color: StrideColors.white,
          height: 1.08,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          color: StrideColors.white,
        ),
        titleMedium: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w600,
          color: StrideColors.white,
        ),
        bodyMedium: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: StrideColors.inkMuted,
        ),
        labelLarge: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: StrideColors.white,
        ),
      ),
    );
  }
}
