import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('app boots into the notices screen', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: EasyLocalization(
          supportedLocales: AppLocales.supported,
          path: AppLocales.path,
          fallbackLocale: AppLocales.fallback,
          startLocale: AppLocales.english,
          child: const NoticeApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notices'), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
