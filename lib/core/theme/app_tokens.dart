import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Spacing scale. Widgets use `context.spacing.md` instead of magic numbers.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xxs = 2,
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.xxl = 32,
    this.xxxl = 48,
  });

  final double xxs;
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double xxxl;

  @override
  AppSpacing copyWith({
    double? xxs,
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? xxxl,
  }) {
    return AppSpacing(
      xxs: xxs ?? this.xxs,
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
      xxxl: xxxl ?? this.xxxl,
    );
  }

  @override
  AppSpacing lerp(AppSpacing? other, double t) {
    if (other == null) return this;
    return AppSpacing(
      xxs: lerpDouble(xxs, other.xxs, t)!,
      xs: lerpDouble(xs, other.xs, t)!,
      sm: lerpDouble(sm, other.sm, t)!,
      md: lerpDouble(md, other.md, t)!,
      lg: lerpDouble(lg, other.lg, t)!,
      xl: lerpDouble(xl, other.xl, t)!,
      xxl: lerpDouble(xxl, other.xxl, t)!,
      xxxl: lerpDouble(xxxl, other.xxxl, t)!,
    );
  }
}

/// Corner radius scale.
@immutable
class AppRadii extends ThemeExtension<AppRadii> {
  const AppRadii({this.sm = 8, this.md = 12, this.lg = 16, this.pill = 999});

  final double sm;
  final double md;
  final double lg;
  final double pill;

  BorderRadius get smAll => BorderRadius.circular(sm);
  BorderRadius get mdAll => BorderRadius.circular(md);
  BorderRadius get lgAll => BorderRadius.circular(lg);
  BorderRadius get pillAll => BorderRadius.circular(pill);

  @override
  AppRadii copyWith({double? sm, double? md, double? lg, double? pill}) {
    return AppRadii(
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      pill: pill ?? this.pill,
    );
  }

  @override
  AppRadii lerp(AppRadii? other, double t) {
    if (other == null) return this;
    return AppRadii(
      sm: lerpDouble(sm, other.sm, t)!,
      md: lerpDouble(md, other.md, t)!,
      lg: lerpDouble(lg, other.lg, t)!,
      pill: lerpDouble(pill, other.pill, t)!,
    );
  }
}

/// Fixed component sizes (icon tiles, dots, illustrations).
@immutable
class AppSizes extends ThemeExtension<AppSizes> {
  const AppSizes({
    this.iconTile = 40,
    this.iconGlyph = 22,
    this.unreadDot = 8,
    this.illustration = 72,
    this.illustrationGlyph = 34,
    this.skeletonLine = 12,
  });

  final double iconTile;
  final double iconGlyph;
  final double unreadDot;
  final double illustration;
  final double illustrationGlyph;
  final double skeletonLine;

  @override
  AppSizes copyWith({
    double? iconTile,
    double? iconGlyph,
    double? unreadDot,
    double? illustration,
    double? illustrationGlyph,
    double? skeletonLine,
  }) {
    return AppSizes(
      iconTile: iconTile ?? this.iconTile,
      iconGlyph: iconGlyph ?? this.iconGlyph,
      unreadDot: unreadDot ?? this.unreadDot,
      illustration: illustration ?? this.illustration,
      illustrationGlyph: illustrationGlyph ?? this.illustrationGlyph,
      skeletonLine: skeletonLine ?? this.skeletonLine,
    );
  }

  @override
  AppSizes lerp(AppSizes? other, double t) {
    if (other == null) return this;
    return AppSizes(
      iconTile: lerpDouble(iconTile, other.iconTile, t)!,
      iconGlyph: lerpDouble(iconGlyph, other.iconGlyph, t)!,
      unreadDot: lerpDouble(unreadDot, other.unreadDot, t)!,
      illustration: lerpDouble(illustration, other.illustration, t)!,
      illustrationGlyph: lerpDouble(
        illustrationGlyph,
        other.illustrationGlyph,
        t,
      )!,
      skeletonLine: lerpDouble(skeletonLine, other.skeletonLine, t)!,
    );
  }
}

/// Animation timings.
abstract final class AppMotion {
  static const Duration short = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration skeletonPulse = Duration(milliseconds: 900);
  static const Curve curve = Curves.easeOutCubic;
}

/// Semantic colours that [ColorScheme] has no slot for.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brandSoft,
    required this.muted,
    required this.skeleton,
    required this.readCardOpacity,
    required this.snackbarBackground,
    required this.snackbarForeground,
    required this.snackbarAction,
  });

  /// Soft tile behind notice icons and the empty-state illustration.
  final Color brandSoft;

  /// Secondary text (time, category).
  final Color muted;

  /// Skeleton placeholder blocks.
  final Color skeleton;

  /// How far read notices fade back (1 = no fade).
  final double readCardOpacity;

  final Color snackbarBackground;
  final Color snackbarForeground;
  final Color snackbarAction;

  @override
  AppColors copyWith({
    Color? brandSoft,
    Color? muted,
    Color? skeleton,
    double? readCardOpacity,
    Color? snackbarBackground,
    Color? snackbarForeground,
    Color? snackbarAction,
  }) {
    return AppColors(
      brandSoft: brandSoft ?? this.brandSoft,
      muted: muted ?? this.muted,
      skeleton: skeleton ?? this.skeleton,
      readCardOpacity: readCardOpacity ?? this.readCardOpacity,
      snackbarBackground: snackbarBackground ?? this.snackbarBackground,
      snackbarForeground: snackbarForeground ?? this.snackbarForeground,
      snackbarAction: snackbarAction ?? this.snackbarAction,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      readCardOpacity: lerpDouble(readCardOpacity, other.readCardOpacity, t)!,
      snackbarBackground: Color.lerp(
        snackbarBackground,
        other.snackbarBackground,
        t,
      )!,
      snackbarForeground: Color.lerp(
        snackbarForeground,
        other.snackbarForeground,
        t,
      )!,
      snackbarAction: Color.lerp(snackbarAction, other.snackbarAction, t)!,
    );
  }
}

/// Short access to the theme tokens: `context.spacing.lg`, `context.radii.mdAll`.
extension ThemeTokensX on BuildContext {
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  AppRadii get radii => Theme.of(this).extension<AppRadii>()!;
  AppSizes get sizes => Theme.of(this).extension<AppSizes>()!;
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
