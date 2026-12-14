// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_ui_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Selected filter chips.

@ProviderFor(NoticeFiltersController)
final noticeFiltersControllerProvider = NoticeFiltersControllerProvider._();

/// Selected filter chips.
final class NoticeFiltersControllerProvider
    extends $NotifierProvider<NoticeFiltersController, NoticeFilters> {
  /// Selected filter chips.
  NoticeFiltersControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeFiltersControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeFiltersControllerHash();

  @$internal
  @override
  NoticeFiltersController create() => NoticeFiltersController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeFilters value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeFilters>(value),
    );
  }
}

String _$noticeFiltersControllerHash() =>
    r'a941988110b80d443293c51407c653307f37f9f0';

/// Selected filter chips.

abstract class _$NoticeFiltersController extends $Notifier<NoticeFilters> {
  NoticeFilters build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeFilters, NoticeFilters>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeFilters, NoticeFilters>,
              NoticeFilters,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The notice that is open (expanded in place). One at a time.

@ProviderFor(ExpandedNotice)
final expandedNoticeProvider = ExpandedNoticeProvider._();

/// The notice that is open (expanded in place). One at a time.
final class ExpandedNoticeProvider
    extends $NotifierProvider<ExpandedNotice, String?> {
  /// The notice that is open (expanded in place). One at a time.
  ExpandedNoticeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expandedNoticeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expandedNoticeHash();

  @$internal
  @override
  ExpandedNotice create() => ExpandedNotice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$expandedNoticeHash() => r'2917fa7a38f3a9b894592e75af19140c42d81af7';

/// The notice that is open (expanded in place). One at a time.

abstract class _$ExpandedNotice extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// One-shot events for snackbars. The screen listens and shows each once.

@ProviderFor(NoticeEvents)
final noticeEventsProvider = NoticeEventsProvider._();

/// One-shot events for snackbars. The screen listens and shows each once.
final class NoticeEventsProvider
    extends $NotifierProvider<NoticeEvents, NoticeEvent?> {
  /// One-shot events for snackbars. The screen listens and shows each once.
  NoticeEventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeEventsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeEventsHash();

  @$internal
  @override
  NoticeEvents create() => NoticeEvents();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeEvent? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeEvent?>(value),
    );
  }
}

String _$noticeEventsHash() => r'4cd7609b83e8b65d9ecd614db9c4728c11680a9e';

/// One-shot events for snackbars. The screen listens and shows each once.

abstract class _$NoticeEvents extends $Notifier<NoticeEvent?> {
  NoticeEvent? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeEvent?, NoticeEvent?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeEvent?, NoticeEvent?>,
              NoticeEvent?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
