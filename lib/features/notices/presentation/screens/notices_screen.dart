import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';
import 'package:notice_101/core/theme/app_tokens.dart';

/// The single notices screen. Placeholder until the list is built.
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.notices_title.tr())),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(spacing.xl),
          child: Text(
            LocaleKeys.notices_placeholder.tr(),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: context.appColors.muted),
          ),
        ),
      ),
    );
  }
}
