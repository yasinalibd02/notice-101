import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';
import 'package:notice_101/core/theme/app_tokens.dart';
import 'package:notice_101/features/notices/presentation/formatting/notice_formatting.dart';

/// Pill next to the title with the unread count. Hidden at zero.
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spacing = context.spacing;
    final number = localizedNumber(context, count);

    return AnimatedSwitcher(
      duration: AppMotion.short,
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: count == 0
          ? const SizedBox.shrink()
          : Semantics(
              key: ValueKey(count),
              label: context.tr(
                LocaleKeys.notices_unread_count_a11y,
                args: [number],
              ),
              liveRegion: true,
              excludeSemantics: true,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.sm,
                  vertical: spacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: context.radii.pillAll,
                ),
                child: Text(
                  number,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
    );
  }
}
