import 'package:notice_101/features/notices/domain/entities/notice_feed.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_repository.g.dart';

/// Contract the presentation layer talks to.
///
/// Every method throws a `NoticeFailure` when it fails, never a raw error.
abstract interface class NoticeRepository {
  Future<NoticeFeed> fetchNotices({NoticeFilter filter = NoticeFilter.all});

  Future<void> markRead(String id);

  Future<void> markUnread(String id);

  /// Returns how many notices changed.
  Future<int> markAllRead();
}

/// Bound to the data-layer implementation in `lib/bootstrap.dart`, so
/// presentation code only ever depends on this contract.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) {
  throw UnimplementedError(
    'noticeRepositoryProvider is bound in bootstrap.dart',
  );
}
