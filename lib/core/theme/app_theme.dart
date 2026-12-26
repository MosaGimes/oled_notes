import 'package:flutter/material.dart';

import '../../data/models/app_settings.dart';
import '../constants/app_colors.dart';

/// Builds adaptive Material 3 themes with pure AMOLED Black as the default.
class AppTheme {
  AppTheme._();

  static VisualDensity _density(UiDensity density) {
    switch (density) {
      case UiDensity.compact:
        return VisualDensity.compact;
      case UiDensity.comfortable:
        return VisualDensity.comfortable;
      case UiDensity.normal:
        return VisualDensity.standard;
    }
  }

  static ThemeData buildLight(AppSettings settings) {
    final accent = Color(settings.accentColorValue);
    final highContrast = settings.highContrast;
    final radius = settings.cornerRadius;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: highContrast ? Colors.white : AppColors.lightBg,
      fontFamily: settings.fontFamily == 'System' ? null : settings.fontFamily,
      visualDensity: _density(settings.uiDensity),
      colorScheme: ColorScheme.light(
        primary: accent,
        secondary: accent,
        surface: AppColors.lightSurface,
        outline: highContrast ? Colors.black : AppColors.lightBorder,
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(
            color: highContrast ? Colors.black : AppColors.lightBorder,
            width: highContrast ? 1.5 : 1,
          ),
        ),
      ),
      textTheme: _buildTextTheme(
        primary: AppColors.textPrimaryLight,
        secondary: AppColors.textSecondaryLight,
        fontSize: settings.fontSize,
        lineHeight: settings.lineHeight,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(
            color: highContrast ? Colors.black : AppColors.lightBorder,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(
            color: highContrast ? Colors.black : AppColors.lightBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
      ),
    );
  }

  static ThemeData buildDark(AppSettings settings, {required bool amoled}) {
    final accent = Color(settings.accentColorValue);
    final highContrast = settings.highContrast;
    final radius = settings.cornerRadius;

    final bg = amoled ? AppColors.oledBlack : AppColors.darkBg;
    final surface = amoled ? AppColors.oledSurface : AppColors.darkSurface;
    final card = amoled ? AppColors.oledCard : AppColors.darkSurface;
    final border = highContrast ? Colors.white : AppColors.subtleBorder;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      fontFamily: settings.fontFamily == 'System' ? null : settings.fontFamily,
      visualDensity: _density(settings.uiDensity),
      colorScheme: ColorScheme.dark(
        primary: accent,
        secondary: accent,
        surface: surface,
        onPrimary: Colors.black,
        onSurface: AppColors.textPrimaryDark,
        outline: border,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: AppColors.textPrimaryDark,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(
            color: border,
            width: highContrast ? 1.5 : 0.8,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor:
            amoled ? const Color(0xFF101010) : AppColors.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius + 2),
          side: BorderSide(color: border, width: 0.8),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: const Color(0xFF161616),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: border, width: 0.8),
        ),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 0.8),
      textTheme: _buildTextTheme(
        primary: AppColors.textPrimaryDark,
        secondary: highContrast ? Colors.white : AppColors.textSecondaryDark,
        fontSize: settings.fontSize,
        lineHeight: settings.lineHeight,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: const TextStyle(color: AppColors.textMutedDark),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: border, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: accent, width: 1.4),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        thumbColor: accent,
        inactiveTrackColor: AppColors.actionButton,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accent;
          return AppColors.textSecondaryDark;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return accent.withValues(alpha: 0.35);
          }
          return AppColors.actionButton;
        }),
      ),
    );
  }

  static TextTheme _buildTextTheme({
    required Color primary,
    required Color secondary,
    required double fontSize,
    required double lineHeight,
  }) {
    return TextTheme(
      headlineSmall: TextStyle(
        fontSize: fontSize + 6,
        fontWeight: FontWeight.w600,
        color: primary,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontSize: fontSize + 1,
        fontWeight: FontWeight.w600,
        color: primary,
        height: 1.35,
      ),
      bodyLarge: TextStyle(
        fontSize: fontSize,
        color: primary,
        height: lineHeight,
      ),
      bodyMedium: TextStyle(
        fontSize: fontSize - 1,
        color: secondary,
        height: lineHeight,
      ),
      labelMedium: TextStyle(
        fontSize: fontSize - 2,
        color: secondary,
      ),
    );
  }
}
