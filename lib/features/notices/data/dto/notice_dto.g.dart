// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NoticeDto _$NoticeDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_NoticeDto',
  json,
  ($checkedConvert) {
    final val = _NoticeDto(
      id: $checkedConvert('id', (v) => v as String),
      category: $checkedConvert('category', (v) => v as String),
      titleEn: $checkedConvert('title_en', (v) => v as String),
      titleBn: $checkedConvert('title_bn', (v) => v as String),
      bodyEn: $checkedConvert('body_en', (v) => v as String),
      bodyBn: $checkedConvert('body_bn', (v) => v as String),
      publishedAt: $checkedConvert(
        'published_at',
        (v) => DateTime.parse(v as String),
      ),
      isRead: $checkedConvert('is_read', (v) => v as bool),
      link: $checkedConvert('link', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {
    'titleEn': 'title_en',
    'titleBn': 'title_bn',
    'bodyEn': 'body_en',
    'bodyBn': 'body_bn',
    'publishedAt': 'published_at',
    'isRead': 'is_read',
  },
);

Map<String, dynamic> _$NoticeDtoToJson(_NoticeDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': instance.category,
      'title_en': instance.titleEn,
      'title_bn': instance.titleBn,
      'body_en': instance.bodyEn,
      'body_bn': instance.bodyBn,
      'published_at': instance.publishedAt.toIso8601String(),
      'is_read': instance.isRead,
      'link': instance.link,
    };

_NoticesResponseDto _$NoticesResponseDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_NoticesResponseDto', json, ($checkedConvert) {
      final val = _NoticesResponseDto(
        serverTime: $checkedConvert(
          'server_time',
          (v) => DateTime.parse(v as String),
        ),
        notices: $checkedConvert(
          'notices',
          (v) => (v as List<dynamic>)
              .map((e) => NoticeDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    }, fieldKeyMap: const {'serverTime': 'server_time'});

Map<String, dynamic> _$NoticesResponseDtoToJson(_NoticesResponseDto instance) =>
    <String, dynamic>{
      'server_time': instance.serverTime.toIso8601String(),
      'notices': instance.notices.map((e) => e.toJson()).toList(),
    };

_ReadStateResponseDto _$ReadStateResponseDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_ReadStateResponseDto', json, ($checkedConvert) {
  final val = _ReadStateResponseDto(
    id: $checkedConvert('id', (v) => v as String),
    isRead: $checkedConvert('is_read', (v) => v as bool),
  );
  return val;
}, fieldKeyMap: const {'isRead': 'is_read'});

Map<String, dynamic> _$ReadStateResponseDtoToJson(
  _ReadStateResponseDto instance,
) => <String, dynamic>{'id': instance.id, 'is_read': instance.isRead};

_MarkAllReadResponseDto _$MarkAllReadResponseDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_MarkAllReadResponseDto', json, ($checkedConvert) {
  final val = _MarkAllReadResponseDto(
    updated: $checkedConvert('updated', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$MarkAllReadResponseDtoToJson(
  _MarkAllReadResponseDto instance,
) => <String, dynamic>{'updated': instance.updated};
