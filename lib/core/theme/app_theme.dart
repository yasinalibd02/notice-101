import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_palette.dart';
import 'package:notice_101/core/theme/app_tokens.dart';

/// Light and dark [ThemeData] built from the brief's palette.
abstract final class AppTheme {
  static const AppSpacing _spacing = AppSpacing();
  static const AppRadii _radii = AppRadii();
  static const AppSizes _sizes = AppSizes();

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: AppPalette.teal).copyWith(
      primary: AppPalette.teal,
      onPrimary: AppPalette.white,
      primaryContainer: AppPalette.tealSoft,
      onPrimaryContainer: AppPalette.ink,
      error: AppPalette.coral,
      onError: AppPalette.white,
      surface: AppPalette.white,
      onSurface: AppPalette.ink,
      onSurfaceVariant: AppPalette.mutedLight,
      outline: AppPalette.outlineLight,
      outlineVariant: AppPalette.outlineLight,
    );

    return _build(
      scheme: scheme,
      canvas: AppPalette.canvasLight,
      colors: const AppColors(
        brandSoft: AppPalette.tealSoft,
        muted: AppPalette.mutedLight,
        skeleton: AppPalette.skeletonLight,
        readCardOpacity: 0.55,
        snackbarBackground: AppPalette.ink,
        snackbarForeground: AppPalette.white,
        snackbarAction: AppPalette.amber,
      ),
    );
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppPalette.teal,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppPalette.tealLight,
          onPrimary: AppPalette.ink,
          primaryContainer: AppPalette.surfaceDarkHigh,
          onPrimaryContainer: AppPalette.textDark,
          error: AppPalette.coral,
          onError: AppPalette.white,
          surface: AppPalette.surfaceDark,
          onSurface: AppPalette.textDark,
          onSurfaceVariant: AppPalette.mutedDark,
          outline: AppPalette.outlineDark,
          outlineVariant: AppPalette.outlineDark,
        );

    return _build(
      scheme: scheme,
      canvas: AppPalette.canvasDark,
      colors: const AppColors(
        brandSoft: AppPalette.surfaceDarkHigh,
        muted: AppPalette.mutedDark,
        skeleton: AppPalette.skeletonDark,
        readCardOpacity: 0.5,
        snackbarBackground: AppPalette.textDark,
        snackbarForeground: AppPalette.ink,
        snackbarAction: AppPalette.teal,
      ),
    );
  }

  static ThemeData _build({
    required ColorScheme scheme,
    required Color canvas,
    required AppColors colors,
  }) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    final text = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );

    return base.copyWith(
      scaffoldBackgroundColor: canvas,
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      extensions: <ThemeExtension<dynamic>>[_spacing, _radii, _sizes, colors],
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: _radii.mdAll,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: _radii.pillAll),
        side: BorderSide(color: scheme.outline),
        selectedColor: scheme.primary,
        backgroundColor: scheme.surface,
        checkmarkColor: scheme.onPrimary,
        labelStyle: text.labelLarge,
        secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.onPrimary),
        padding: EdgeInsets.symmetric(horizontal: _spacing.sm),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.snackbarBackground,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: colors.snackbarForeground,
        ),
        actionTextColor: colors.snackbarAction,
        shape: RoundedRectangleBorder(borderRadius: _radii.mdAll),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: _radii.pillAll),
          padding: EdgeInsets.symmetric(
            horizontal: _spacing.xl,
            vertical: _spacing.md,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outline, space: 1),
    );
  }
}
