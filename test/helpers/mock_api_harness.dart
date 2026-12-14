import 'dart:io';

import 'package:dio/dio.dart';
import 'package:notice_101/core/network/api_config.dart';
import 'package:notice_101/features/notices/data/local/read_state_local_source.dart';
import 'package:notice_101/features/notices/data/mock/mock_notice_adapter.dart';
import 'package:notice_101/features/notices/data/mock/mock_notice_server.dart';
import 'package:notice_101/features/notices/data/remote/notice_remote_source.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';

import 'in_memory_key_value_store.dart';

/// Fixed "now" for tests. The seed's server_time is shifted onto this.
final DateTime testNow = DateTime.utc(2026, 12, 14, 12);

Future<String> loadSeedFromDisk() =>
    File('assets/mock/notices.json').readAsString();

/// Wires the real mock server + adapter + repository with no delays and
/// switches the test can flip.
class MockApiHarness {
  MockApiHarness({InMemoryKeyValueStore? store})
    : store = store ?? InMemoryKeyValueStore() {
    local = ReadStateLocalSource(this.store);
    server = MockNoticeServer(
      loadSeed: loadSeedFromDisk,
      persistedReadState: local.load,
      clock: () => testNow,
    );
    dio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl))
      ..httpClientAdapter = MockNoticeAdapter(
        server: server,
        isOnline: () async => online,
        consumeLoadFailure: () => _consume(isLoad: true),
        consumeSaveFailure: () => _consume(isLoad: false),
        loadDelay: Duration.zero,
        saveDelay: Duration.zero,
      );
    repository = NoticeRepositoryImpl(
      remote: NoticeRemoteSource(dio),
      local: local,
    );
  }

  final InMemoryKeyValueStore store;
  late final ReadStateLocalSource local;
  late final MockNoticeServer server;
  late final Dio dio;
  late final NoticeRepositoryImpl repository;

  bool online = true;
  bool failNextLoad = false;
  bool failNextSave = false;

  bool _consume({required bool isLoad}) {
    final armed = isLoad ? failNextLoad : failNextSave;
    if (isLoad) {
      failNextLoad = false;
    } else {
      failNextSave = false;
    }
    return armed;
  }
}
