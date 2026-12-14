import 'dart:async';

import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_feed.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice_101/features/notices/domain/failures/notice_failure.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';

final DateTime fakeNow = DateTime.utc(2026, 12, 14, 12);

Notice fakeNotice(
  String id, {
  bool isRead = false,
  NoticeCategory category = NoticeCategory.general,
  int minutesAgo = 0,
  String? link,
}) => Notice(
  id: id,
  category: category,
  title: LocalizedText(en: 'Title $id', bn: 'শিরোনাম $id'),
  body: LocalizedText(en: 'Body $id', bn: 'বিবরণ $id'),
  publishedAt: fakeNow.subtract(Duration(minutes: minutesAgo)),
  isRead: isRead,
  link: link,
);

/// Repository whose saves wait until the test says so, so the in-between
/// (optimistic) state can be checked.
class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository(this.notices);

  List<Notice> notices;

  NoticeFailure? failNextFetch;
  NoticeFailure? failNextSave;

  /// When set, loads wait for this to complete.
  Completer<void>? fetchGate;

  /// When set, saves wait for this to complete.
  Completer<void>? saveGate;

  int fetchCalls = 0;
  final List<String> markReadCalls = [];
  final List<String> markUnreadCalls = [];
  int markAllReadCalls = 0;

  @override
  Future<NoticeFeed> fetchNotices({
    NoticeFilter filter = NoticeFilter.all,
  }) async {
    fetchCalls++;
    await fetchGate?.future;
    final failure = failNextFetch;
    if (failure != null) {
      failNextFetch = null;
      throw failure;
    }
    return NoticeFeed(serverTime: fakeNow, notices: List.of(notices));
  }

  @override
  Future<void> markRead(String id) async {
    markReadCalls.add(id);
    await _save();
  }

  @override
  Future<void> markUnread(String id) async {
    markUnreadCalls.add(id);
    await _save();
  }

  @override
  Future<int> markAllRead() async {
    markAllReadCalls++;
    await _save();
    return notices.where((n) => !n.isRead).length;
  }

  Future<void> _save() async {
    await saveGate?.future;
    final failure = failNextSave;
    if (failure != null) {
      failNextSave = null;
      throw failure;
    }
  }
}
