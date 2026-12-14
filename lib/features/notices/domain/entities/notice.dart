import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory { exams, classes, general }

/// Text that exists in both app languages.
@freezed
abstract class LocalizedText with _$LocalizedText {
  const factory LocalizedText({required String en, required String bn}) =
      _LocalizedText;

  const LocalizedText._();

  /// Picks the text for a language code, falling back to English.
  String of(String languageCode) => languageCode == 'bn' ? bn : en;
}

@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required LocalizedText title,
    required LocalizedText body,
    required DateTime publishedAt,
    required bool isRead,
    String? link,
  }) = _Notice;

  const Notice._();

  bool get hasLink => link != null && link!.isNotEmpty;
}
