import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Palette - Dark Blue
  static const Color primary = Color(0xFF0A2463);
  static const Color primaryLight = Color(0xFF1B4F9E);
  static const Color primaryDark = Color(0xFF061744);

  // Secondary Palette
  static const Color secondary = Color(0xFF1565C0);
  static const Color secondaryLight = Color(0xFF3E92CC);
  static const Color accent = Color(0xFF00B4D8);

  // Background & Surface
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF5F8FF);
  static const Color surfaceVariant = Color(0xFFEAEFFB);
  static const Color cardBg = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF0A1628);
  static const Color textSecondary = Color(0xFF5A6A85);
  static const Color textHint = Color(0xFF9AACC8);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color info = Color(0xFF3E92CC);
  static const Color infoLight = Color(0xFFE0F2FE);

  // Border & Divider
  static const Color border = Color(0xFFD8E3F0);
  static const Color divider = Color(0xFFEAEFFB);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A2463), Color(0xFF1B5299)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D2F7E), Color(0xFF1565C0)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1565C0), Color(0xFF00B4D8)],
  );

  // Shadow
  static const Color shadow = Color(0x1A0A2463);
  static const Color shadowLight = Color(0x0D0A2463);

  // Overlay
  static const Color overlay = Color(0x800A1628);

  // Disabled
  static const Color disabled = Color(0xFFB0C4DE);
  static const Color disabledLight = Color(0xFFF0F4FF);
}
