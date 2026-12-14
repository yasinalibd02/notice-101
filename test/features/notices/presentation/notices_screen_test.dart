import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/failures/notice_failure.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_skeleton_list.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  setUpAll(setUpLocalization);

  late FakeNoticeRepository repo;

  setUp(() {
    repo = FakeNoticeRepository([
      fakeNotice(
        'a',
        minutesAgo: 120,
        link: 'https://example.com/files/routine.pdf',
      ),
      fakeNotice('b', minutesAgo: 60 * 30, category: NoticeCategory.exams),
      fakeNotice('c', isRead: true, minutesAgo: 60 * 50),
    ]);
  });

  Finder badge(String count) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(count));

  testWidgets('shows the skeleton while loading, then the list', (
    tester,
  ) async {
    repo.fetchGate = Completer();
    await pumpNoticeApp(tester, repo, settle: false);

    expect(find.byType(NoticeSkeletonList), findsOneWidget);
    expect(find.text('Title a'), findsNothing);

    repo.fetchGate!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(NoticeSkeletonList), findsNothing);
    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('unread notices show "New" and the badge counts them', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repo);

    expect(find.text('New'), findsNWidgets(2));
    expect(badge('2'), findsOneWidget);
    expect(find.text('2 h ago · General'), findsOneWidget);
  });

  testWidgets('tapping a notice opens it in place and marks it read', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repo);
    expect(find.text('Body a'), findsNothing);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    expect(find.text('Body a'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(badge('1'), findsOneWidget);
    expect(repo.markReadCalls, ['a']);
  });

  testWidgets('a failed save rolls back and offers Retry in a snackbar', (
    tester,
  ) async {
    repo.failNextSave = const NoticeServerFailure(503);
    await pumpNoticeApp(tester, repo);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2), reason: 'unread again');
    expect(badge('2'), findsOneWidget);

    await tester.tap(find.text('RETRY'));
    await tester.pumpAndSettle();

    expect(badge('1'), findsOneWidget);
    expect(repo.markReadCalls, ['a', 'a']);
  });

  testWidgets('load error shows a friendly message and Retry recovers', (
    tester,
  ) async {
    repo.failNextFetch = const NoticeNetworkFailure();
    await pumpNoticeApp(tester, repo);

    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text('Check your connection and try again.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('"Fail next load" in the debug menu reloads into the error', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repo);
    repo.failNextFetch = const NoticeServerFailure(503);

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fail next load'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text('Title a'), findsNothing);
  });

  testWidgets('no notices shows the empty state', (tester) async {
    await pumpNoticeApp(tester, FakeNoticeRepository([]));

    expect(find.text('No notices yet'), findsOneWidget);
    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets('Unread filter shows "all caught up" after Mark all read', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repo);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsNothing);

    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    expect(find.text("You're all caught up"), findsOneWidget);

    await tester.tap(find.text('Show all notices'));
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('pull to refresh reloads the list', (tester) async {
    await pumpNoticeApp(tester, repo);

    await tester.fling(find.text('Title a'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(repo.fetchCalls, 2);
  });

  testWidgets('Bangla shows Bangla text and digits', (tester) async {
    await pumpNoticeApp(tester, repo, locale: AppLocales.bangla);

    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('শিরোনাম a'), findsOneWidget);
    expect(badge('২'), findsOneWidget);
    expect(find.text('নতুন'), findsNWidgets(2));
  });

  testWidgets('category chips filter the list', (tester) async {
    await pumpNoticeApp(tester, repo);

    await tester.tap(find.text('Exams'));
    await tester.pumpAndSettle();
    expect(find.text('Title b'), findsOneWidget);
    expect(find.text('Title a'), findsNothing);

    // Tapping the selected category clears it.
    await tester.tap(find.text('Exams'));
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('swiping flips read state and Undo restores it', (tester) async {
    await pumpNoticeApp(tester, repo);

    await tester.drag(find.text('Title a'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Marked as read'), findsOneWidget);
    expect(badge('1'), findsOneWidget);
    expect(find.text('Title a'), findsOneWidget, reason: 'card stays');

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();

    expect(badge('2'), findsOneWidget);
    expect(repo.markReadCalls, ['a']);
    expect(repo.markUnreadCalls, ['a']);
  });

  testWidgets('a notice with a link shows an attachment chip when open', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repo);
    expect(find.text('Attachment · routine.pdf'), findsNothing);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    expect(find.text('Attachment · routine.pdf'), findsOneWidget);
  });
}
