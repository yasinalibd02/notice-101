import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/local/read_state_local_source.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice_101/features/notices/domain/failures/notice_failure.dart';

import '../../../helpers/in_memory_key_value_store.dart';
import '../../../helpers/mock_api_harness.dart';

void main() {
  late MockApiHarness api;

  setUp(() => api = MockApiHarness());

  group('fetchNotices', () {
    test('maps the API into domain notices', () async {
      final feed = await api.repository.fetchNotices();

      expect(feed.serverTime, testNow);
      expect(feed.notices, hasLength(12));

      final routine = feed.notices.firstWhere((n) => n.id == 'n_006');
      expect(routine.category, NoticeCategory.exams);
      expect(routine.title.of('en'), 'Exam routine published');
      expect(routine.title.of('bn'), 'পরীক্ষার রুটিন প্রকাশিত');
      expect(routine.isRead, isFalse);
      expect(routine.hasLink, isTrue);
    });

    test('unread filter returns only unread notices', () async {
      final feed = await api.repository.fetchNotices(
        filter: NoticeFilter.unread,
      );
      expect(feed.notices, hasLength(7));
      expect(feed.notices.every((n) => !n.isRead), isTrue);
    });

    test('offline becomes a NoticeNetworkFailure', () async {
      api.online = false;
      await expectLater(
        api.repository.fetchNotices(),
        throwsA(isA<NoticeNetworkFailure>()),
      );
    });

    test('a forced load failure becomes a NoticeServerFailure', () async {
      api.failNextLoad = true;
      await expectLater(
        api.repository.fetchNotices(),
        throwsA(isA<NoticeServerFailure>()),
      );
    });
  });

  group('markRead', () {
    test('saves the read flag on the device', () async {
      await api.repository.markRead('n_001');
      expect(api.local.load(), {'n_001': true});
    });

    test('read state survives an app restart', () async {
      await api.repository.markRead('n_001');

      // New server and repository, same device storage.
      final restarted = MockApiHarness(store: api.store);
      final feed = await restarted.repository.fetchNotices();
      expect(feed.notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
    });

    test('a failed save throws and stores nothing', () async {
      api.failNextSave = true;
      await expectLater(
        api.repository.markRead('n_001'),
        throwsA(isA<NoticeServerFailure>()),
      );
      expect(api.local.load(), isEmpty);
    });
  });

  test('markUnread saves the unread flag', () async {
    await api.repository.markUnread('n_002');
    expect(api.local.load(), {'n_002': false});
  });

  test('markAllRead returns the count and saves every known id', () async {
    await api.repository.fetchNotices();
    expect(await api.repository.markAllRead(), 7);

    final saved = api.local.load();
    expect(saved, hasLength(12));
    expect(saved.values.every((v) => v), isTrue);
  });

  test('corrupt local storage is ignored instead of crashing', () async {
    final store = InMemoryKeyValueStore();
    await store.setString(ReadStateLocalSource.storageKey, '{not json');
    final feed = await MockApiHarness(store: store).repository.fetchNotices();
    expect(feed.notices, hasLength(12));
  });
}
