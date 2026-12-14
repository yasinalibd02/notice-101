import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/state/notice_event.dart';
import 'package:notice_101/features/notices/presentation/state/notice_filters.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_ui_providers.g.dart';

/// Selected filter chips.
@Riverpod(keepAlive: true)
class NoticeFiltersController extends _$NoticeFiltersController {
  @override
  NoticeFilters build() => const NoticeFilters();

  void setReadFilter(NoticeFilter filter) =>
      state = state.copyWith(readFilter: filter);

  /// Pass null for every category.
  void setCategory(NoticeCategory? category) =>
      state = state.copyWith(category: category);
}

/// The notice that is open (expanded in place). One at a time.
@Riverpod(keepAlive: true)
class ExpandedNotice extends _$ExpandedNotice {
  @override
  String? build() => null;

  void toggle(String id) => state = state == id ? null : id;

  void collapse() => state = null;
}

/// One-shot events for snackbars. The screen listens and shows each once.
@Riverpod(keepAlive: true)
class NoticeEvents extends _$NoticeEvents {
  @override
  NoticeEvent? build() => null;

  void emit(NoticeEvent event) => state = event;
}
