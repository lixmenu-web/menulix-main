import 'package:flutter/material.dart';

/// Color tokens derived from the Menulix Restaurant Admin design system
/// (Technical_Handover_Report.pdf — Section 6).
abstract final class AppColors {
  // Brand / Primary
  static const Color primary = Color(0xFF27C499);
  static const Color primaryHover = Color(0xFF20B08A);
  static const Color primarySoft = Color(0xFFE6F7F2);

  // Restaurant Admin Light Palette
  static const Color background = Color(0xFFF7F9F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color heading = Color(0xFF0F172A);
  static const Color body = Color(0xFF475569);
  static const Color muted = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderStrong = Color(0xFFD1D5DB);

  // Splash / Dark Brand Surface (matches the official black logo background)
  static const Color splashBackground = Color(0xFF000000);
  static const Color splashTrack = Color(0xFF1F2937);

  // Semantic
  static const Color error = Color(0xFFDC2626);
  static const Color errorSoft = Color(0xFFFEF2F2);
  static const Color info = Color(0xFF0F766E);
  static const Color infoSoft = Color(0xFFF0FDFA);
  static const Color white = Color(0xFFFFFFFF);
}
