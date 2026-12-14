import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/debug/debug_failures.dart';
import 'package:notice_101/core/l10n/app_locales.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';
import 'package:notice_101/core/theme/app_tokens.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';

enum _MenuAction { switchLanguage, failNextLoad, failNextSave }

/// Overflow menu: language switch, plus the debug switches in debug builds.
class NoticesMenuButton extends ConsumerWidget {
  const NoticesMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debug = ref.watch(debugFailuresControllerProvider);

    return PopupMenuButton<_MenuAction>(
      tooltip: context.tr(LocaleKeys.menu_more),
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (action) => _onSelected(context, ref, action),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _MenuAction.switchLanguage,
          child: Row(
            children: [
              const Icon(Icons.translate_rounded),
              SizedBox(width: context.spacing.md),
              Text(context.tr(LocaleKeys.menu_switch_language)),
            ],
          ),
        ),
        if (kDebugMode) ...[
          const PopupMenuDivider(),
          PopupMenuItem(
            enabled: false,
            height: context.spacing.xxl,
            child: Text(
              context.tr(LocaleKeys.menu_debug_header),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
          CheckedPopupMenuItem(
            value: _MenuAction.failNextLoad,
            checked: debug.failNextLoad,
            child: Text(context.tr(LocaleKeys.menu_fail_next_load)),
          ),
          CheckedPopupMenuItem(
            value: _MenuAction.failNextSave,
            checked: debug.failNextSave,
            child: Text(context.tr(LocaleKeys.menu_fail_next_save)),
          ),
        ],
      ],
    );
  }

  void _onSelected(BuildContext context, WidgetRef ref, _MenuAction action) {
    final debug = ref.read(debugFailuresControllerProvider.notifier);
    final current = ref.read(debugFailuresControllerProvider);
    switch (action) {
      case _MenuAction.switchLanguage:
        final isBangla = context.locale == AppLocales.bangla;
        context.setLocale(isBangla ? AppLocales.english : AppLocales.bangla);
      case _MenuAction.failNextLoad:
        final enable = !current.failNextLoad;
        debug.setFailNextLoad(enabled: enable);
        // Reload straight away so the skeleton and then the error screen
        // show (a pull to refresh would only show a snackbar).
        if (enable) {
          unawaited(ref.read(noticesControllerProvider.notifier).retry());
        }
      case _MenuAction.failNextSave:
        debug.setFailNextSave(enabled: !current.failNextSave);
    }
  }
}
