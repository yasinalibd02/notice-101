import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice_101/features/notices/domain/failures/notice_failure.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_ui_providers.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/state/notice_event.dart';

import '../../../helpers/fake_notice_repository.dart';

void main() {
  late FakeNoticeRepository repo;
  late ProviderContainer container;
  late List<NoticeEvent> events;

  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);
  bool isRead(String id) => container
      .read(noticesControllerProvider)
      .requireValue
      .notices
      .firstWhere((n) => n.id == id)
      .isRead;
  int unread() => container.read(unreadCountProvider);

  setUp(() async {
    repo = FakeNoticeRepository([
      fakeNotice('a', category: NoticeCategory.exams),
      fakeNotice('b', minutesAgo: 10),
      fakeNotice('c', isRead: true, minutesAgo: 20),
    ]);
    container = ProviderContainer.test(
      overrides: [noticeRepositoryProvider.overrideWithValue(repo)],
    );
    events = [];
    container.listen(noticeEventsProvider, (_, next) {
      if (next != null) events.add(next);
    });
    await container.read(noticesControllerProvider.future);
  });

  group('load', () {
    test('loads notices and counts unread', () {
      expect(container.read(visibleNoticesProvider), hasLength(3));
      expect(unread(), 2);
    });

    test('a failed load shows an error, and retry recovers', () async {
      repo.failNextFetch = const NoticeNetworkFailure();
      await controller().retry();
      final failed = container.read(noticesControllerProvider);
      expect(failed.error, isA<NoticeNetworkFailure>());

      await controller().retry();
      expect(container.read(noticesControllerProvider).hasError, isFalse);
      expect(unread(), 2);
    });

    test(
      'retry with a list on screen is a full reload that can fail',
      () async {
        repo.failNextFetch = const NoticeServerFailure(503);
        final retrying = controller().retry();

        final loading = container.read(noticesControllerProvider);
        expect(loading.isLoading, isTrue);
        expect(loading.isRefreshing, isFalse, reason: 'shows the skeleton');

        await retrying;
        final failed = container.read(noticesControllerProvider);
        expect(failed.hasError, isTrue);
        expect(failed.isLoading, isFalse);
      },
    );

    test(
      'a failed pull to refresh keeps the list and emits RefreshFailed',
      () async {
        repo.failNextFetch = const NoticeServerFailure(503);
        await controller().refresh();

        final state = container.read(noticesControllerProvider);
        expect(state.hasValue, isTrue);
        expect(state.value!.notices, hasLength(3));
        expect(events.single, isA<RefreshFailed>());
      },
    );
  });

  group('mark as read', () {
    test(
      'is optimistic: read and badge update before the save finishes',
      () async {
        repo.saveGate = Completer();
        final saving = controller().markRead('a');

        expect(isRead('a'), isTrue);
        expect(unread(), 1);
        expect(
          container.read(noticesControllerProvider).requireValue.savingIds,
          {'a'},
        );

        repo.saveGate!.complete();
        await saving;
        expect(isRead('a'), isTrue);
        expect(
          container.read(noticesControllerProvider).requireValue.savingIds,
          isEmpty,
        );
        expect(events, isEmpty);
      },
    );

    test('rolls back and emits MarkReadFailed when the save fails', () async {
      repo.failNextSave = const NoticeServerFailure(503);
      await controller().markRead('a');

      expect(isRead('a'), isFalse);
      expect(unread(), 2);
      expect(events.single, isA<MarkReadFailed>());
      expect((events.single as MarkReadFailed).noticeId, 'a');
    });

    test('retry after a rollback saves again', () async {
      repo.failNextSave = const NoticeServerFailure(503);
      await controller().markRead('a');
      await controller().markRead('a');

      expect(isRead('a'), isTrue);
      expect(repo.markReadCalls, ['a', 'a']);
    });

    test('double tap while saving sends only one request', () async {
      repo.saveGate = Completer();
      final first = controller().markRead('a');
      final second = controller().markRead('a');
      repo.saveGate!.complete();
      await Future.wait([first, second]);

      expect(repo.markReadCalls, ['a']);
    });

    test('an already read notice is not saved again', () async {
      await controller().markRead('c');
      expect(repo.markReadCalls, isEmpty);
    });

    test(
      'opening a card expands it and marks it read; closing does not save',
      () async {
        controller().toggleOpen('a');
        await pumpEventQueue();
        expect(container.read(expandedNoticeProvider), 'a');
        expect(isRead('a'), isTrue);

        controller().toggleOpen('a');
        await pumpEventQueue();
        expect(container.read(expandedNoticeProvider), isNull);
        expect(repo.markReadCalls, ['a']);
      },
    );
  });

  group('swipe (toggle read)', () {
    test('flips read state and offers Undo', () async {
      await controller().toggleRead('c');

      expect(isRead('c'), isFalse);
      expect(repo.markUnreadCalls, ['c']);
      final event = events.single as ReadStateChanged;
      expect(event.noticeId, 'c');
      expect(event.isRead, isFalse);
    });

    test('Undo puts it back without offering Undo again', () async {
      await controller().toggleRead('a');
      await controller().markUnread('a');

      expect(isRead('a'), isFalse);
      expect(events, hasLength(1));
    });

    test(
      'a failed unread save rolls back and emits MarkUnreadFailed',
      () async {
        repo.failNextSave = const NoticeServerFailure(503);
        await controller().toggleRead('c');

        expect(isRead('c'), isTrue);
        expect(events.last, isA<MarkUnreadFailed>());
      },
    );
  });

  group('mark all read', () {
    test('is optimistic and counts down to zero at once', () async {
      repo.saveGate = Completer();
      final saving = controller().markAllRead();

      expect(unread(), 0);
      expect(
        container.read(noticesControllerProvider).requireValue.isMarkingAll,
        isTrue,
      );

      repo.saveGate!.complete();
      await saving;
      expect(unread(), 0);
      expect(
        container.read(noticesControllerProvider).requireValue.isMarkingAll,
        isFalse,
      );
    });

    test('rolls back only what it changed when the save fails', () async {
      repo.failNextSave = const NoticeNetworkFailure();
      await controller().markAllRead();

      expect(isRead('a'), isFalse);
      expect(isRead('b'), isFalse);
      expect(isRead('c'), isTrue, reason: 'c was already read before');
      expect(unread(), 2);
      expect(events.single, isA<MarkAllReadFailed>());
    });

    test('is blocked while it is already running', () async {
      repo.saveGate = Completer();
      final first = controller().markAllRead();
      final second = controller().markAllRead();
      repo.saveGate!.complete();
      await Future.wait([first, second]);

      expect(repo.markAllReadCalls, 1);
    });

    test('does nothing when everything is already read', () async {
      await controller().markAllRead();
      await controller().markAllRead();
      expect(repo.markAllReadCalls, 1);
    });
  });

  group('filters', () {
    test('Unread hides read notices but keeps the open one visible', () async {
      container
          .read(noticeFiltersControllerProvider.notifier)
          .setReadFilter(NoticeFilter.unread);
      expect(container.read(visibleNoticesProvider).map((n) => n.id), [
        'a',
        'b',
      ]);

      controller().toggleOpen('a');
      await pumpEventQueue();
      expect(container.read(visibleNoticesProvider).map((n) => n.id), [
        'a',
        'b',
      ], reason: 'the open notice stays while it is being read');

      controller().toggleOpen('a');
      expect(container.read(visibleNoticesProvider).map((n) => n.id), ['b']);
    });

    test('category filter narrows the list', () {
      container
          .read(noticeFiltersControllerProvider.notifier)
          .setCategory(NoticeCategory.exams);
      expect(container.read(visibleNoticesProvider).map((n) => n.id), ['a']);
    });

    test('the badge counts every unread notice, whatever the filter', () {
      container
          .read(noticeFiltersControllerProvider.notifier)
          .setCategory(NoticeCategory.exams);
      expect(unread(), 2);
    });
  });
}
