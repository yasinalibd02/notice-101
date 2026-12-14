import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';
import 'package:notice_101/core/theme/app_tokens.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/presentation/formatting/notice_formatting.dart';

/// One notice. Tapping it opens the full text in place.
///
/// Unread is shown three ways, so it never depends on colour alone:
/// a bold title, a dot, and the word "New". Read notices fade back.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.now,
    required this.isExpanded,
    required this.onTap,
    super.key,
  });

  final Notice notice;
  final DateTime now;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spacing = context.spacing;
    final radii = context.radii;
    final sizes = context.sizes;
    final colors = context.appColors;
    final language = context.locale.languageCode;

    final isUnread = !notice.isRead;
    final title = notice.title.of(language);
    final meta =
        '${relativeTime(context, publishedAt: notice.publishedAt, now: now)}'
        ' · ${notice.category.label(context)}';

    return Semantics(
      container: true,
      button: true,
      expanded: isExpanded,
      label: context.tr(
        isUnread
            ? LocaleKeys.notices_unread_a11y
            : LocaleKeys.notices_read_a11y,
      ),
      hint: context.tr(
        isExpanded
            ? LocaleKeys.notices_close_hint
            : LocaleKeys.notices_open_hint,
      ),
      child: AnimatedOpacity(
        opacity: notice.isRead && !isExpanded ? colors.readCardOpacity : 1,
        duration: AppMotion.medium,
        child: Card(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: radii.mdAll,
            side: BorderSide(
              color: isUnread
                  ? scheme.primary.withValues(alpha: 0.4)
                  : scheme.outline,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(spacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _CategoryTile(category: notice.category),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: isExpanded ? null : 2,
                              overflow: isExpanded
                                  ? TextOverflow.visible
                                  : TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: spacing.xxs),
                            Text(
                              meta,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isUnread) ...[
                        SizedBox(width: spacing.sm),
                        const _NewTag(),
                      ],
                    ],
                  ),
                  AnimatedSize(
                    duration: AppMotion.medium,
                    curve: AppMotion.curve,
                    alignment: Alignment.topCenter,
                    child: isExpanded
                        ? Padding(
                            padding: EdgeInsetsDirectional.only(
                              top: spacing.md,
                              start: sizes.iconTile + spacing.md,
                            ),
                            child: Text(
                              notice.body.of(language),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.45,
                              ),
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category});

  final NoticeCategory category;

  @override
  Widget build(BuildContext context) {
    final sizes = context.sizes;
    return ExcludeSemantics(
      child: Container(
        width: sizes.iconTile,
        height: sizes.iconTile,
        decoration: BoxDecoration(
          color: context.appColors.brandSoft,
          borderRadius: context.radii.smAll,
        ),
        child: Icon(
          category.icon,
          size: sizes.iconGlyph,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

/// Dot + "New". Screen readers already hear "Unread" from the card label.
class _NewTag extends StatelessWidget {
  const _NewTag();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dot = context.sizes.unreadDot;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: dot,
            height: dot,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: context.spacing.xs),
          Text(
            context.tr(LocaleKeys.notices_new_label),
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
