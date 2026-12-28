import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_constants.dart';

/// Typography helpers matching the approved Menulix UI Kit.
///
/// - Owner UI (English): Inter
/// - Guest titles: Playfair Display
/// - Arabic UI: Noto Sans Arabic
abstract final class AppTypography {
  /// Defaults to true in production; tests can disable runtime font fetching.
  @visibleForTesting
  static bool useGoogleFonts = true;

  static TextTheme ownerTextTheme({
    required bool isDark,
    required bool isArabic,
  }) {
    final headingColor = isDark ? AppColors.darkHeading : AppColors.heading;
    final bodyColor = isDark ? AppColors.darkBody : AppColors.body;
    final mutedColor = isDark ? AppColors.darkMuted : AppColors.muted;

    final base = TextTheme(
      displaySmall: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        color: headingColor,
        letterSpacing: isArabic ? 0 : -0.6,
        height: 1.2,
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: headingColor,
        letterSpacing: isArabic ? 0 : -0.5,
        height: 1.22,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: headingColor,
        letterSpacing: isArabic ? 0 : -0.3,
        height: 1.25,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: headingColor,
        letterSpacing: isArabic ? 0 : -0.2,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: headingColor,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: headingColor,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: bodyColor,
        height: 1.45,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: bodyColor,
        height: 1.45,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: mutedColor,
        height: 1.4,
      ),
      labelLarge: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.white,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: isDark ? AppColors.creamGold : AppColors.mediumPurple,
        letterSpacing: isArabic ? 0 : 0.8,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: mutedColor,
      ),
    );

    if (!useGoogleFonts) {
      return base;
    }

    return isArabic
        ? GoogleFonts.notoSansArabicTextTheme(base)
        : GoogleFonts.interTextTheme(base);
  }

  /// Playfair Display style for guest-facing titles where applicable.
  static TextStyle guestTitle({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? AppColors.deepPurple,
      height: 1.2,
    );
  }
}

/// Material 3 Light & Dark themes implementing the approved Menulix UI Kit.
abstract final class AppTheme {
  static ThemeData get lightTheme => light(locale: const Locale('en'));

  static ThemeData get darkTheme => dark(locale: const Locale('en'));

  static ThemeData light({Locale? locale}) {
    final isArabic = locale?.languageCode == 'ar';
    final textTheme = AppTypography.ownerTextTheme(
      isDark: false,
      isArabic: isArabic,
    );

    const borderSide = BorderSide(color: AppColors.border);
    const strongBorderSide = BorderSide(color: AppColors.borderStrong);
    const focusedBorderSide = BorderSide(
      color: AppColors.mediumPurple,
      width: 1.5,
    );
    const errorBorderSide = BorderSide(
      color: AppColors.error,
      width: 1.2,
    );

    final inputShape = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppConstants.inputRadius),
      borderSide: borderSide,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.mediumPurple,
        onPrimary: AppColors.white,
        primaryContainer: AppColors.lavenderSoft,
        onPrimaryContainer: AppColors.deepPurple,
        secondary: AppColors.accentOrange,
        onSecondary: AppColors.heading,
        secondaryContainer: AppColors.creamSoft,
        onSecondaryContainer: AppColors.deepPurple,
        tertiary: AppColors.creamGold,
        onTertiary: AppColors.deepPurple,
        surface: AppColors.surface,
        onSurface: AppColors.heading,
        onSurfaceVariant: AppColors.body,
        outline: AppColors.border,
        outlineVariant: AppColors.borderStrong,
        error: AppColors.error,
        onError: AppColors.white,
        errorContainer: AppColors.errorSoft,
        onErrorContainer: AppColors.error,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.heading,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.heading,
        ),
        iconTheme: const IconThemeData(color: AppColors.mediumPurple),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          side: borderSide,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.dialogRadius),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        helperStyle: textTheme.bodySmall,
        errorStyle: textTheme.bodySmall?.copyWith(color: AppColors.error),
        border: inputShape,
        enabledBorder: inputShape.copyWith(borderSide: strongBorderSide),
        focusedBorder: inputShape.copyWith(borderSide: focusedBorderSide),
        errorBorder: inputShape.copyWith(borderSide: errorBorderSide),
        focusedErrorBorder: inputShape.copyWith(borderSide: errorBorderSide),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mediumPurple,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.lavenderContainer,
          disabledForegroundColor: AppColors.muted,
          elevation: 0,
          minimumSize: const Size.fromHeight(AppConstants.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.mediumPurple,
          side: const BorderSide(color: AppColors.borderStrong),
          minimumSize: const Size.fromHeight(AppConstants.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            color: AppColors.mediumPurple,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.mediumPurple,
          textStyle: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(AppColors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.mediumPurple;
          }
          return AppColors.borderStrong;
        }),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.mediumPurple,
        linearTrackColor: AppColors.lavenderSoft,
        circularTrackColor: AppColors.splashTrack,
      ),
    );
  }

  static ThemeData dark({Locale? locale}) {
    final isArabic = locale?.languageCode == 'ar';
    final textTheme = AppTypography.ownerTextTheme(
      isDark: true,
      isArabic: isArabic,
    );

    const borderSide = BorderSide(color: AppColors.darkBorder);
    const strongBorderSide = BorderSide(color: AppColors.darkBorderStrong);
    const focusedBorderSide = BorderSide(
      color: AppColors.creamGold,
      width: 1.5,
    );
    const errorBorderSide = BorderSide(
      color: AppColors.darkError,
      width: 1.2,
    );

    final inputShape = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppConstants.inputRadius),
      borderSide: borderSide,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.mediumPurple,
        onPrimary: AppColors.white,
        primaryContainer: AppColors.darkSurfaceElevated,
        onPrimaryContainer: AppColors.darkHeading,
        secondary: AppColors.accentOrange,
        onSecondary: AppColors.heading,
        secondaryContainer: Color(0xFF3A2516),
        onSecondaryContainer: AppColors.creamGold,
        tertiary: AppColors.creamGold,
        onTertiary: AppColors.deepPurple,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkHeading,
        onSurfaceVariant: AppColors.darkBody,
        outline: AppColors.darkBorder,
        outlineVariant: AppColors.darkBorderStrong,
        error: AppColors.darkError,
        onError: AppColors.darkBackground,
        errorContainer: AppColors.darkErrorSoft,
        onErrorContainer: AppColors.darkError,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.darkHeading,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.darkHeading,
        ),
        iconTheme: const IconThemeData(color: AppColors.creamGold),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          side: borderSide,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.dialogRadius),
          side: borderSide,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurfaceElevated,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkMuted),
        helperStyle: textTheme.bodySmall,
        errorStyle: textTheme.bodySmall?.copyWith(color: AppColors.darkError),
        border: inputShape,
        enabledBorder: inputShape.copyWith(borderSide: strongBorderSide),
        focusedBorder: inputShape.copyWith(borderSide: focusedBorderSide),
        errorBorder: inputShape.copyWith(borderSide: errorBorderSide),
        focusedErrorBorder: inputShape.copyWith(borderSide: errorBorderSide),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mediumPurple,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.darkSurfaceElevated,
          disabledForegroundColor: AppColors.darkMuted,
          elevation: 0,
          minimumSize: const Size.fromHeight(AppConstants.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.darkSurface,
          foregroundColor: AppColors.darkHeading,
          side: const BorderSide(color: AppColors.darkBorderStrong),
          minimumSize: const Size.fromHeight(AppConstants.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            color: AppColors.darkHeading,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.creamGold,
          textStyle: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(AppColors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.mediumPurple;
          }
          return AppColors.darkBorderStrong;
        }),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.creamGold,
        linearTrackColor: AppColors.darkSurfaceElevated,
        circularTrackColor: AppColors.darkBorder,
      ),
    );
  }
}
