import 'dart:async';
import 'dart:convert';

/// In-memory fake of the notices backend. It owns the read flags while the
/// app runs, so after a successful save the next GET returns the new state.
///
/// Seed timestamps are shifted so the seed's `server_time` lines up with the
/// real clock. That keeps "2 h ago" and "Yesterday" true whenever you run it.
class MockNoticeServer {
  MockNoticeServer({
    required this._loadSeed,
    this._persistedReadState,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Future<String> Function() _loadSeed;
  final Map<String, bool> Function()? _persistedReadState;
  final DateTime Function() _clock;

  Future<List<Map<String, dynamic>>>? _notices;

  Future<Map<String, dynamic>> listNotices({required bool unreadOnly}) async {
    final all = await _all();
    return {
      'server_time': _clock().toUtc().toIso8601String(),
      'notices': [
        for (final notice in all)
          if (!unreadOnly || notice['is_read'] != true) {...notice},
      ],
    };
  }

  /// Returns `{ id, is_read }`, or null when the id does not exist.
  Future<Map<String, dynamic>?> setReadState(
    String id, {
    required bool isRead,
  }) async {
    final all = await _all();
    for (final notice in all) {
      if (notice['id'] == id) {
        notice['is_read'] = isRead;
        return {'id': id, 'is_read': isRead};
      }
    }
    return null;
  }

  /// Marks every notice read and returns how many changed.
  Future<int> markAllRead() async {
    var updated = 0;
    for (final notice in await _all()) {
      if (notice['is_read'] != true) {
        notice['is_read'] = true;
        updated++;
      }
    }
    return updated;
  }

  Future<List<Map<String, dynamic>>> _all() => _notices ??= _seed();

  Future<List<Map<String, dynamic>>> _seed() async {
    final json = jsonDecode(await _loadSeed()) as Map<String, dynamic>;
    final seedNow = DateTime.parse(json['server_time'] as String);
    final shift = _clock().difference(seedNow);
    // A real server keeps its state between launches. The mock fakes that by
    // starting from the flags last saved on this device.
    final saved = _persistedReadState?.call() ?? const <String, bool>{};

    final notices = [
      for (final raw in json['notices'] as List<dynamic>)
        Map<String, dynamic>.of(raw as Map<String, dynamic>),
    ];
    for (final notice in notices) {
      final published = DateTime.parse(notice['published_at'] as String);
      notice['published_at'] = published.add(shift).toUtc().toIso8601String();
      final id = notice['id'] as String;
      if (saved.containsKey(id)) notice['is_read'] = saved[id];
    }
    notices.sort(
      (a, b) =>
          (b['published_at'] as String).compareTo(a['published_at'] as String),
    );
    return notices;
  }
}
