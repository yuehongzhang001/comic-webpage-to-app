import 'chapter_parse_status.dart';

class Chapter {
  const Chapter({
    required this.id,
    required this.comicId,
    required this.title,
    required this.sourceUrl,
    required this.chapterOrder,
    required this.parseStatus,
    required this.isRead,
    required this.lastImageIndex,
    required this.lastScrollOffset,
    this.parsedAt,
  });

  final String id;
  final String comicId;
  final String title;
  final String sourceUrl;
  final int chapterOrder;
  final ChapterParseStatus parseStatus;
  final bool isRead;
  final int lastImageIndex;
  final double lastScrollOffset;
  final DateTime? parsedAt;

  Chapter copyWith({
    ChapterParseStatus? parseStatus,
    bool? isRead,
    int? lastImageIndex,
    double? lastScrollOffset,
    DateTime? parsedAt,
  }) {
    return Chapter(
      id: id,
      comicId: comicId,
      title: title,
      sourceUrl: sourceUrl,
      chapterOrder: chapterOrder,
      parseStatus: parseStatus ?? this.parseStatus,
      isRead: isRead ?? this.isRead,
      lastImageIndex: lastImageIndex ?? this.lastImageIndex,
      lastScrollOffset: lastScrollOffset ?? this.lastScrollOffset,
      parsedAt: parsedAt ?? this.parsedAt,
    );
  }
}
