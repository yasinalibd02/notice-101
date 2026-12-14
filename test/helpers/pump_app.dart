import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> setUpLocalization() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();
}

/// Pumps the whole app with [repository] behind the notices contract.
/// Set [settle] to false when something keeps animating (the skeleton).
Future<void> pumpNoticeApp(
  WidgetTester tester,
  NoticeRepository repository, {
  Locale locale = AppLocales.english,
  bool settle = true,
}) async {
  // easy_localization reads its JSON files with real I/O, which never
  // finishes on the test's fake clock after the first test. Mounting the app
  // inside runAsync gives that load a real moment to complete.
  await tester.runAsync(() async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
        child: EasyLocalization(
          supportedLocales: AppLocales.supported,
          path: AppLocales.path,
          fallbackLocale: AppLocales.fallback,
          startLocale: locale,
          saveLocale: false,
          child: const NoticeApp(),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });

  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}
