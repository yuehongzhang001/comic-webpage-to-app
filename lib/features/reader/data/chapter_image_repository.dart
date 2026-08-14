import 'package:flutter/foundation.dart';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/images/reader_image_cache.dart';
import '../../../core/errors/app_exception.dart';
import '../../../domain/chapter.dart';
import '../../../domain/chapter_parse_status.dart';
import '../../../domain/comic.dart';
import '../../../domain/comic_image.dart';
import '../../../sources/source_registry.dart';

const _uuid = Uuid();

/// How far back [ChapterImageRepository.onChapterSettled] sweeps when evicting.
///
/// It used to re-evict *every* earlier chapter on each settle, so a reader 300
/// chapters in paid 300 image queries plus a `removeFile` per image — on the
/// main isolate, ten seconds after opening a chapter, i.e. while they were
/// still scrolling. Anything further back than this window was already evicted
/// when the reader passed through it.
const _evictLookbackChapters = 10;

/// Parses and caches a single chapter's images.
///
/// Never called for a whole comic at once — only for the chapter the user
/// just opened (see 第廿一节: don't pre-parse or batch-parse chapters).
class ChapterImageRepository {
  ChapterImageRepository(this._db, this._registry, {CacheManager? cacheManager})
      : _cacheManager = cacheManager ?? DefaultCacheManager();

  final AppDatabase _db;
  final ComicSourceRegistry _registry;

  /// Same cache store [CachedNetworkImage] reads from by default (keyed by
  /// image URL), so bytes downloaded here are picked up without a second
  /// fetch, and eviction here actually frees what the reader displayed.
  final CacheManager _cacheManager;

  Future<List<ComicImage>> getCachedImages(String chapterId) =>
      _db.getChapterImages(chapterId);

  /// Loads images for [chapterId], parsing from the source if not already
  /// cached (or when [forceReparse] is set, e.g. after a broken-link retry).
  Future<List<ComicImage>> loadImages({
    required String chapterId,
    required String chapterSourceUrl,
    required String comicSourceUrl,
    bool forceReparse = false,
  }) async {
    if (!forceReparse) {
      final cached = await getCachedImages(chapterId);
      if (cached.isNotEmpty) return cached;
    }

    final source = _registry.findSource(comicSourceUrl);
    if (source == null) throw const UnsupportedSourceException();

    await _db.setChapterParseStatus(chapterId, ChapterParseStatus.parsing);
    try {
      final parsed = await source.parseChapterImages(chapterSourceUrl);
      if (parsed.isEmpty) {
        throw const ChapterImagesNotFoundException();
      }

      final images = [
        for (final p in parsed)
          ComicImage(
            id: _uuid.v4(),
            chapterId: chapterId,
            imageOrder: p.order,
            url: p.url,
            referer: p.referer ?? chapterSourceUrl,
            headers: p.headers,
          ),
      ];
      // Debug builds only: this joins a line per page, and `debugPrint`
      // throttles the overflow onto later frames via timers on the UI
      // isolate — not something to pay for while the reader is scrolling.
      if (kDebugMode) {
        debugPrint(
          '[ChapterImageRepository] loadImages chapter=$chapterId: caching ${images.length} image(s):\n'
          '${images.map((i) => '  order=${i.imageOrder} url=${i.url} referer=${i.referer} headers=${i.headers}').join('\n')}',
        );
      }

      await _db.replaceChapterImages(chapterId, images);
      await _db.setChapterParseStatus(
        chapterId,
        ChapterParseStatus.parsed,
        parsedAt: DateTime.now(),
      );
      return images;
    } catch (_) {
      await _db.setChapterParseStatus(chapterId, ChapterParseStatus.failed);
      rethrow;
    }
  }

  /// Called once the reader considers [chapter] the user's settled position
  /// (the reader page only does this after a dwell delay, so a quick
  /// back-and-forth doesn't trigger needless downloads/evictions).
  ///
  /// Prefetches the next chapter's image bytes so it opens instantly, and
  /// evicts every earlier chapter's cached bytes for this comic to keep
  /// on-disk usage bounded to roughly "current + next" — never the DB rows
  /// or parse status, just the downloaded image files.
  Future<void> onChapterSettled({
    required Comic comic,
    required Chapter chapter,
  }) async {
    final chapters = await _db.getChapters(comic.id);
    final index = chapters.indexWhere((c) => c.id == chapter.id);
    if (index == -1) return;

    final from = (index - _evictLookbackChapters).clamp(0, index);
    for (final earlier in chapters.sublist(from, index)) {
      await _evictChapterImages(earlier.id);
    }

    if (index + 1 < chapters.length) {
      await _prefetchChapter(comic, chapters[index + 1]);
    }
  }

  /// Evicts every chapter's cached image bytes for [comicId] — used when the
  /// user archives a finished comic. Leaves the DB rows (chapters, parse
  /// status, read progress) untouched; only frees the downloaded files.
  Future<void> evictComicImages(String comicId) async {
    final chapters = await _db.getChapters(comicId);
    for (final chapter in chapters) {
      await _evictChapterImages(chapter.id);
    }
  }

  Future<void> _prefetchChapter(Comic comic, Chapter chapter) async {
    try {
      final images = await loadImages(
        chapterId: chapter.id,
        chapterSourceUrl: chapter.sourceUrl,
        comicSourceUrl: comic.sourceUrl,
      );
      for (final image in images) {
        await _cacheManager.downloadFile(
          image.url,
          authHeaders: {
            'Referer': image.referer ?? chapter.sourceUrl,
            ...image.headers,
          },
        );
      }
    } catch (_) {
      // Best-effort: a failed prefetch just means the reader falls back to
      // loading the image on demand when the user gets there.
    }
  }

  Future<void> _evictChapterImages(String chapterId) async {
    final images = await getCachedImages(chapterId);
    for (final image in images) {
      ReaderImageCache.evictUrl(image.url);
      await _cacheManager.removeFile(image.url);
    }
  }
}
