import 'package:flutter_riverpod/misc.dart';
import 'package:notice_101/core/storage/key_value_store.dart';
import 'package:notice_101/features/notices/data/notices_data_providers.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';

/// Composition root: the one place that binds domain contracts to their
/// data-layer implementations. Screens only ever see the contracts.
List<Override> appOverrides({required KeyValueStore store}) => [
  keyValueStoreProvider.overrideWithValue(store),
  noticeRepositoryProvider.overrideWith(
    (ref) => ref.watch(noticeRepositoryImplProvider),
  ),
];
