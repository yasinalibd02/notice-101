import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/mock_api_harness.dart';

void main() {
  late MockApiHarness api;

  setUp(() => api = MockApiHarness());

  Future<Map<String, dynamic>> get([String? filter]) async {
    final res = await api.dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: filter == null ? null : {'filter': filter},
    );
    return res.data!;
  }

  List<dynamic> noticesOf(Map<String, dynamic> body) =>
      body['notices'] as List<dynamic>;

  group('GET /notices', () {
    test('returns server_time and all 12 notices, newest first', () async {
      final body = await get();
      final notices = noticesOf(body);

      expect(DateTime.parse(body['server_time'] as String), testNow);
      expect(notices, hasLength(12));
      final times = notices
          .map((n) => DateTime.parse((n as Map)['published_at'] as String))
          .toList();
      final sorted = [...times]..sort((a, b) => b.compareTo(a));
      expect(times, sorted);
    });

    test('shifts seed timestamps onto the current clock', () async {
      final newest = noticesOf(await get()).first as Map<String, dynamic>;
      // n_001 was published 40 minutes before the seed's server_time.
      expect(newest['id'], 'n_001');
      expect(
        DateTime.parse(newest['published_at'] as String),
        testNow.subtract(const Duration(minutes: 40)),
      );
    });

    test('?filter=unread returns only unread notices', () async {
      final notices = noticesOf(await get('unread'));
      expect(notices, hasLength(7));
      expect(notices.every((n) => (n as Map)['is_read'] == false), isTrue);
    });
  });

  group('POST /notices/{id}/read', () {
    test('marks one notice read and the next GET reflects it', () async {
      final res = await api.dio.post<Map<String, dynamic>>(
        '/notices/n_001/read',
      );
      expect(res.data, {'id': 'n_001', 'is_read': true});
      expect(noticesOf(await get('unread')), hasLength(6));
    });

    test('POST /notices/{id}/unread flips it back', () async {
      await api.dio.post<void>('/notices/n_002/unread');
      expect(noticesOf(await get('unread')), hasLength(8));
    });

    test('unknown id answers 404', () async {
      await expectLater(
        api.dio.post<void>('/notices/nope/read'),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'status',
            404,
          ),
        ),
      );
    });
  });

  test('POST /notices/read-all returns the number updated', () async {
    final first = await api.dio.post<Map<String, dynamic>>('/notices/read-all');
    expect(first.data, {'updated': 7});
    final second = await api.dio.post<Map<String, dynamic>>(
      '/notices/read-all',
    );
    expect(second.data, {'updated': 0});
  });

  group('debug switch', () {
    test('fail next load fails exactly once', () async {
      api.failNextLoad = true;
      await expectLater(get(), throwsA(isA<DioException>()));
      expect(noticesOf(await get()), hasLength(12));
    });

    test('fail next save fails exactly once and changes nothing', () async {
      api.failNextSave = true;
      await expectLater(
        api.dio.post<void>('/notices/n_001/read'),
        throwsA(isA<DioException>()),
      );
      expect(noticesOf(await get('unread')), hasLength(7));
      await api.dio.post<void>('/notices/n_001/read');
      expect(noticesOf(await get('unread')), hasLength(6));
    });
  });

  test('offline fails like a real network error', () async {
    api.online = false;
    await expectLater(
      get(),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.connectionError,
        ),
      ),
    );
  });
}
