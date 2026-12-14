import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';
import 'package:notice_101/core/router/app_router.dart';
import 'package:notice_101/core/theme/app_theme.dart';

class NoticeApp extends ConsumerWidget {
  const NoticeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      onGenerateTitle: (_) => LocaleKeys.app_title.tr(),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      localizationsDelegates: [
        // Material widgets moved to material_ui in Flutter 3.47, and only its
        // own delegates provide Material/Cupertino strings for Bangla.
        ...GlobalMaterialLocalizations.delegates,
        ...context.localizationDelegates,
      ],
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      routerConfig: router,
    );
  }
}
