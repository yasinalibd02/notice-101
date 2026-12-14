import 'package:notice_101/features/notices/data/dto/notice_dto.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';

extension NoticeDtoMapper on NoticeDto {
  Notice toDomain() => Notice(
    id: id,
    category: _parseCategory(category),
    title: LocalizedText(en: titleEn, bn: titleBn),
    body: LocalizedText(en: bodyEn, bn: bodyBn),
    publishedAt: publishedAt,
    isRead: isRead,
    link: link,
  );
}

/// Unknown categories from the server fall back to "general" instead of crashing.
NoticeCategory _parseCategory(String raw) => NoticeCategory.values.firstWhere(
  (c) => c.name == raw,
  orElse: () => NoticeCategory.general,
);
