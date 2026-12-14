import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';
import 'package:notice_101/core/theme/app_tokens.dart';
import 'package:notice_101/features/notices/domain/failures/notice_failure.dart';

/// Centered illustration, title, message and an optional action.
/// Used for the empty, all-caught-up and error states.
class NoticeStatusView extends StatelessWidget {
  const NoticeStatusView({
    required this.icon,
    required this.title,
    required this.message,
    this.isError = false,
    this.action,
    super.key,
  });

  /// "No notices yet".
  factory NoticeStatusView.empty(BuildContext context) => NoticeStatusView(
    icon: Icons.campaign_rounded,
    title: context.tr(LocaleKeys.states_empty_title),
    message: context.tr(LocaleKeys.states_empty_message),
  );

  /// A category chip with nothing in it.
  factory NoticeStatusView.categoryEmpty(BuildContext context) =>
      NoticeStatusView(
        icon: Icons.filter_list_off_rounded,
        title: context.tr(LocaleKeys.states_category_empty_title),
        message: context.tr(LocaleKeys.states_category_empty_message),
      );

  /// Unread filter with nothing unread.
  factory NoticeStatusView.caughtUp(
    BuildContext context, {
    required VoidCallback onShowAll,
  }) => NoticeStatusView(
    icon: Icons.task_alt_rounded,
    title: context.tr(LocaleKeys.states_caught_up_title),
    message: context.tr(LocaleKeys.states_caught_up_message),
    action: OutlinedButton(
      onPressed: onShowAll,
      child: Text(context.tr(LocaleKeys.states_show_all)),
    ),
  );

  /// "Couldn't load notices" with Retry. The message depends on the failure,
  /// but raw error text is never shown.
  factory NoticeStatusView.error(
    BuildContext context, {
    required Object? error,
    required VoidCallback onRetry,
  }) => NoticeStatusView(
    icon: Icons.warning_amber_rounded,
    isError: true,
    title: context.tr(LocaleKeys.states_error_title),
    message: context.tr(
      error is NoticeNetworkFailure
          ? LocaleKeys.states_error_network
          : LocaleKeys.states_error_generic,
    ),
    action: FilledButton(
      onPressed: onRetry,
      child: Text(context.tr(LocaleKeys.states_retry)),
    ),
  );

  final IconData icon;
  final String title;
  final String message;
  final bool isError;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final colors = context.appColors;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Container(
                width: sizes.illustration,
                height: sizes.illustration,
                decoration: BoxDecoration(
                  color: isError
                      ? scheme.error.withValues(alpha: 0.14)
                      : colors.brandSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: sizes.illustrationGlyph,
                  color: isError ? scheme.error : scheme.primary,
                ),
              ),
            ),
            SizedBox(height: spacing.lg),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(height: spacing.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.muted),
            ),
            if (action != null) ...[SizedBox(height: spacing.lg), action!],
          ],
        ),
      ),
    );
  }
}
