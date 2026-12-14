import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;

import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/failures/notice_failure.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_ui_providers.dart';
import 'package:notice_101/features/notices/presentation/state/notice_event.dart';
import 'package:notice_101/features/notices/presentation/state/notice_filters.dart';
import 'package:notice_101/features/notices/presentation/state/notices_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_controller.g.dart';

/// Riverpod 3 retries failing providers on its own by default. The brief
/// wants an error screen with a Retry button instead, so retries are manual.
Duration? noAutomaticRetry(int retryCount, Object error) => null;

/// Loads notices and owns their read state.
///
/// Read changes are optimistic: the screen updates at once, the save runs in
/// the background, and a failed save rolls back and emits a [NoticeEvent].
@Riverpod(keepAlive: true, retry: noAutomaticRetry)
class NoticesController extends _$NoticesController {
  /// Ids with a save in flight. A plain set (not state) so a double tap is
  /// caught synchronously, before any rebuild.
  final Set<String> _saving = {};
  bool _markingAll = false;

  NoticeRepository get _repository => ref.read(noticeRepositoryProvider);

  @override
  Future<NoticesState> build() async {
    // The whole list is loaded once; the All/Unread chips filter it locally,
    // so switching chips is instant instead of another 5-second load.
    ref.watch(noticeRepositoryProvider);
    return _load();
  }

  Future<NoticesState> _load() async {
    final feed = await _repository.fetchNotices();
    return NoticesState(serverTime: feed.serverTime, notices: feed.notices);
  }

  /// Full reload (Retry on the error screen, or the debug switch). Marked as
  /// a reload, so the screen shows the skeleton and then either the list or
  /// the error screen, never the old list.
  Future<void> retry() async {
    ref.invalidateSelf(asReload: true);
    try {
      await future;
    } on NoticeFailure {
      // The state now holds the error; the screen shows it.
    }
  }

  /// Pull to refresh: keeps the current list on screen while reloading. If it
  /// fails, the list stays and a snackbar explains (kinder than an error page).
  Future<void> refresh() async {
    final previous = state.value;
    ref.invalidateSelf();
    try {
      await future;
    } on NoticeFailure {
      if (previous == null) return;
      state = AsyncData(previous);
      _emit(const RefreshFailed());
    }
  }

  /// Tap on a card: open it in place (or close it) and mark it read.
  void toggleOpen(String id) {
    final wasOpen = ref.read(expandedNoticeProvider) == id;
    ref.read(expandedNoticeProvider.notifier).toggle(id);
    if (!wasOpen) unawaited(markRead(id));
  }

  /// Marks a notice read (opening it, or Retry after a failed save).
  Future<void> markRead(String id) => _setReadState(id, isRead: true);

  /// Marks a notice unread again.
  Future<void> markUnread(String id) => _setReadState(id, isRead: false);

  /// Swipe action: flips read/unread and offers Undo.
  Future<void> toggleRead(String id) async {
    final notice = _find(state.value, id);
    if (notice == null) return;
    await _setReadState(id, isRead: !notice.isRead, offerUndo: true);
  }

  /// Optimistic read/unread change with rollback. Ignores repeat requests
  /// for a notice that is already saving (double taps, fast swipes).
  Future<void> _setReadState(
    String id, {
    required bool isRead,
    bool offerUndo = false,
  }) async {
    final current = state.value;
    if (current == null || _saving.contains(id) || _markingAll) return;
    final notice = _find(current, id);
    if (notice == null || notice.isRead == isRead) return;

    _saving.add(id);
    _update((s) => _withRead(s, {id}, isRead: isRead));
    if (offerUndo) _emit(ReadStateChanged(id, isRead: isRead));
    try {
      if (isRead) {
        await _repository.markRead(id);
      } else {
        await _repository.markUnread(id);
      }
    } on NoticeFailure {
      _update((s) => _withRead(s, {id}, isRead: !isRead));
      _emit(isRead ? MarkReadFailed(id) : MarkUnreadFailed(id));
    } finally {
      _saving.remove(id);
      _update((s) => s.copyWith(savingIds: {..._saving}));
    }
  }

  Future<void> markAllRead() async {
    final current = state.value;
    if (current == null || _markingAll) return;
    final unreadIds = {
      for (final n in current.notices)
        if (!n.isRead) n.id,
    };
    if (unreadIds.isEmpty) return;

    _markingAll = true;
    _update(
      (s) => _withRead(s, unreadIds, isRead: true).copyWith(isMarkingAll: true),
    );
    try {
      await _repository.markAllRead();
    } on NoticeFailure {
      // Only roll back what this action changed.
      _update((s) => _withRead(s, unreadIds, isRead: false));
      _emit(const MarkAllReadFailed());
    } finally {
      _markingAll = false;
      _update((s) => s.copyWith(isMarkingAll: false));
    }
  }

  Notice? _find(NoticesState? s, String id) {
    for (final n in s?.notices ?? const <Notice>[]) {
      if (n.id == id) return n;
    }
    return null;
  }

  NoticesState _withRead(
    NoticesState s,
    Set<String> ids, {
    required bool isRead,
  }) {
    return s.copyWith(
      notices: [
        for (final n in s.notices)
          ids.contains(n.id) ? n.copyWith(isRead: isRead) : n,
      ],
      savingIds: {..._saving},
    );
  }

  /// Applies a change to the loaded list. Does nothing if no list is loaded
  /// (for example a refresh failed in between).
  void _update(NoticesState Function(NoticesState) change) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(change(current));
  }

  void _emit(NoticeEvent event) =>
      ref.read(noticeEventsProvider.notifier).emit(event);
}

/// Unread count for the badge. Counts every notice, whatever the filter.
@Riverpod(keepAlive: true)
int unreadCount(Ref ref) => ref.watch(
  noticesControllerProvider.select((s) => s.value?.unreadCount ?? 0),
);

/// The notices to draw, after the filter chips are applied.
@Riverpod(keepAlive: true)
List<Notice> visibleNotices(Ref ref) {
  final notices = ref.watch(
    noticesControllerProvider.select((s) => s.value?.notices),
  );
  if (notices == null) return const [];
  return applyNoticeFilters(
    notices,
    ref.watch(noticeFiltersControllerProvider),
    expandedId: ref.watch(expandedNoticeProvider),
  );
}
