import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../../../domain/chapter.dart';
import '../../../domain/chapter_parse_status.dart';
import '../../../domain/comic.dart';
import '../../../domain/comic_progress.dart';
import '../../../sources/models/parsed_comic.dart';
import '../../../sources/source_registry.dart';

const _uuid = Uuid();

/// Coordinates comic/chapter persistence with site parsing. UI code and
/// other features must go through this repository rather than touching
/// [ComicSourceRegistry] or [AppDatabase] directly.
class ComicRepository {
  ComicRepository(this._db, this._registry);

  final AppDatabase _db;
  final ComicSourceRegistry _registry;

  Stream<List<Comic>> watchLibrary() => _db.watchLibrary();

  Stream<List<Comic>> watchArchivedLibrary() => _db.watchArchivedLibrary();

  Future<Comic?> getComic(String id) => _db.getComic(id);

  Stream<Comic?> watchComic(String id) => _db.watchComic(id);

  Future<List<Chapter>> getChapters(String comicId) => _db.getChapters(comicId);

  Stream<List<Chapter>> watchChapters(String comicId) => _db.watchChapters(comicId);

  Future<Chapter?> getChapter(String id) => _db.getChapter(id);

  /// Fetches comic info + chapter list from the matching source without
  /// writing anything — used to show the "解析结果预览" before the user
  /// confirms saving.
  Future<ParsedComic> preview(String url) async {
    final source = _registry.findSource(url);
    if (source == null) throw const UnsupportedSourceException();
    return source.parseComic(url);
  }

  /// Persists a previously-previewed comic and its chapters.
  Future<Comic> saveComic(String url, ParsedComic parsed) async {
    final source = _registry.findSource(url);
    if (source == null) throw const UnsupportedSourceException();

    final now = DateTime.now();
    final comic = Comic(
      id: _uuid.v4(),
      title: parsed.title,
      sourceUrl: url,
      sourceId: source.id,
      coverUrl: parsed.coverUrl,
      createdAt: now,
      updatedAt: now,
    );
    await _db.upsertComic(comic);

    final chapters = [
      for (final c in parsed.chapters)
        Chapter(
          id: _uuid.v4(),
          comicId: comic.id,
          title: c.title,
          sourceUrl: c.url,
          chapterOrder: c.order,
          parseStatus: ChapterParseStatus.notParsed,
          updatedAt: DateTime.now(),
        ),
    ];
    await _db.mergeChapters(
      comic.id,
      chapters,
      comicSourceId: comic.sourceId,
      comicSourceUrl: comic.sourceUrl,
    );

    return comic;
  }

  Future<void> deleteComic(String id) => _db.deleteComic(id);

  /// Refreshes the chapter directory: re-fetches the list and merges in only
  /// the chapters that aren't already stored (matched by source URL), never
  /// touching existing chapters or the comic's reading progress.
  Future<void> refreshChapters(Comic comic) async {
    final source = _registry.findSource(comic.sourceUrl);
    if (source == null) throw const UnsupportedSourceException();

    final parsedChapters = await source.parseChapters(comic.sourceUrl);
    final chapters = [
      for (final c in parsedChapters)
        Chapter(
          id: _uuid.v4(),
          comicId: comic.id,
          title: c.title,
          sourceUrl: c.url,
          chapterOrder: c.order,
          parseStatus: ChapterParseStatus.notParsed,
          updatedAt: DateTime.now(),
        ),
    ];
    await _db.mergeChapters(
      comic.id,
      chapters,
      comicSourceId: comic.sourceId,
      comicSourceUrl: comic.sourceUrl,
    );
    await _db.upsertComic(comic.copyWith(updatedAt: DateTime.now()));
  }

  Future<void> setArchived(String comicId, bool archived) =>
      _db.setArchived(comicId, archived);

  // ---- Reading progress (one record per comic) ----

  Future<ComicProgress?> getProgress(String comicId) =>
      _db.getProgress(comicId);

  Stream<ComicProgress?> watchProgress(String comicId) =>
      _db.watchProgress(comicId);

  /// Records where [comicId] is being read. Replaces the comic's single
  /// progress record, so the chapter left behind keeps no position.
  Future<void> saveProgress(
    String comicId,
    String chapterId, {
    required int lastImageIndex,
    required double lastScrollOffset,
  }) {
    return _db.saveProgress(
      comicId,
      chapterId,
      lastImageIndex: lastImageIndex,
      lastScrollOffset: lastScrollOffset,
    );
  }
}
