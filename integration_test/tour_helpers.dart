import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app.dart';
import 'package:notice_101/bootstrap.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/core/storage/key_value_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared setup for the scripted tours that capture screenshots and the
/// screen recording on a real simulator. They drive the real app (real mock
/// API, real delays); a shell script listens for the `SHOT:` lines.

void setUpTourBinding() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Render in real time so animations look as they do for a user.
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
}

/// Starts the real app with fresh storage.
Future<void> launchApp(
  WidgetTester tester, {
  List<Override> extraOverrides = const [],
}) async {
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );
  await prefs.clear();

  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        ...appOverrides(store: SharedPreferencesStore(prefs)),
        ...extraOverrides,
      ],
      child: EasyLocalization(
        supportedLocales: AppLocales.supported,
        path: AppLocales.path,
        fallbackLocale: AppLocales.fallback,
        startLocale: AppLocales.english,
        child: const NoticeApp(),
      ),
    ),
  );
}

/// Lets real time pass while frames keep rendering.
Future<void> wait(WidgetTester tester, int milliseconds) async {
  await Future<void>.delayed(Duration(milliseconds: milliseconds));
  await tester.pump();
}

/// Waits (in real time) until [finder] shows up.
Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final end = DateTime.now().add(timeout);
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) {
      throw TestFailure('Timed out waiting for $finder');
    }
    await wait(tester, 100);
  }
}

/// Tells the listening script to take a screenshot, then holds still.
Future<void> shot(WidgetTester tester, String name, {bool dark = false}) async {
  await wait(tester, 400);
  debugPrint('SHOT:$name${dark ? ':DARK' : ''}');
  await wait(tester, dark ? 4000 : 1800);
}

Future<void> tapAndWait(
  WidgetTester tester,
  Finder finder, {
  int milliseconds = 600,
}) async {
  await tester.tap(finder);
  await wait(tester, milliseconds);
}

Future<void> openMenuItem(WidgetTester tester, String label) async {
  await tapAndWait(tester, find.byTooltip('More options'));
  await tapAndWait(tester, find.text(label).last);
}
