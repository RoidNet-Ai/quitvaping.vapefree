import 'package:material_ui/material_ui.dart';

/// App-wide Material 3 theme. All colors and text styles come from here,
/// never hardcoded inline (RoidNet standard).
ThemeData appTheme(
  Brightness brightness,
  Color seedColor, {
  bool arabic = false,
}) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: brightness,
      ).copyWith(
        // Stronger secondary text and borders for readability (WCAG AA).
        onSurfaceVariant: dark
            ? const Color(0xFFD0D9D7)
            : const Color(0xFF34403E),
        outline: dark ? const Color(0xFF9DAAA8) : const Color(0xFF55615F),
        outlineVariant: dark
            ? const Color(0xFF6F7B79)
            : const Color(0xFF7B8886),
        primary: dark ? const Color(0xFF4FD8C4) : const Color(0xFF00695C),
        onPrimary: dark ? const Color(0xFF00201B) : Colors.white,
      );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  // Latin UI renders in Poppins (display) with Manrope fallback; Arabic
  // keeps Almarai. Noto Sans covers Latin letters the others lack.
  final textTheme = arabic
      ? base.textTheme.apply(
          fontFamily: 'Almarai',
          fontFamilyFallback: const ['Poppins', 'NotoSans'],
        )
      : base.textTheme.apply(
          fontFamily: 'Poppins',
          fontFamilyFallback: const ['Manrope', 'NotoSans'],
        );

  return base.copyWith(
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: scheme.surface,
      surfaceTintColor: scheme.surfaceTint,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
      isDense: true,
      hintStyle: TextStyle(color: scheme.onSurfaceVariant),
      labelStyle: TextStyle(color: scheme.onSurfaceVariant),
    ),
    chipTheme: ChipThemeData(
      labelStyle: textTheme.labelLarge?.copyWith(color: scheme.onSurface),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    navigationBarTheme: NavigationBarThemeData(
      labelTextStyle: WidgetStatePropertyAll(
        textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
  );
}

/// Brand colors. Status colors are theme-aware so text and icons keep
/// WCAG AA contrast (4.5:1) on surfaces in both light and dark themes.
class AppColors {
  // Quit Vaping identity (rule 31): clearing sky over the ocean.
  static const Color sky = Color(0xFFE6F6FB); // light surface
  static const Color aqua = Color(0xFF17A2B8); // brand primary
  static const Color coral = Color(0xFF7A3B2E); // coral text on light coral
  static const Color coralFill = Color(0xFFFF7A59); // craving action
  static const Color ocean = Color(0xFF0B3C49); // ocean text
  // Hero sky: light enough for ocean text at AA (>= 4.5:1) at both ends.
  static const Color skyTop = Color(0xFF7FD3E3);
  static const Color skyBottom = Color(0xFFC9EEF5);
  static const Color oceanDeep = Color(0xFF062630); // dark surface
  static const Color seed = aqua;

  static bool _dark(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark;

  static Color money(BuildContext c) =>
      _dark(c) ? const Color(0xFF5FD38D) : const Color(0xFF1B6B3A);
  static Color warm(BuildContext c) =>
      _dark(c) ? const Color(0xFFFFB84D) : const Color(0xFF8A4F00);
  static Color danger(BuildContext c) =>
      _dark(c) ? const Color(0xFFFF9A9E) : const Color(0xFFB3202A);

  /// Icon/text color to place on top of a [money] fill.
  static Color onMoney(BuildContext c) =>
      _dark(c) ? const Color(0xFF00210E) : Colors.white;
}
