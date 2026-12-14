import 'package:dio/dio.dart';
import 'package:notice_101/features/notices/data/local/read_state_local_source.dart';
import 'package:notice_101/features/notices/data/mappers/notice_mapper.dart';
import 'package:notice_101/features/notices/data/remote/notice_remote_source.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_feed.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice_101/features/notices/domain/failures/notice_failure.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({required this._remote, required this._local});

  final NoticeRemoteSource _remote;
  final ReadStateLocalSource _local;

  /// Every notice id seen so far, so "mark all read" can be saved locally.
  final Set<String> _knownIds = {};

  @override
  Future<NoticeFeed> fetchNotices({NoticeFilter filter = NoticeFilter.all}) =>
      _guard(() async {
        final dto = await _remote.fetchNotices(
          unreadOnly: filter == NoticeFilter.unread,
        );
        final saved = _local.load();

        final notices = [
          for (final item in dto.notices) _applySaved(item.toDomain(), saved),
        ]..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
        _knownIds.addAll(notices.map((n) => n.id));

        return NoticeFeed(
          serverTime: dto.serverTime,
          notices: List.unmodifiable(
            filter == NoticeFilter.unread
                ? notices.where((n) => !n.isRead)
                : notices,
          ),
        );
      });

  @override
  Future<void> markRead(String id) => _guard(() async {
    await _remote.markRead(id);
    await _local.save([id], isRead: true);
  });

  @override
  Future<void> markUnread(String id) => _guard(() async {
    await _remote.markUnread(id);
    await _local.save([id], isRead: false);
  });

  @override
  Future<int> markAllRead() => _guard(() async {
    final updated = await _remote.markAllRead();
    await _local.save(_knownIds, isRead: true);
    return updated;
  });

  /// The device's saved choice wins over the server's copy.
  Notice _applySaved(Notice notice, Map<String, bool> saved) {
    final isRead = saved[notice.id];
    return isRead == null ? notice : notice.copyWith(isRead: isRead);
  }

  /// Turns every error into a [NoticeFailure], so no raw error reaches the UI.
  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on NoticeFailure {
      rethrow;
    } on DioException catch (e) {
      throw _fromDio(e);
    } catch (_) {
      // Parsing or storage problems.
      throw const NoticeUnknownFailure();
    }
  }

  NoticeFailure _fromDio(DioException e) => switch (e.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => const NoticeNetworkFailure(),
    DioExceptionType.badResponse => NoticeServerFailure(e.response?.statusCode),
    _ => const NoticeUnknownFailure(),
  };
}
