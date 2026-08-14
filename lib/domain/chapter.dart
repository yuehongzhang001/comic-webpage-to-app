import 'chapter_parse_status.dart';

class Chapter {
  const Chapter({
    required this.id,
    required this.comicId,
    required this.title,
    required this.sourceUrl,
    required this.chapterOrder,
    required this.parseStatus,
    required this.updatedAt,
    this.parsedAt,
  });

  final String id;
  final String comicId;
  final String title;
  final String sourceUrl;
  final int chapterOrder;
  final ChapterParseStatus parseStatus;
  final DateTime updatedAt;
  final DateTime? parsedAt;

  Chapter copyWith({
    ChapterParseStatus? parseStatus,
    DateTime? updatedAt,
    DateTime? parsedAt,
  }) {
    return Chapter(
      id: id,
      comicId: comicId,
      title: title,
      sourceUrl: sourceUrl,
      chapterOrder: chapterOrder,
      parseStatus: parseStatus ?? this.parseStatus,
      updatedAt: updatedAt ?? this.updatedAt,
      parsedAt: parsedAt ?? this.parsedAt,
    );
  }
}
