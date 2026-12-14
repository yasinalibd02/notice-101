import 'dart:convert';

import 'package:notice_101/core/storage/key_value_store.dart';

/// Keeps the user's read/unread choices on the device so they survive an
/// app restart. Stored as `{ "<notice id>": true|false }`.
class ReadStateLocalSource {
  const ReadStateLocalSource(this._store);

  static const String storageKey = 'notices.read_state.v1';

  final KeyValueStore _store;

  Map<String, bool> load() {
    final raw = _store.getString(storageKey);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const {};
      return {
        for (final entry in decoded.entries)
          if (entry.value is bool) entry.key: entry.value as bool,
      };
    } on FormatException {
      // Corrupt data should never break the app: start fresh.
      return const {};
    }
  }

  Future<void> save(Iterable<String> ids, {required bool isRead}) {
    final next = {...load(), for (final id in ids) id: isRead};
    return _store.setString(storageKey, jsonEncode(next));
  }
}
