import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';

/// Numbers in the reader's digits (১২৩ in Bangla, 123 in English).
String localizedNumber(BuildContext context, int value) =>
    NumberFormat.decimalPattern(context.locale.languageCode).format(value);

/// "Just now", "40 min ago", "2 h ago", "Yesterday", "Mon", then "9 Jan".
///
/// Measured against the server's clock, shown in the device's time zone.
String relativeTime(
  BuildContext context, {
  required DateTime publishedAt,
  required DateTime now,
}) {
  final published = publishedAt.toLocal();
  final current = now.toLocal();
  final elapsed = current.difference(published);
  final language = context.locale.languageCode;

  if (elapsed.inMinutes < 1) return context.tr(LocaleKeys.time_just_now);
  if (elapsed.inMinutes < 60) {
    return context.tr(
      LocaleKeys.time_minutes_ago,
      args: [localizedNumber(context, elapsed.inMinutes)],
    );
  }

  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(published.year, published.month, published.day);
  final daysAgo = (today.difference(day).inHours / 24).round();

  if (daysAgo <= 0) {
    return context.tr(
      LocaleKeys.time_hours_ago,
      args: [localizedNumber(context, elapsed.inHours)],
    );
  }
  if (daysAgo == 1) return context.tr(LocaleKeys.time_yesterday);
  if (daysAgo < 7) return DateFormat.E(language).format(published);
  return DateFormat.MMMd(language).format(published);
}

extension NoticeCategoryUi on NoticeCategory {
  String label(BuildContext context) => context.tr(switch (this) {
    NoticeCategory.exams => LocaleKeys.categories_exams,
    NoticeCategory.classes => LocaleKeys.categories_classes,
    NoticeCategory.general => LocaleKeys.categories_general,
  });

  IconData get icon => switch (this) {
    NoticeCategory.exams => Icons.campaign_rounded,
    NoticeCategory.classes => Icons.videocam_rounded,
    NoticeCategory.general => Icons.description_rounded,
  };
}
