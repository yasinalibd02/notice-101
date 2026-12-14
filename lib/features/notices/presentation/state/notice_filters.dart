import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';

part 'notice_filters.freezed.dart';

@freezed
abstract class NoticeFilters with _$NoticeFilters {
  const factory NoticeFilters({
    @Default(NoticeFilter.all) NoticeFilter readFilter,

    /// Null means every category.
    NoticeCategory? category,
  }) = _NoticeFilters;
}

/// Picks the notices to show.
///
/// In the Unread view, the open notice stays visible even though opening it
/// marked it read, so it does not vanish while the student is reading it.
List<Notice> applyNoticeFilters(
  List<Notice> notices,
  NoticeFilters filters, {
  String? expandedId,
}) {
  return [
    for (final notice in notices)
      if ((filters.category == null || notice.category == filters.category) &&
          (filters.readFilter == NoticeFilter.all ||
              !notice.isRead ||
              notice.id == expandedId))
        notice,
  ];
}
