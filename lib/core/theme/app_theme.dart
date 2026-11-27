import 'package:material_ui/material_ui.dart';

/// Brand palette: deep spruce, snow-cream surfaces, maple red and gold.
/// Light and dark variants are chosen so text on every surface passes
/// WCAG AA (checked by test/contrast_test.dart).
class AppColors {
  static const Color spruce = Color(0xFF0F4C45);
  static const Color spruceDeep = Color(0xFF0A3733);
  static const Color snow = Color(0xFFF6F2EA);
  static const Color maple = Color(0xFFB3122B);

  static bool isDark(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark;

  static Color maple_(BuildContext c) =>
      isDark(c) ? const Color(0xFFFF8A97) : maple;
  static Color success(BuildContext c) =>
      isDark(c) ? const Color(0xFF58D69B) : const Color(0xFF136B3D);
  static Color gold(BuildContext c) =>
      isDark(c) ? const Color(0xFFF2B84B) : const Color(0xFF8A5A00);
  static Color tint(BuildContext c) =>
      isDark(c) ? const Color(0xFF1B3533) : const Color(0xFFDCEDE8);
}

class AppTheme {
  static const _display = 'Fraunces';

  /// Extra font families tried for glyphs the main fonts lack. Empty in
  /// production (devices fall back to system fonts); set by screenshot tests.
  static List<String> fallback = const [];

  static ThemeData build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final base = ColorScheme.fromSeed(
      seedColor: AppColors.spruce,
      brightness: brightness,
    );
    final scheme = base.copyWith(
      primary: dark ? const Color(0xFF7FD6C4) : AppColors.spruce,
      onPrimary: dark ? const Color(0xFF00201B) : Colors.white,
      surface: dark ? const Color(0xFF0E1A19) : AppColors.snow,
      onSurface: dark ? const Color(0xFFE6F0ED) : const Color(0xFF16282A),
      surfaceContainerHigh: dark ? const Color(0xFF172725) : Colors.white,
      outline: dark ? const Color(0xFF5E7A76) : const Color(0xFF74908B),
      outlineVariant: dark ? const Color(0xFF2B403D) : const Color(0xFFD5DDD8),
      error: dark ? const Color(0xFFFF8A97) : AppColors.maple,
    );
    final text =
        (dark ? Typography.whiteMountainView : Typography.blackMountainView)
            .apply(
              bodyColor: scheme.onSurface,
              displayColor: scheme.onSurface,
              fontFamilyFallback: fallback,
            );
    TextStyle serif(TextStyle? s, FontWeight w) =>
        (s ?? const TextStyle()).copyWith(
          fontFamily: _display,
          fontFamilyFallback: fallback,
          fontWeight: w,
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text.copyWith(
        displaySmall: serif(text.displaySmall, FontWeight.w700),
        headlineLarge: serif(text.headlineLarge, FontWeight.w700),
        headlineMedium: serif(text.headlineMedium, FontWeight.w700),
        headlineSmall: serif(text.headlineSmall, FontWeight.w700),
        titleLarge: serif(text.titleLarge, FontWeight.w700),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 0,
        titleTextStyle: serif(
          text.titleLarge,
          FontWeight.w700,
        ).copyWith(color: scheme.onSurface),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        indicatorColor: dark
            ? const Color(0xFF244744)
            : const Color(0xFFCFE6DF),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: text.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(color: scheme.outline),
          textStyle: text.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
