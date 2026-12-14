import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

/// Wire shapes of the notices API (snake_case keys, see build.yaml).

@freezed
abstract class NoticeDto with _$NoticeDto {
  const factory NoticeDto({
    required String id,
    required String category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    String? link,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);
}

/// `GET /notices` and `GET /notices?filter=unread`.
@freezed
abstract class NoticesResponseDto with _$NoticesResponseDto {
  const factory NoticesResponseDto({
    required DateTime serverTime,
    required List<NoticeDto> notices,
  }) = _NoticesResponseDto;

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseDtoFromJson(json);
}

/// `POST /notices/{id}/read` and `POST /notices/{id}/unread`.
@freezed
abstract class ReadStateResponseDto with _$ReadStateResponseDto {
  const factory ReadStateResponseDto({
    required String id,
    required bool isRead,
  }) = _ReadStateResponseDto;

  factory ReadStateResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ReadStateResponseDtoFromJson(json);
}

/// `POST /notices/read-all`.
@freezed
abstract class MarkAllReadResponseDto with _$MarkAllReadResponseDto {
  const factory MarkAllReadResponseDto({required int updated}) =
      _MarkAllReadResponseDto;

  factory MarkAllReadResponseDto.fromJson(Map<String, dynamic> json) =>
      _$MarkAllReadResponseDtoFromJson(json);
}
