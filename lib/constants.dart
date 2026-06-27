import 'package:flutter/material.dart';

class AppColors {
  // New Color Palette
  static const Color primary = Color(0xFF1A237E); // Primary Navy #1A237E
  static const Color accent = Color(0xFFFFB300); // Accent Gold #FFB300
  static const Color secondary = Color(0xFF1E88E5); // Secondary Blue #1E88E5
  static const Color success = Color(0xFF2E7D32); // Solid Green
  static const Color warning = Color(0xFFEF6C00); // Solid Amber
  static const Color danger = Color(0xFFC62828); // Solid Red

  // Background & Surface Colors (Light Mode)
  static const Color lightBackground = Color(0xFFF5F6FA); // Background #F5F6FA
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF1A1A1A);
  static const Color lightTextSecondary = Color(0xFF757575);

  // Background & Surface Colors (Dark Mode)
  static const Color darkBackground = Color(0xFF0D1117); // Dark background #0D1117
  static const Color darkSurface = Color(0xFF161B22); // Dark cards #161B22
  static const Color darkBorder = Color(0xFF30363D);
  static const Color darkTextPrimary = Color(0xFFE6EDF3); // Dark text #E6EDF3
  static const Color darkTextSecondary = Color(0xFF8B949E);
}

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
}

class AppStyles {
  static const double borderRadiusValue = 12.0;
  static final BorderRadius borderRadius = BorderRadius.circular(borderRadiusValue);

  // Flat Card Decoration (Solid color, thin 1px border, no drop shadow)
  static BoxDecoration flatCardDecoration(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      border: Border.all(
        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        width: 1.0,
      ),
      borderRadius: borderRadius,
    );
  }

  // Button style helper for consistency
  static ButtonStyle flatButtonStyle({
    required Color backgroundColor,
    Color foregroundColor = Colors.white,
    double paddingVertical = 16.0,
  }) {
    return ElevatedButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      elevation: 0, // Flat design
      padding: EdgeInsets.symmetric(vertical: paddingVertical, horizontal: 20),
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
      ),
    );
  }

  // Text Form Field decoration builder
  static InputDecoration flatInputDecoration({
    required String labelText,
    required BuildContext context,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? hintText,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final focusedBorderColor = AppColors.primary;

    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      labelStyle: TextStyle(
        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
      ),
      filled: true,
      fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      border: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: borderColor, width: 1.0),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: borderColor, width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: focusedBorderColor, width: 2.0),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: const BorderSide(color: AppColors.danger, width: 1.0),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: const BorderSide(color: AppColors.danger, width: 2.0),
      ),
    );
  }
}
