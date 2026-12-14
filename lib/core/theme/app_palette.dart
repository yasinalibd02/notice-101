import 'package:material_ui/material_ui.dart';

/// Raw brand colours from the brief. Only the theme files read these;
/// widgets always go through [Theme.of] / [AppColors].
abstract final class AppPalette {
  /// Brand teal. Primary actions, selected chips, "New" label.
  static const Color teal = Color(0xFF0891B2);

  /// Lighter teal for dark mode, so primary keeps enough contrast on a dark surface.
  static const Color tealLight = Color(0xFF22B8D6);

  /// Pale teal. Icon tiles and soft backgrounds in light mode.
  static const Color tealSoft = Color(0xFFE6F6FA);

  /// Deep ink. Main text in light mode, base surface in dark mode.
  static const Color ink = Color(0xFF0F2530);

  /// Coral red. Errors and the error-state illustration.
  static const Color coral = Color(0xFFE5484D);

  // Supporting neutrals derived from the brand colours.
  static const Color white = Color(0xFFFFFFFF);
  static const Color canvasLight = Color(0xFFF7FAFB);
  static const Color outlineLight = Color(0xFFDCE5E9);
  static const Color mutedLight = Color(0xFF6B7F88);
  static const Color skeletonLight = Color(0xFFDDE3EA);

  static const Color canvasDark = Color(0xFF09181F);
  static const Color surfaceDark = Color(0xFF12262F);
  static const Color surfaceDarkHigh = Color(0xFF1A3440);
  static const Color outlineDark = Color(0xFF2A4450);
  static const Color mutedDark = Color(0xFF8FA5AE);
  static const Color skeletonDark = Color(0xFF223B46);
  static const Color textDark = Color(0xFFE7F1F4);

  /// Warm accent for the snackbar action (matches the wireframe's RETRY).
  static const Color amber = Color(0xFFF5A524);
}
