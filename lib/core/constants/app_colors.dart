// lib/core/constants/app_colors.dart

import 'package:flutter/material.dart';

class AppColors {
  // Primary Palette
  static const Color primary = Color(0xFFFFAF2D);       // Orange glow
  static const Color danger  = Color(0xFFFC5450);       // Red accent
  static const Color success = Color(0xFF4ADE80);       // Green
  static const Color info    = Color(0xFF60A5FA);       // Blue

  // Dark Theme Backgrounds
  static const Color bgDark        = Color(0xFF0D0D0F);  // Deep black
  static const Color bgCard        = Color(0xFF161618);  // Card bg
  static const Color bgCardLight   = Color(0xFF1E1E22);  // Lighter card
  static const Color bgSurface     = Color(0xFF242428);  // Surface

  // Text
  static const Color textPrimary   = Color(0xFFF5F5F7);
  static const Color textSecondary = Color(0xFF9B9BA8);
  static const Color textMuted     = Color(0xFF5A5A68);

  // Borders
  static const Color border        = Color(0xFF2A2A32);
  static const Color borderGlow    = Color(0x33FFAF2D);

  // Glow Overlays
  static const Color glowOrange    = Color(0x1FFFAF2D);
  static const Color glowRed       = Color(0x1FFC5450);
  static const Color glowGreen     = Color(0x1F4ADE80);
  static const Color glowBlue      = Color(0x1F60A5FA);

  // Chart Colors
  static const List<Color> chartGradient = [
    Color(0xFFFFAF2D),
    Color(0xFFFC5450),
  ];

  // Gradient Presets
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, danger],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [bgCard, bgCardLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient glowGradient(Color color) => LinearGradient(
    colors: [color.withOpacity(0.3), color.withOpacity(0.0)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
