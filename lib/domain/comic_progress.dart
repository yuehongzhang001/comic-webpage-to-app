/// Where a comic is being read: one chapter, one position inside it.
///
/// A comic has at most one of these. Reopening the comic resumes [chapterId]
/// at [lastImageIndex]; opening any other chapter replaces the whole record,
/// so an older chapter never keeps a position of its own.
class ComicProgress {
  const ComicProgress({
    required this.comicId,
    required this.chapterId,
    required this.lastImageIndex,
    required this.lastScrollOffset,
    required this.updatedAt,
  });

  final String comicId;
  final String chapterId;
  final int lastImageIndex;
  final double lastScrollOffset;
  final DateTime updatedAt;

  /// Position to resume [chapterId] at, or 0 for any other chapter.
  int startIndexFor(String chapterId) =>
      chapterId == this.chapterId ? lastImageIndex : 0;
}
