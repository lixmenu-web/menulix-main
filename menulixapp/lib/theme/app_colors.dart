import 'package:flutter/material.dart';

/// Color tokens derived strictly from the approved Menulix UI Kit.
abstract final class AppColors {
  // Brand Palette (Menulix)
  static const Color deepPurple = Color.fromARGB(255, 159, 30, 219);
  static const Color mediumPurple = Color(0xFF804A8A);
  static const Color accentOrange = Color(0xFFF59E51);
  static const Color creamGold = Color(0xFFF8D299);

  // Soft Brand Tints (derived from UI Kit surfaces & buttons)
  static const Color lavenderSoft = Color(0xFFF3ECF8);
  static const Color lavenderContainer = Color(0xFFECE2F5);
  static const Color creamSoft = Color(0xFFFDF0DF);
  static const Color purpleGradientStart = Color(0xFF804A8A);
  static const Color purpleGradientEnd = Color(0xFF3A0353);

  // Primary Semantic Aliases (preserves compatibility with existing views)
  static const Color primary = mediumPurple;
  static const Color primaryHover = deepPurple;
  static const Color primarySoft = lavenderSoft;

  // Light Mode Neutrals
  static const Color background = Color(0xFFFAF7FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color heading = Color(0xFF14101A);
  static const Color body = Color(0xFF4B4656);
  static const Color muted = Color(0xFF7C7488);
  static const Color border = Color(0xFFE5E0EC);
  static const Color borderStrong = Color(0xFFD5CDE0);

  // Dark Mode Neutrals
  static const Color darkBackground = Color(0xFF120A1A);
  static const Color darkSurface = Color(0xFF1D1229);
  static const Color darkSurfaceElevated = Color(0xFF281938);
  static const Color darkHeading = Color(0xFFF7F3FB);
  static const Color darkBody = Color(0xFFC8BBD6);
  static const Color darkMuted = Color(0xFF9888AD);
  static const Color darkBorder = Color(0xFF35234A);
  static const Color darkBorderStrong = Color(0xFF493263);

  // Splash Surface
  static const Color splashBackground = background;
  static const Color splashTrack = Color(0xFFE6DCF0);

  // Feedback States — Light (UI Kit)
  static const Color success = Color(0xFF166534);
  static const Color successSoft = Color(0xFFE8F5EC);
  static const Color successBorder = Color(0xFFBBE5C8);

  static const Color error = Color(0xFFB42318);
  static const Color errorSoft = Color(0xFFFDEEEC);
  static const Color errorBorder = Color(0xFFF8CFC9);

  static const Color info = Color(0xFF1E4E79);
  static const Color infoSoft = Color(0xFFEBF5FB);
  static const Color infoBorder = Color(0xFFCBE3F3);

  // Feedback States — Dark
  static const Color darkSuccess = Color(0xFF6EE7A0);
  static const Color darkSuccessSoft = Color(0xFF132A1C);
  static const Color darkError = Color(0xFFFCA5A5);
  static const Color darkErrorSoft = Color(0xFF301616);
  static const Color darkInfo = Color(0xFF93C5FD);
  static const Color darkInfoSoft = Color(0xFF14243A);

  // Fixed Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
}
