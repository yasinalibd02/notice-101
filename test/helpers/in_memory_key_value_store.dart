import 'package:notice_101/core/storage/key_value_store.dart';

/// Test double for local storage. Keep the instance to simulate an app restart.
class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, Object> values = {};

  @override
  String? getString(String key) => values[key] as String?;

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  List<String>? getStringList(String key) => values[key] as List<String>?;

  @override
  Future<void> setStringList(String key, List<String> value) async =>
      values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}
