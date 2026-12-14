import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';

part 'notice_feed.freezed.dart';

/// One answer from the notices API.
///
/// [serverTime] is the server's "now", so relative times ("2 h ago") are
/// measured against the same clock the notices were stamped with.
@freezed
abstract class NoticeFeed with _$NoticeFeed {
  const factory NoticeFeed({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticeFeed;
}
