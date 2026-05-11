import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

class AppTheme {
  // iOS/iPadOS 26 Design System Colors
  static const Color primaryColor = Color(0xFF0A84FF); // System Blue
  static const Color secondaryColor = Color(0xFF5AC8FA); // Light Blue
  static const Color tertiaryColor = Color(0xFF34C759); // System Green
  static const Color accentColor = Color(0xFFFF9500); // System Orange
  
  // Neutral Colors
  static const Color backgroundColor = Color(0xFFF2F2F7);
  static const Color surfaceColor = Colors.white;
  static const Color textPrimaryColor = Color(0xFF000000);
  static const Color textSecondaryColor = Color(0xFF3C3C43);
  static const Color textTertiaryColor = Color(0xFF8E8E93);
  static const Color borderColor = Color(0xFFE5E5EA);
  static const Color dividerColor = Color(0xFFD1D1D6);

  // Dark Neutral Colors (iOS/iPadOS 26)
  static const Color darkBackgroundColor = Color(0xFF0B0B0F);
  static const Color darkSurfaceColor = Color(0xFF1C1C1E);
  static const Color darkTextPrimaryColor = Color(0xFFFFFFFF);
  static const Color darkTextSecondaryColor = Color(0xFFEBEBF5);
  static const Color darkTextTertiaryColor = Color(0xFF9A9AA2);
  static const Color darkBorderColor = Color(0xFF2C2C2E);
  static const Color darkDividerColor = Color(0xFF3A3A3C);
  
  // Status Colors
  static const Color successColor = Color(0xFF34C759);
  static const Color errorColor = Color(0xFFFF3B30);
  static const Color warningColor = Color(0xFFFF9500);
  static const Color infoColor = Color(0xFF0A84FF);

  // Typography
  static const double largeTextSize = 34.0;
  static const double titleTextSize = 28.0;
  static const double heading1Size = 22.0;
  static const double heading2Size = 17.0;
  static const double bodyTextSize = 17.0;
  static const double captionTextSize = 13.0;
  static const double smallCaptionSize = 11.0;

  // Spacing
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;

  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: textPrimaryColor,
          fontSize: heading1Size,
          fontWeight: FontWeight.w600,
          fontFamily: 'Helvetica Neue',
        ),
        iconTheme: const IconThemeData(color: textPrimaryColor),
      ),
      colorScheme: ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        tertiary: tertiaryColor,
        error: errorColor,
        surface: surfaceColor,
        onSurface: textPrimaryColor,
        onSurfaceVariant: textTertiaryColor,
      ),
      textTheme: TextTheme(
        displayLarge: const TextStyle(
          fontSize: largeTextSize,
          fontWeight: FontWeight.w700,
          color: textPrimaryColor,
          fontFamily: 'Helvetica Neue',
        ),
        displayMedium: const TextStyle(
          fontSize: titleTextSize,
          fontWeight: FontWeight.w600,
          color: textPrimaryColor,
          fontFamily: 'Helvetica Neue',
        ),
        headlineSmall: const TextStyle(
          fontSize: heading1Size,
          fontWeight: FontWeight.w600,
          color: textPrimaryColor,
          fontFamily: 'Helvetica Neue',
        ),
        titleLarge: const TextStyle(
          fontSize: heading2Size,
          fontWeight: FontWeight.w600,
          color: textPrimaryColor,
          fontFamily: 'Helvetica Neue',
        ),
        titleMedium: const TextStyle(
          fontSize: bodyTextSize,
          fontWeight: FontWeight.w500,
          color: textPrimaryColor,
          fontFamily: 'Helvetica Neue',
        ),
        bodyLarge: const TextStyle(
          fontSize: bodyTextSize,
          fontWeight: FontWeight.w400,
          color: textPrimaryColor,
          fontFamily: 'Helvetica Neue',
        ),
        bodyMedium: const TextStyle(
          fontSize: captionTextSize,
          fontWeight: FontWeight.w400,
          color: textSecondaryColor,
          fontFamily: 'Helvetica Neue',
        ),
        labelSmall: const TextStyle(
          fontSize: smallCaptionSize,
          fontWeight: FontWeight.w400,
          color: textTertiaryColor,
          fontFamily: 'Helvetica Neue',
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: spacing16,
          vertical: spacing12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: errorColor),
        ),
        hintStyle: const TextStyle(
          color: textTertiaryColor,
          fontSize: bodyTextSize,
        ),
        labelStyle: const TextStyle(
          color: textSecondaryColor,
          fontSize: bodyTextSize,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: spacing24,
            vertical: spacing12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(
            horizontal: spacing24,
            vertical: spacing12,
          ),
          side: const BorderSide(color: primaryColor, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(
            horizontal: spacing16,
            vertical: spacing8,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          side: const BorderSide(color: borderColor, width: 0.5),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: darkBackgroundColor,
      appBarTheme: AppBarTheme(
        backgroundColor: darkSurfaceColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: darkTextPrimaryColor,
          fontSize: heading1Size,
          fontWeight: FontWeight.w600,
          fontFamily: 'Helvetica Neue',
        ),
        iconTheme: const IconThemeData(color: darkTextPrimaryColor),
      ),
      colorScheme: ColorScheme.dark(
        primary: primaryColor,
        secondary: secondaryColor,
        tertiary: tertiaryColor,
        error: errorColor,
        surface: darkSurfaceColor,
        onSurface: darkTextPrimaryColor,
        onSurfaceVariant: darkTextTertiaryColor,
      ),
      textTheme: TextTheme(
        displayLarge: const TextStyle(
          fontSize: largeTextSize,
          fontWeight: FontWeight.w700,
          color: darkTextPrimaryColor,
          fontFamily: 'Helvetica Neue',
        ),
        displayMedium: const TextStyle(
          fontSize: titleTextSize,
          fontWeight: FontWeight.w600,
          color: darkTextPrimaryColor,
          fontFamily: 'Helvetica Neue',
        ),
        headlineSmall: const TextStyle(
          fontSize: heading1Size,
          fontWeight: FontWeight.w600,
          color: darkTextPrimaryColor,
          fontFamily: 'Helvetica Neue',
        ),
        titleLarge: const TextStyle(
          fontSize: heading2Size,
          fontWeight: FontWeight.w600,
          color: darkTextPrimaryColor,
          fontFamily: 'Helvetica Neue',
        ),
        titleMedium: const TextStyle(
          fontSize: bodyTextSize,
          fontWeight: FontWeight.w500,
          color: darkTextPrimaryColor,
          fontFamily: 'Helvetica Neue',
        ),
        bodyLarge: const TextStyle(
          fontSize: bodyTextSize,
          fontWeight: FontWeight.w400,
          color: darkTextPrimaryColor,
          fontFamily: 'Helvetica Neue',
        ),
        bodyMedium: const TextStyle(
          fontSize: captionTextSize,
          fontWeight: FontWeight.w400,
          color: darkTextSecondaryColor,
          fontFamily: 'Helvetica Neue',
        ),
        labelSmall: const TextStyle(
          fontSize: smallCaptionSize,
          fontWeight: FontWeight.w400,
          color: darkTextTertiaryColor,
          fontFamily: 'Helvetica Neue',
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurfaceColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: spacing16,
          vertical: spacing12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: darkBorderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: darkBorderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: errorColor),
        ),
        hintStyle: const TextStyle(
          color: darkTextTertiaryColor,
          fontSize: bodyTextSize,
        ),
        labelStyle: const TextStyle(
          color: darkTextSecondaryColor,
          fontSize: bodyTextSize,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: spacing24,
            vertical: spacing12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(
            horizontal: spacing24,
            vertical: spacing12,
          ),
          side: const BorderSide(color: primaryColor, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(
            horizontal: spacing16,
            vertical: spacing8,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: darkSurfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          side: const BorderSide(color: darkBorderColor, width: 0.5),
        ),
      ),
      dividerColor: darkDividerColor,
    );
  }
}
