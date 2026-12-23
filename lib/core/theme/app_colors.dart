import 'package:material_ui/material_ui.dart';

/// Brand palette, following the purple / light reference design.
class AppColors {
  AppColors._();

  static const primary = Color(0xFF8B3FE0);
  static const primaryDark = Color(0xFF6A1FD0);
  static const primaryLight = Color(0xFFB66CF2);
  static const background = Color(0xFFF7F6FC);
  static const darkBackground = Color(0xFF14111F);
  static const darkSurface = Color(0xFF211C31);
  static const text = Color(0xFF1C1530);
  static const subtext = Color(0xFF6E6880);
  static const gold = Color(0xFFFFB020);
  static const success = Color(0xFF22B573);
  static const error = Color(0xFFE5484D);
  static const warning = Color(0xFFFF9F1C);

  static const heroGradient = LinearGradient(
    colors: [Color(0xFF7B2FF7), Color(0xFFB24CE8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const mixedGradient = LinearGradient(
    colors: [Color(0xFF1A237E), Color(0xFF3949AB), Color(0xFF6A1B9A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const battleGradient = LinearGradient(
    colors: [Color(0xFF7F1D1D), Color(0xFFDC2626), Color(0xFFF59E0B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const wordGuessTint = Color(0xFFF1E9FF);
  static const trueFalseTint = Color(0xFFE3F8F1);
  static const spinTint = Color(0xFFFFF1E0);
  static const mcqTint = Color(0xFFE3EEFF);
  static const mixedTint = Color(0xFFFCE4F1);
}
