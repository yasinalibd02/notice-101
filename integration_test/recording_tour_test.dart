import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'tour_helpers.dart';

/// A ~30-second walk through the main flows, paced for a screen recording.
/// Run with `scripts/record_demo.sh`.
void main() {
  setUpTourBinding();

  testWidgets('recording tour', (tester) async {
    // The script starts recording on this line; give it a moment.
    debugPrint('REC:START');
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    await launchApp(tester);

    // Skeleton for the 5-second load, then the list.
    await waitFor(tester, find.text('Class rescheduled'));
    await wait(tester, 1200);

    // Open a notice in place: it is read at once and the badge counts down.
    await tapAndWait(
      tester,
      find.text('Class rescheduled'),
      milliseconds: 2000,
    );
    await tapAndWait(tester, find.text('Class rescheduled'), milliseconds: 800);

    // A failed save rolls back kindly, then Retry works.
    await openMenuItem(tester, 'Fail next save');
    await tapAndWait(tester, find.text('Exam reminder'), milliseconds: 2500);
    await tapAndWait(tester, find.text('RETRY'), milliseconds: 1800);

    // Swipe to flip read state, then Undo.
    await tester.drag(
      find.text('Model Test 1 results out'),
      const Offset(-300, 0),
    );
    await wait(tester, 1500);
    await tapAndWait(tester, find.text('UNDO'), milliseconds: 1200);

    // Filters.
    await tapAndWait(tester, find.text('Unread'), milliseconds: 1500);
    await tapAndWait(tester, find.text('Exams'), milliseconds: 1500);
    await tapAndWait(tester, find.text('Exams'), milliseconds: 600);
    await tapAndWait(tester, find.text('All'), milliseconds: 800);

    // Bangla.
    await openMenuItem(tester, 'বাংলায় দেখুন');
    await wait(tester, 2500);
    debugPrint('REC:STOP');
    await Future<void>.delayed(const Duration(milliseconds: 1500));

    expect(find.byType(Scaffold), findsOneWidget);
  });
}
