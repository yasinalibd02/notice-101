import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/features/notices/data/mock/mock_notice_server.dart';
import 'package:notice_101/features/notices/data/notices_data_providers.dart';

import 'tour_helpers.dart';

/// Visits every screen in the brief and signals when to capture it.
/// Run with `scripts/capture_screenshots.sh`.
void main() {
  setUpTourBinding();

  testWidgets('screenshot tour', (tester) async {
    await launchApp(tester);

    // Loading: the mock API takes 5 seconds.
    await wait(tester, 800);
    await shot(tester, '01_loading');

    await waitFor(tester, find.text('Class rescheduled'));
    await shot(tester, '02_notices');

    // Opened in place.
    await tapAndWait(tester, find.text('Class rescheduled'));
    await shot(tester, '03_notice_opened');
    await tapAndWait(tester, find.text('Class rescheduled'));

    // Save failed, rolled back, Retry offered.
    await openMenuItem(tester, 'Fail next save');
    await tapAndWait(tester, find.text('Exam reminder'), milliseconds: 1600);
    await shot(tester, '04_save_failed');
    await tapAndWait(tester, find.text('RETRY'), milliseconds: 1500);
    await tapAndWait(tester, find.text('Exam reminder'));

    // Swipe with Undo.
    await tester.drag(
      find.text('Model Test 1 results out'),
      const Offset(-300, 0),
    );
    await wait(tester, 700);
    await shot(tester, '09_swipe_undo');
    await tapAndWait(tester, find.text('UNDO'), milliseconds: 1500);

    // Attachment chip.
    await tapAndWait(tester, find.text('Exam routine published'));
    await shot(tester, '10_attachment');
    await tapAndWait(tester, find.text('Exam routine published'));

    // Category filter.
    await tapAndWait(tester, find.text('Exams'));
    await shot(tester, '08_category_filter');
    await tapAndWait(tester, find.text('Exams'));

    // Bangla.
    await openMenuItem(tester, 'বাংলায় দেখুন');
    await wait(tester, 800);
    await shot(tester, '11_bangla');
    await tapAndWait(tester, find.byTooltip('আরও অপশন'));
    await tapAndWait(tester, find.text('Switch to English').last);
    await wait(tester, 800);

    // Dark mode (the script flips the simulator's appearance).
    await shot(tester, '12_dark', dark: true);

    // All caught up.
    await tapAndWait(tester, find.text('Mark all read'), milliseconds: 1500);
    await tapAndWait(tester, find.text('Unread'));
    await shot(tester, '07_all_caught_up');
    await tapAndWait(tester, find.text('Show all notices'));

    // Error: the debug switch reloads at once and fails.
    await openMenuItem(tester, 'Fail next load');
    await waitFor(tester, find.text("Couldn't load notices"));
    await shot(tester, '05_error');
    await tapAndWait(tester, find.text('Retry'));
    await waitFor(tester, find.text('Class rescheduled'));

    // Empty: the same app with a mock API that returns no notices.
    await launchApp(
      tester,
      extraOverrides: [
        mockNoticeServerProvider.overrideWithValue(
          MockNoticeServer(
            loadSeed: () async => jsonEncode({
              'server_time': DateTime.now().toUtc().toIso8601String(),
              'notices': <Object>[],
            }),
          ),
        ),
      ],
    );
    await waitFor(tester, find.text('No notices yet'));
    await shot(tester, '06_empty');

    expect(find.byType(Scaffold), findsOneWidget);
  });
}
