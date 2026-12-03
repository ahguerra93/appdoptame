import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final primary = dark ? AppColors.softAccent : AppColors.primary;
    final surface = dark ? AppColors.darkSurface : AppColors.surface;
    final background = dark ? AppColors.darkBackground : AppColors.background;
    final border = dark ? AppColors.darkBorder : AppColors.border;
    final foreground = dark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondary = dark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary: dark ? AppColors.darkBackground : AppColors.textOnPrimary,
          primaryContainer: dark
              ? AppColors.darkSurfaceSoft
              : AppColors.primaryContainer,
          surface: surface,
          onSurface: foreground,
          outline: border,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: AppTextStyles.fontFamily,
      textTheme: AppTextStyles.textTheme.apply(
        bodyColor: foreground,
        displayColor: foreground,
      ),
      extensions: [
        AppSemanticColors(
          heroTint: dark
              ? AppColors.darkSurfaceSoft
              : AppColors.primaryContainer,
          chipGold: dark ? const Color(0xFF49391E) : const Color(0xFFFFF4DC),
          chipOrange: dark ? const Color(0xFF4A3027) : const Color(0xFFFFEFE7),
          chipGreen: dark ? const Color(0xFF253F30) : const Color(0xFFEBF7E9),
          navSurface: surface,
        ),
      ],
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        hintStyle: TextStyle(color: secondary),
        prefixIconColor: secondary,
        suffixIconColor: secondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          backgroundColor: primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: dark
              ? AppColors.darkBorder
              : const Color(0xFFD7DDE2),
          disabledForegroundColor: dark
              ? AppColors.darkTextSecondary
              : Colors.white,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontFamily: AppTextStyles.fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
