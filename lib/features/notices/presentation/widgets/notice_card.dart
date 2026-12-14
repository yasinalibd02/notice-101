import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';
import 'package:notice_101/core/theme/app_tokens.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/presentation/formatting/notice_formatting.dart';

/// One notice. Tapping it opens the full text in place; swiping it either way
/// flips read/unread.
///
/// Unread is shown three ways, so it never depends on colour alone:
/// a bold title, a dot, and the word "New". Read notices fade back.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.now,
    required this.isExpanded,
    required this.onTap,
    required this.onToggleRead,
    super.key,
  });

  final Notice notice;
  final DateTime now;
  final bool isExpanded;
  final VoidCallback onTap;
  final VoidCallback onToggleRead;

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
    final toggleLabel = context.tr(
      isUnread ? LocaleKeys.actions_mark_read : LocaleKeys.actions_mark_unread,
    );
    final meta =
        '${relativeTime(context, publishedAt: notice.publishedAt, now: now)}'
        ' · ${notice.category.label(context)}';

    final card = Card(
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
                          notice.title.of(language),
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
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                meta,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.muted,
                                ),
                              ),
                            ),
                            if (notice.hasLink) ...[
                              SizedBox(width: spacing.xs),
                              Semantics(
                                label: context.tr(
                                  LocaleKeys.notices_has_attachment_a11y,
                                ),
                                child: Icon(
                                  Icons.attach_file_rounded,
                                  size: spacing.lg,
                                  color: colors.muted,
                                ),
                              ),
                            ],
                          ],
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notice.body.of(language),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.45,
                              ),
                            ),
                            if (notice.hasLink) ...[
                              SizedBox(height: spacing.md),
                              _AttachmentChip(link: notice.link!),
                            ],
                          ],
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );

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
      // Swiping is not reachable with a screen reader, so offer it as an action.
      customSemanticsActions: {
        CustomSemanticsAction(label: toggleLabel): onToggleRead,
      },
      child: Dismissible(
        key: ValueKey('swipe-${notice.id}'),
        // The card never leaves the list: the swipe only flips read/unread.
        confirmDismiss: (_) async {
          onToggleRead();
          return false;
        },
        background: _SwipeBackground(
          label: toggleLabel,
          isUnread: isUnread,
          alignment: AlignmentDirectional.centerStart,
        ),
        secondaryBackground: _SwipeBackground(
          label: toggleLabel,
          isUnread: isUnread,
          alignment: AlignmentDirectional.centerEnd,
        ),
        child: AnimatedOpacity(
          opacity: notice.isRead && !isExpanded ? colors.readCardOpacity : 1,
          duration: AppMotion.medium,
          child: card,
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

/// Shown behind the card while it is swiped.
class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.label,
    required this.isUnread,
    required this.alignment,
  });

  final String label;
  final bool isUnread;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final spacing = context.spacing;
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: spacing.xl),
      decoration: BoxDecoration(
        color: context.appColors.brandSoft,
        borderRadius: context.radii.mdAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUnread
                ? Icons.mark_email_read_rounded
                : Icons.mark_email_unread_rounded,
            color: scheme.primary,
          ),
          SizedBox(width: spacing.sm),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Attachment chip for notices with a link. There is no browser plugin in
/// this build, so tapping copies the link.
class _AttachmentChip extends StatelessWidget {
  const _AttachmentChip({required this.link});

  final String link;

  @override
  Widget build(BuildContext context) {
    final segments = Uri.tryParse(link)?.pathSegments ?? const <String>[];
    final name = segments.isEmpty ? link : segments.last;

    return Semantics(
      hint: context.tr(LocaleKeys.notices_copy_link_hint),
      child: ActionChip(
        avatar: Icon(
          Icons.attach_file_rounded,
          color: Theme.of(context).colorScheme.primary,
        ),
        label: Text('${context.tr(LocaleKeys.notices_attachment)} · $name'),
        shape: RoundedRectangleBorder(borderRadius: context.radii.pillAll),
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          final copied = context.tr(LocaleKeys.notices_link_copied);
          await Clipboard.setData(ClipboardData(text: link));
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(copied), persist: false));
        },
      ),
    );
  }
}
