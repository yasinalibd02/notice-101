import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';
import 'package:notice_101/core/theme/app_tokens.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/controllers/notice_ui_providers.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/state/notice_event.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_filter_bar.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_skeleton_list.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_status_view.dart';
import 'package:notice_101/features/notices/presentation/widgets/notices_menu_button.dart';
import 'package:notice_101/features/notices/presentation/widgets/unread_badge.dart';

/// The app's single screen.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<NoticeEvent?>(noticeEventsProvider, (_, event) {
      if (event != null) _showSnackBar(context, ref, event);
    });

    final notices = ref.watch(noticesControllerProvider);
    // First load and full reloads show the skeleton; a pull to refresh
    // (isRefreshing) keeps the list on screen.
    final showSkeleton = notices.isLoading && !notices.isRefreshing;
    final showError = !showSkeleton && notices.hasError;
    final showList = !showSkeleton && !showError;
    final hasNotices = showList && (notices.value?.notices.isNotEmpty ?? false);

    return Scaffold(
      appBar: _NoticesAppBar(showListActions: hasNotices),
      body: SafeArea(
        top: false,
        child: showSkeleton
            ? const NoticeSkeletonList()
            : showError
            ? NoticeStatusView.error(
                context,
                error: notices.error,
                onRetry: ref.read(noticesControllerProvider.notifier).retry,
              )
            : const _NoticesContent(),
      ),
    );
  }

  void _showSnackBar(BuildContext context, WidgetRef ref, NoticeEvent event) {
    final controller = ref.read(noticesControllerProvider.notifier);
    // Each event becomes a message plus one action: Retry after a failure,
    // Undo after a swipe.
    final (
      String messageKey,
      String actionKey,
      Future<void> Function() action,
    ) = switch (event) {
      MarkReadFailed(:final noticeId) => (
        LocaleKeys.snackbar_mark_read_failed,
        LocaleKeys.snackbar_retry,
        () => controller.markRead(noticeId),
      ),
      MarkUnreadFailed(:final noticeId) => (
        LocaleKeys.snackbar_mark_unread_failed,
        LocaleKeys.snackbar_retry,
        () => controller.markUnread(noticeId),
      ),
      MarkAllReadFailed() => (
        LocaleKeys.snackbar_mark_all_failed,
        LocaleKeys.snackbar_retry,
        controller.markAllRead,
      ),
      RefreshFailed() => (
        LocaleKeys.snackbar_refresh_failed,
        LocaleKeys.snackbar_retry,
        controller.refresh,
      ),
      ReadStateChanged(:final noticeId, :final isRead) => (
        isRead
            ? LocaleKeys.snackbar_marked_read
            : LocaleKeys.snackbar_marked_unread,
        LocaleKeys.snackbar_undo,
        () => isRead
            ? controller.markUnread(noticeId)
            : controller.markRead(noticeId),
      ),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.tr(messageKey)),
          persist: false,
          action: SnackBarAction(
            label: context.tr(actionKey),
            onPressed: () => unawaited(action()),
          ),
        ),
      );
  }
}

class _NoticesAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const _NoticesAppBar({required this.showListActions});

  final bool showListActions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider);
    final isMarkingAll = ref.watch(
      noticesControllerProvider.select((s) => s.value?.isMarkingAll ?? false),
    );
    final spacing = context.spacing;

    return AppBar(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.tr(LocaleKeys.notices_title)),
          if (showListActions) ...[
            SizedBox(width: spacing.sm),
            UnreadBadge(count: unread),
          ],
        ],
      ),
      actions: [
        if (showListActions)
          TextButton(
            onPressed: unread == 0 || isMarkingAll
                ? null
                : ref.read(noticesControllerProvider.notifier).markAllRead,
            child: Text(context.tr(LocaleKeys.notices_mark_all_read)),
          ),
        const NoticesMenuButton(),
        SizedBox(width: spacing.xs),
      ],
    );
  }
}

class _NoticesContent extends ConsumerWidget {
  const _NoticesContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noticesControllerProvider).requireValue;
    final visible = ref.watch(visibleNoticesProvider);
    final filters = ref.watch(noticeFiltersControllerProvider);
    final expandedId = ref.watch(expandedNoticeProvider);
    final controller = ref.read(noticesControllerProvider.notifier);
    final spacing = context.spacing;

    if (state.notices.isEmpty) {
      return RefreshIndicator(
        onRefresh: controller.refresh,
        child: _ScrollableFill(child: NoticeStatusView.empty(context)),
      );
    }

    final Widget list = visible.isEmpty
        ? _ScrollableFill(
            child: filters.readFilter == NoticeFilter.unread
                ? NoticeStatusView.caughtUp(
                    context,
                    onShowAll: () => ref
                        .read(noticeFiltersControllerProvider.notifier)
                        .setReadFilter(NoticeFilter.all),
                  )
                : NoticeStatusView.categoryEmpty(context),
          )
        : ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              spacing.lg,
              spacing.xs,
              spacing.lg,
              spacing.xxl,
            ),
            itemCount: visible.length,
            separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
            itemBuilder: (context, index) {
              final notice = visible[index];
              return NoticeCard(
                key: ValueKey(notice.id),
                notice: notice,
                now: state.serverTime,
                isExpanded: notice.id == expandedId,
                onTap: () => controller.toggleOpen(notice.id),
                onToggleRead: () => controller.toggleRead(notice.id),
              );
            },
          );

    return Column(
      children: [
        const NoticeFilterBar(),
        Expanded(
          child: RefreshIndicator(onRefresh: controller.refresh, child: list),
        ),
      ],
    );
  }
}

/// Lets a centered state view still be pulled to refresh.
class _ScrollableFill extends StatelessWidget {
  const _ScrollableFill({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: child,
      ),
    ),
  );
}
