import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF27A9DD);

  // static const primary = Color.fromRGBO(43, 174, 226, 1.0);

  static const primaryDark = Color(0xFF173B62);
  static const primaryContainer = Color(0xFFDDF3FB);
  static const softAccent = Color(0xFF9EDCF0);
  static const background = Color(0xFFFDFDFD);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFEDF8FC);
  static const border = Color(0xFFCBDAE3);
  static const textPrimary = Color(0xFF183653);
  static const textSecondary = Color(0xFF617486);
  static const textOnPrimary = Color(0xFFFFFFFF);
  static const favoritesBackground = Color(0xFFF7F3F0);
  static const favoriteAccent = Color(0xFFE45E00);
  static const favoritesBlue = Color(0xFF007EA7);

  static const darkBackground = Color(0xFF0E1C2B);
  static const darkSurface = Color(0xFF172B3C);
  static const darkSurfaceSoft = Color(0xFF20394C);
  static const darkBorder = Color(0xFF375369);
  static const darkTextPrimary = Color(0xFFF1F7FB);
  static const darkTextSecondary = Color(0xFFB6CBD9);
}

@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.heroTint,
    required this.chipGold,
    required this.chipOrange,
    required this.chipGreen,
    required this.navSurface,
  });

  final Color heroTint;
  final Color chipGold;
  final Color chipOrange;
  final Color chipGreen;
  final Color navSurface;

  @override
  AppSemanticColors copyWith({
    Color? heroTint,
    Color? chipGold,
    Color? chipOrange,
    Color? chipGreen,
    Color? navSurface,
  }) {
    return AppSemanticColors(
      heroTint: heroTint ?? this.heroTint,
      chipGold: chipGold ?? this.chipGold,
      chipOrange: chipOrange ?? this.chipOrange,
      chipGreen: chipGreen ?? this.chipGreen,
      navSurface: navSurface ?? this.navSurface,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      heroTint: Color.lerp(heroTint, other.heroTint, t)!,
      chipGold: Color.lerp(chipGold, other.chipGold, t)!,
      chipOrange: Color.lerp(chipOrange, other.chipOrange, t)!,
      chipGreen: Color.lerp(chipGreen, other.chipGreen, t)!,
      navSurface: Color.lerp(navSurface, other.navSurface, t)!,
    );
  }
}
