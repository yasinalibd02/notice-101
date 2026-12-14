import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:notice_101/core/debug/debug_failures.dart';
import 'package:notice_101/core/network/dio_provider.dart';
import 'package:notice_101/core/storage/key_value_store.dart';
import 'package:notice_101/features/notices/data/local/read_state_local_source.dart';
import 'package:notice_101/features/notices/data/mock/mock_api_config.dart';
import 'package:notice_101/features/notices/data/mock/mock_notice_adapter.dart';
import 'package:notice_101/features/notices/data/mock/mock_notice_server.dart';
import 'package:notice_101/features/notices/data/remote/notice_remote_source.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_data_providers.g.dart';

@Riverpod(keepAlive: true)
ReadStateLocalSource readStateLocalSource(Ref ref) =>
    ReadStateLocalSource(ref.watch(keyValueStoreProvider));

@Riverpod(keepAlive: true)
MockNoticeServer mockNoticeServer(Ref ref) {
  final local = ref.watch(readStateLocalSourceProvider);
  return MockNoticeServer(
    loadSeed: () => rootBundle.loadString(MockApiConfig.seedAsset),
    persistedReadState: local.load,
  );
}

@Riverpod(keepAlive: true)
MockNoticeAdapter mockNoticeAdapter(Ref ref) {
  final connectivity = Connectivity();
  DebugFailuresController debug() =>
      ref.read(debugFailuresControllerProvider.notifier);

  return MockNoticeAdapter(
    server: ref.watch(mockNoticeServerProvider),
    isOnline: () async {
      final results = await connectivity.checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    },
    consumeLoadFailure: () => debug().consumeLoadFailure(),
    consumeSaveFailure: () => debug().consumeSaveFailure(),
  );
}

@Riverpod(keepAlive: true)
NoticeRemoteSource noticeRemoteSource(Ref ref) {
  // The app has one backend and it is mocked, so the shared client gets the
  // mock adapter. A real build would simply drop this line.
  final dio = ref.watch(dioProvider)
    ..httpClientAdapter = ref.watch(mockNoticeAdapterProvider);
  return NoticeRemoteSource(dio);
}

@Riverpod(keepAlive: true)
NoticeRepository noticeRepositoryImpl(Ref ref) => NoticeRepositoryImpl(
  remote: ref.watch(noticeRemoteSourceProvider),
  local: ref.watch(readStateLocalSourceProvider),
);
