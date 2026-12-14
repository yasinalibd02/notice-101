import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'key_value_store.g.dart';

/// Small wrapper over local storage so features (and tests) do not depend
/// on shared_preferences directly.
abstract interface class KeyValueStore {
  String? getString(String key);
  Future<void> setString(String key, String value);
  List<String>? getStringList(String key);
  Future<void> setStringList(String key, List<String> value);
  Future<void> remove(String key);
}

class SharedPreferencesStore implements KeyValueStore {
  const SharedPreferencesStore(this._prefs);

  final SharedPreferencesWithCache _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  List<String>? getStringList(String key) => _prefs.getStringList(key);

  @override
  Future<void> setStringList(String key, List<String> value) =>
      _prefs.setStringList(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// Overridden in `main.dart` once the store is ready.
@Riverpod(keepAlive: true)
KeyValueStore keyValueStore(Ref ref) {
  throw UnimplementedError('keyValueStoreProvider must be overridden in main');
}
