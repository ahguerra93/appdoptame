# Design system

Use `lib/app_colors.dart`, `lib/app_text_styles.dart`, `lib/app_theme.dart`, and `lib/common/app_dimens.dart`. Prefer semantic theme values in widgets; keep the static palette as the source for light theme colors.

The default light palette from the original setup specification is: primary `#007EA7`, primaryDark `#003249`, primaryContainer `#64C3CE`, softAccent `#9AD1D4`, background `#F8FAFB`, surface `#FFFFFF`, surfaceSoft `#F1F5F7`, border `#E5ECEF`, textPrimary `#003249`, textSecondary `#5B6B73`, and textOnPrimary `#FFFFFF`. Replace these consistently when a brand palette is provided.

Use Inter through `google_fonts`. Semantic text roles are displayLarge 32/700; headlineLarge 24/700 and headlineMedium 20/700; titleLarge 18/600, titleMedium 16/600, titleSmall 14/600; bodyLarge 14/400, bodyMedium and bodySmall 12/400; labelLarge 14/600 and labelSmall 12/600. Respect text scaling.

Use spacing tokens 4, 8, 16, 24, and 32 dp, and radius tokens 8, 12, and 16 dp. Build complete Material 3 light and dark `ThemeData` with readable contrast. Use a complete `ThemeExtension` with `copyWith` and `lerp` for app-specific semantic colors. Let system appearance choose the theme.
