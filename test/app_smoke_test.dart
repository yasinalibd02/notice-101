import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fake_notice_repository.dart';
import 'helpers/pump_app.dart';

void main() {
  setUpAll(setUpLocalization);

  testWidgets('app boots into the notices screen', (tester) async {
    await pumpNoticeApp(tester, FakeNoticeRepository([fakeNotice('a')]));

    expect(find.text('Notices'), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
