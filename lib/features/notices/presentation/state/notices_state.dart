import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';

part 'notices_state.freezed.dart';

/// Everything the notices list knows once it has loaded.
@freezed
abstract class NoticesState with _$NoticesState {
  const factory NoticesState({
    /// Server "now", used for relative times.
    required DateTime serverTime,

    /// Every notice, newest first. Filters are applied on top of this.
    required List<Notice> notices,

    /// Notices whose read state is being saved right now.
    @Default(<String>{}) Set<String> savingIds,

    /// True while "Mark all read" is being saved.
    @Default(false) bool isMarkingAll,
  }) = _NoticesState;

  const NoticesState._();

  int get unreadCount => notices.where((n) => !n.isRead).length;
}
