import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Rankt color palette
abstract class AppColors {
  // Brand
  static const primary = Color(0xFF6C5CE7);
  static const primaryDark = Color(0xFF4834D4);
  static const accent = Color(0xFFFFC048);

  // Surfaces
  static const background = Colors.white;
  static const surfaceLight = Color(0xFFF4F2FF);
  static const surfaceMuted = Color(0xFFF9FAFB);

  // Borders
  static const borderLight = Color(0xFFE0D7FF);
  static const borderMuted = Color(0xFFE5E7EB);

  // Text
  static const textPrimary = Color(0xFF111827);
  static const textSecondary = Color(0xFF9CA3AF);

  // Error
  static const error = Color(0xFFDC2626);
  static const errorBg = Color(0xFFFEF2F2);
  static const errorBorder = Color(0xFFFCA5A5);

  // Success
  static const success = Color(0xFF16A34A);
  static const successBg = Color(0xFFF0FDF4);
  static const successBorder = Color(0xFF86EFAC);
}

/// Rankt typography — Montserrat via Google Fonts
abstract class AppTypography {
  static TextStyle _base({
    required double size,
    required FontWeight weight,
    Color color = AppColors.textPrimary,
    FontStyle fontStyle = FontStyle.normal,
    double? height,
  }) {
    return GoogleFonts.montserrat(
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontStyle: fontStyle,
      height: height,
    );
  }

  // Logo
  static TextStyle logo = _base(
    size: 28,
    weight: FontWeight.w900,
    color: AppColors.primary,
    fontStyle: FontStyle.italic,
  );

  // Headings
  static TextStyle h1 = _base(size: 28, weight: FontWeight.w800);
  static TextStyle h2 = _base(size: 22, weight: FontWeight.w700);
  static TextStyle h3 = _base(size: 18, weight: FontWeight.w600);

  // Body
  static TextStyle bodyLarge = _base(size: 16, weight: FontWeight.w500);
  static TextStyle body = _base(size: 14, weight: FontWeight.w400);
  static TextStyle bodySmall = _base(size: 12, weight: FontWeight.w400);

  // Labels
  static TextStyle label = _base(
    size: 12,
    weight: FontWeight.w600,
    color: AppColors.textSecondary,
  );
  static TextStyle labelUppercase = _base(
    size: 11,
    weight: FontWeight.w700,
    color: AppColors.textSecondary,
  );

  // Button
  static TextStyle button = _base(
    size: 16,
    weight: FontWeight.w800,
    color: Colors.white,
  );

  /// Build a custom Montserrat style
  static TextStyle custom({
    required double size,
    required FontWeight weight,
    Color color = AppColors.textPrimary,
    FontStyle fontStyle = FontStyle.normal,
    double? height,
  }) => _base(
    size: size,
    weight: weight,
    color: color,
    fontStyle: fontStyle,
    height: height,
  );
}

/// Rankt spacing constants
abstract class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 48.0;
}

/// Rankt radii
abstract class AppRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const full = 100.0;

  static BorderRadius get smBorder => BorderRadius.circular(sm);
  static BorderRadius get mdBorder => BorderRadius.circular(md);
  static BorderRadius get lgBorder => BorderRadius.circular(lg);
  static BorderRadius get xlBorder => BorderRadius.circular(xl);
  static BorderRadius get fullBorder => BorderRadius.circular(full);
}

/// Rankt ThemeData
final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    surface: AppColors.background,
  ),
  scaffoldBackgroundColor: AppColors.background,
  textTheme: TextTheme(
    headlineLarge: AppTypography.h1,
    headlineMedium: AppTypography.h2,
    headlineSmall: AppTypography.h3,
    bodyLarge: AppTypography.bodyLarge,
    bodyMedium: AppTypography.body,
    bodySmall: AppTypography.bodySmall,
    labelSmall: AppTypography.label,
  ),
);

/// Rankt shadows
abstract class AppShadows {
  static List<BoxShadow> get card => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get primaryButton => [
    BoxShadow(
      color: AppColors.primaryDark.withValues(alpha: 0.35),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];
}
