import 'package:flutter/material.dart';

class AppColors {
  // Background - Pure White
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFE5E7EB);
  static const Color divider = Color(0xFFEEEEEE);

  // Black scale - Pure & High Contrast
  static const Color black = Color(0xFF000000);
  static const Color blackSoft = Color(0xFF000000);
  static const Color blackMid = Color(0xFF000000);
  static const Color grey900 = Color(0xFF000000);
  static const Color grey800 = Color(0xFF0A0A0A);
  static const Color grey700 = Color(0xFF374151);
  static const Color grey600 = Color(0xFF4B5563);
  static const Color grey500 = Color(0xFF6B7280);
  static const Color grey400 = Color(0xFF9CA3AF);
  static const Color grey300 = Color(0xFFD1D5DB);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey100 = Color(0xFFF9F9F9);
  static const Color grey50  = Color(0xFFFFFFFF);

  // Primary - Pure Black
  static const Color primary = Color(0xFF000000);
  static const Color primaryHover = Color(0xFF111111);
  static const Color primaryLight = Color(0xFF222222);

  // Accent - Gold stays for elegance, but background shifts
  static const Color accent = Color(0xFFB8860B);
  static const Color accentLight = Color(0xFFD4AF37);
  static const Color accentMuted = Color(0xFFF9F9F9);

  // Status (desaturated, elegant for white theme)
  static const Color statusPlanned = Color(0xFF6B7280);
  static const Color statusProduction = Color(0xFFB8860B);
  static const Color statusCompleted = Color(0xFF166534);
  static const Color statusDispatched = Color(0xFF1E3A5F);
  static const Color statusError = Color(0xFF991B1B);
  static const Color statusWarning = Color(0xFF92400E);

  // Status backgrounds (light tints)
  static const Color statusPlannedBg = Color(0xFFF3F4F6);
  static const Color statusProductionBg = Color(0xFFFFFBEB);
  static const Color statusCompletedBg = Color(0xFFF0FDF4);
  static const Color statusDispatchedBg = Color(0xFFEFF6FF);
  static const Color statusErrorBg = Color(0xFFFFF1F2);

  // Text
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF2D2D2D);
  static const Color textMuted = Color(0xFF666666);
  static const Color textInverse = Color(0xFFFFFFFF);
  static const Color textGold = Color(0xFFB8860B);

  // Gradient pairs (black-based, premium)
  static const List<Color> gradientBlack = [Color(0xFF0A0A0A), Color(0xFF374151)];
  static const List<Color> gradientGold = [Color(0xFFB8860B), Color(0xFFD4AF37)];
  static const List<Color> gradientGreen = [Color(0xFF14532D), Color(0xFF166534)];
  static const List<Color> gradientRed = [Color(0xFF7F1D1D), Color(0xFF991B1B)];
  static const List<Color> gradientBlue = [Color(0xFF1E3A5F), Color(0xFF1D4ED8)];
  static const List<Color> gradientGrey = [Color(0xFF374151), Color(0xFF6B7280)];

  // Chart colors (muted, premium)
  static const List<Color> chartColors = [
    Color(0xFF0A0A0A),
    Color(0xFFB8860B),
    Color(0xFF374151),
    Color(0xFF6B7280),
    Color(0xFF166534),
    Color(0xFF1E3A5F),
    Color(0xFF92400E),
  ];

  // Shadow
  static const Color shadow = Color(0x1A000000);
  static const Color shadowDeep = Color(0x33000000);
}
