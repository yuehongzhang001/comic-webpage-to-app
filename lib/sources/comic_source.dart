import 'models/parsed_chapter.dart';
import 'models/parsed_comic.dart';
import 'models/parsed_image.dart';

/// A single site adapter. All selectors, API paths, and other
/// site-specific knowledge must live inside a concrete implementation of
/// this interface — never in the UI or in repositories.
abstract class ComicSource {
  /// Stable identifier stored as `Comic.sourceId`, e.g. `"mangadex"`.
  String get id;

  /// Whether this source can handle the given directory-page URL.
  bool matches(Uri uri);

  /// Parses comic metadata and the full chapter list in one request/flow.
  Future<ParsedComic> parseComic(String comicUrl);

  /// Re-fetches just the chapter list (used by "刷新章节目录").
  Future<List<ParsedChapter>> parseChapters(String comicUrl);

  /// Parses every image for a single chapter, in reading order.
  Future<List<ParsedImage>> parseChapterImages(String chapterUrl);
}
