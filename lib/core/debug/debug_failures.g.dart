// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debug_failures.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DebugFailuresController)
final debugFailuresControllerProvider = DebugFailuresControllerProvider._();

final class DebugFailuresControllerProvider
    extends $NotifierProvider<DebugFailuresController, DebugFailures> {
  DebugFailuresControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'debugFailuresControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$debugFailuresControllerHash();

  @$internal
  @override
  DebugFailuresController create() => DebugFailuresController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DebugFailures value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DebugFailures>(value),
    );
  }
}

String _$debugFailuresControllerHash() =>
    r'd63973f8d974799c85a5a46aada9edff68803815';

abstract class _$DebugFailuresController extends $Notifier<DebugFailures> {
  DebugFailures build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DebugFailures, DebugFailures>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DebugFailures, DebugFailures>,
              DebugFailures,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
