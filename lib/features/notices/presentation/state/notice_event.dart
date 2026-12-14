/// One-shot messages from the controller to the screen (snackbars).
///
/// These are plain classes on purpose: each event is a new instance, so the
/// same failure twice in a row still shows the snackbar twice.
sealed class NoticeEvent {
  const NoticeEvent();
}

/// Saving a notice as read failed; it is unread again. Offer Retry.
final class MarkReadFailed extends NoticeEvent {
  const MarkReadFailed(this.noticeId);

  final String noticeId;
}

/// "Mark all read" failed; everything it changed is unread again. Offer Retry.
final class MarkAllReadFailed extends NoticeEvent {
  const MarkAllReadFailed();
}

/// Pull to refresh failed, but the list on screen is still good.
final class RefreshFailed extends NoticeEvent {
  const RefreshFailed();
}
