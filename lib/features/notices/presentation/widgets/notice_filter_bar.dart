import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';
import 'package:notice_101/core/theme/app_tokens.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_ui_providers.dart';
import 'package:notice_101/features/notices/presentation/formatting/notice_formatting.dart';

/// All / Unread chips, then category chips (Exams / Classes / General).
class NoticeFilterBar extends ConsumerWidget {
  const NoticeFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(noticeFiltersControllerProvider);
    final controller = ref.read(noticeFiltersControllerProvider.notifier);
    final spacing = context.spacing;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        spacing.lg,
        spacing.xs,
        spacing.lg,
        spacing.sm,
      ),
      child: Wrap(
        spacing: spacing.sm,
        runSpacing: spacing.sm,
        children: [
          FilterOptionChip(
            label: context.tr(LocaleKeys.filters_all),
            selected: filters.readFilter == NoticeFilter.all,
            onSelected: () => controller.setReadFilter(NoticeFilter.all),
          ),
          FilterOptionChip(
            label: context.tr(LocaleKeys.filters_unread),
            selected: filters.readFilter == NoticeFilter.unread,
            onSelected: () => controller.setReadFilter(NoticeFilter.unread),
          ),
          // Categories work on top of All/Unread. Tap a selected one to clear it.
          for (final category in NoticeCategory.values)
            FilterOptionChip(
              label: category.label(context),
              selected: filters.category == category,
              onSelected: () => controller.setCategory(
                filters.category == category ? null : category,
              ),
            ),
        ],
      ),
    );
  }
}

/// Pill chip styled like the wireframe: filled when selected.
class FilterOptionChip extends StatelessWidget {
  const FilterOptionChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      side: BorderSide(color: selected ? scheme.primary : scheme.outline),
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: selected ? scheme.onPrimary : scheme.onSurface,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}
