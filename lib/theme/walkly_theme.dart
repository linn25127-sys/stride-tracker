import 'package:material_ui/material_ui.dart';

class WalklyColors {
  static const bg = Color(0xFFF6F7FB);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFECEEF4);
  static const ink = Color(0xFF18181B);
  static const inkMuted = Color(0xFF71717A);
  static const hairline = Color(0x12000000);

  // Semantic Play Store health colors matching the Walkly preview
  static const coral = Color(0xFFFF5E3A);
  static const coralLight = Color(0xFFFF8A4C);
  static const coralSoft = Color(0xFFFFEFEA);
  static const blue = Color(0xFF2563EB);
  static const blueSoft = Color(0xFFEBF2FF);
  static const mint = Color(0xFF10B981);
  static const mintSoft = Color(0xFFE7F8F1);
  static const amber = Color(0xFFF59E0B);
  static const amberSoft = Color(0xFFFFF6E5);
}

class WalklyTheme {
  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: WalklyColors.coral,
      onPrimary: Colors.white,
      secondary: WalklyColors.blue,
      onSecondary: Colors.white,
      surface: WalklyColors.surface,
      onSurface: WalklyColors.ink,
      surfaceContainerHighest: WalklyColors.surfaceSoft,
      outlineVariant: WalklyColors.hairline,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: WalklyColors.bg,
      splashFactory: InkSparkle.splashFactory,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.7,
          color: WalklyColors.ink,
          height: 1.15,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
          color: WalklyColors.ink,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: WalklyColors.ink,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: WalklyColors.ink,
        ),
        bodyMedium: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          color: WalklyColors.inkMuted,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: WalklyColors.ink,
        ),
      ),
    );
  }
}

BoxDecoration walklyCardDecoration({
  double radius = 24,
  Color color = WalklyColors.surface,
  Border? border,
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: border,
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.045),
        blurRadius: 20,
        offset: const Offset(0, 6),
      ),
    ],
  );
}
