import 'package:flutter/material.dart';

/// Core color tokens matching the minimalist pure OLED dark-mode UI reference.
class AppColors {
  AppColors._();

  // Pure AMOLED / OLED surfaces
  static const Color oledBlack = Color(0xFF000000);
  static const Color oledSurface = Color(0xFF0D0D0D);
  static const Color oledCard = Color(0xFF141414);
  static const Color actionButton = Color(0xFF2B2B2B);
  static const Color actionButtonHover = Color(0xFF383838);
  static const Color subtleBorder = Color(0xFF2E2E2E);

  // Dark (non-AMOLED) surfaces
  static const Color darkBg = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkButton = Color(0xFF303030);

  // Light surfaces
  static const Color lightBg = Color(0xFFF6F6F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightButton = Color(0xFFE9E9EC);
  static const Color lightBorder = Color(0xFFD5D5DB);

  // Typography
  static const Color textPrimaryDark = Color(0xFFF5F5F5);
  static const Color textSecondaryDark = Color(0xFFA8A8A8);
  static const Color textMutedDark = Color(0xFF777777);

  static const Color textPrimaryLight = Color(0xFF121212);
  static const Color textSecondaryLight = Color(0xFF555555);

  // Empty state illustration accents
  static const Color illustrationPaper = Color(0xFFF7F7F7);
  static const Color illustrationPaperLine = Color(0xFFCFD8DC);
  static const Color illustrationPencilCyan = Color(0xFF00BCD4);
  static const Color illustrationPencilTeal = Color(0xFF0097A7);
  static const Color illustrationSparkleYellow = Color(0xFFFFD54F);

  // Default selectable accent colors
  static const List<Color> accentPalette = <Color>[
    Color(0xFF00BCD4), // Cyan (default)
    Color(0xFF4CAF50), // Green
    Color(0xFFFFC107), // Amber
    Color(0xFFFF7043), // Deep Orange
    Color(0xFF7C4DFF), // Deep Purple
    Color(0xFFE91E63), // Pink
    Color(0xFF2196F3), // Blue
    Color(0xFF9E9E9E), // Neutral Grey
  ];

  // Subtle OLED-safe note color-coding palette (0 = default surface)
  static const List<int> noteColorValues = <int>[
    0xFF141414, // Default OLED card
    0xFF102A2E, // Deep Cyan
    0xFF1B2B1E, // Deep Forest
    0xFF2D2510, // Deep Amber
    0xFF2E1818, // Deep Crimson
    0xFF211A30, // Deep Violet
    0xFF182230, // Deep Slate Blue
  ];
}
