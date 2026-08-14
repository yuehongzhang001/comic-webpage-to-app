import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/chapter.dart';
import '../../domain/chapter_parse_status.dart';
import '../../domain/comic.dart';
import '../../domain/comic_image.dart';
import '../../domain/comic_progress.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// A comic's progress paired with the natural keys the sync layer needs —
/// local ids are device-generated and never sent to the backend.
class ComicProgressForSync {
  const ComicProgressForSync({
    required this.comicSourceId,
    required this.comicSourceUrl,
    required this.chapterSourceUrl,
    required this.lastImageIndex,
    required this.lastScrollOffset,
    required this.updatedAt,
  });

  final String comicSourceId;
  final String comicSourceUrl;
  final String chapterSourceUrl;
  final int lastImageIndex;
  final double lastScrollOffset;
  final DateTime updatedAt;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'webtoapp.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

@DriftDatabase(
    tables: [Comics, Chapters, ComicImages, ReadingProgress, PendingReadingProgress])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // v4 moved reading progress off the chapter rows and onto a single
          // ReadingProgress row per comic, and dropped the unused per-chapter
          // read flag. Nothing in the old shape is worth carrying across and
          // the app hasn't shipped, so this rebuilds rather than migrates.
          // Real migrations resume from v4.
          if (from < 4) {
            for (final table in [
              'reading_progress',
              'pending_reading_progress',
              'pending_chapter_progress',
              'comic_images',
              'chapters',
              'comics',
            ]) {
              await m.database.customStatement('DROP TABLE IF EXISTS $table');
            }
            await m.createAll();
          }
        },
        // SQLite defaults `foreign_keys` to OFF, per connection — which meant
        // none of the `onDelete: cascade` declarations on these tables did
        // anything, and deleting a comic left its chapters and images behind.
        // Runs after migrations so the v4 rebuild's DROPs aren't blocked.
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );

  // ---- Comics ----

  Stream<List<Comic>> watchLibrary() {
    return (select(comics)..where((c) => c.isArchived.equals(false)))
        .watch()
        .map(
          (rows) => rows.map(_comicFromRow).toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)),
        );
  }

  Stream<List<Comic>> watchArchivedLibrary() {
    return (select(comics)..where((c) => c.isArchived.equals(true))).watch().map(
          (rows) => rows.map(_comicFromRow).toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)),
        );
  }

  Future<Comic?> getComic(String id) async {
    final row = await (select(comics)..where((c) => c.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _comicFromRow(row);
  }

  Stream<Comic?> watchComic(String id) {
    return (select(comics)..where((c) => c.id.equals(id)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _comicFromRow(row));
  }

  Future<void> upsertComic(Comic comic) {
    return into(comics).insertOnConflictUpdate(ComicsCompanion.insert(
      id: comic.id,
      title: comic.title,
      sourceUrl: comic.sourceUrl,
      sourceId: comic.sourceId,
      coverUrl: Value(comic.coverUrl),
      isArchived: Value(comic.isArchived),
      createdAt: comic.createdAt,
      updatedAt: comic.updatedAt,
    ));
  }

  Future<void> setArchived(String comicId, bool archived) {
    return (update(comics)..where((c) => c.id.equals(comicId))).write(
      ComicsCompanion(
        isArchived: Value(archived),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteComic(String id) {
    return (delete(comics)..where((c) => c.id.equals(id))).go();
  }

  // ---- Progress ----

  Future<ComicProgress?> getProgress(String comicId) async {
    final row = await (select(readingProgress)
          ..where((p) => p.comicId.equals(comicId)))
        .getSingleOrNull();
    return row == null ? null : _progressFromRow(row);
  }

  Stream<ComicProgress?> watchProgress(String comicId) {
    return (select(readingProgress)..where((p) => p.comicId.equals(comicId)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _progressFromRow(row));
  }

  /// Records where [comicId] is being read. Replaces the comic's whole
  /// progress record, so switching chapters drops the previous chapter's
  /// position rather than accumulating one per chapter.
  Future<void> saveProgress(
    String comicId,
    String chapterId, {
    required int lastImageIndex,
    required double lastScrollOffset,
    DateTime? updatedAt,
  }) {
    return into(readingProgress).insertOnConflictUpdate(
      ReadingProgressCompanion.insert(
        comicId: comicId,
        chapterId: chapterId,
        lastImageIndex: Value(lastImageIndex),
        lastScrollOffset: Value(lastScrollOffset),
        updatedAt: updatedAt ?? DateTime.now(),
      ),
    );
  }

  // ---- Chapters ----

  Future<List<Chapter>> getChapters(String comicId) async {
    final rows = await (select(chapters)
          ..where((c) => c.comicId.equals(comicId))
          ..orderBy([(c) => OrderingTerm.asc(c.chapterOrder)]))
        .get();
    return rows.map(_chapterFromRow).toList();
  }

  Future<Chapter?> getChapter(String id) async {
    final row = await (select(chapters)..where((c) => c.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _chapterFromRow(row);
  }

  Stream<List<Chapter>> watchChapters(String comicId) {
    return (select(chapters)
          ..where((c) => c.comicId.equals(comicId))
          ..orderBy([(c) => OrderingTerm.asc(c.chapterOrder)]))
        .watch()
        .map((rows) => rows.map(_chapterFromRow).toList());
  }

  /// Inserts chapters that don't already exist (matched by `comicId +
  /// sourceUrl`, never by title) and leaves existing rows untouched. Runs in a
  /// single transaction, then materialises any [PendingReadingProgress] a sync
  /// pull staged before this comic's chapter list had been scraped here.
  Future<void> mergeChapters(
    String comicId,
    List<Chapter> parsed, {
    String? comicSourceId,
    String? comicSourceUrl,
  }) async {
    await transaction(() async {
      final existing = await (select(chapters)
            ..where((c) => c.comicId.equals(comicId)))
          .get();
      final existingUrls = existing.map((e) => e.sourceUrl).toSet();

      for (final chapter in parsed) {
        if (existingUrls.contains(chapter.sourceUrl)) continue;
        await into(chapters).insert(ChaptersCompanion.insert(
          id: chapter.id,
          comicId: comicId,
          title: chapter.title,
          sourceUrl: chapter.sourceUrl,
          chapterOrder: chapter.chapterOrder,
          updatedAt: Value(chapter.updatedAt),
        ));
      }

      if (comicSourceId == null || comicSourceUrl == null) return;
      final pending = await (select(pendingReadingProgress)
            ..where((p) =>
                p.comicSourceId.equals(comicSourceId) &
                p.comicSourceUrl.equals(comicSourceUrl)))
          .getSingleOrNull();
      if (pending == null) return;

      final chapter = await (select(chapters)
            ..where((c) =>
                c.comicId.equals(comicId) &
                c.sourceUrl.equals(pending.chapterSourceUrl)))
          .getSingleOrNull();
      if (chapter == null) return;

      await into(readingProgress).insertOnConflictUpdate(
        ReadingProgressCompanion.insert(
          comicId: comicId,
          chapterId: chapter.id,
          lastImageIndex: Value(pending.lastImageIndex),
          lastScrollOffset: Value(pending.lastScrollOffset),
          updatedAt: pending.updatedAt,
        ),
      );
      await (delete(pendingReadingProgress)
            ..where((p) =>
                p.comicSourceId.equals(comicSourceId) &
                p.comicSourceUrl.equals(comicSourceUrl)))
          .go();
    });
  }

  // ---- Sync ----

  Future<ComicRow?> findComicByNaturalKey(
      String sourceId, String sourceUrl) async {
    return (select(comics)
          ..where((c) =>
              c.sourceId.equals(sourceId) & c.sourceUrl.equals(sourceUrl)))
        .getSingleOrNull();
  }

  /// Looks up a local chapter by its comic's natural key + the chapter's own
  /// `sourceUrl` (local ids are device-generated and not stable across
  /// devices, so sync must never key off them).
  Future<Chapter?> findChapterByNaturalKey(
    String comicSourceId,
    String comicSourceUrl,
    String chapterSourceUrl,
  ) async {
    final query = select(chapters).join([
      innerJoin(comics, comics.id.equalsExp(chapters.comicId)),
    ])
      ..where(comics.sourceId.equals(comicSourceId) &
          comics.sourceUrl.equals(comicSourceUrl) &
          chapters.sourceUrl.equals(chapterSourceUrl));
    final row = await query.getSingleOrNull();
    return row == null ? null : _chapterFromRow(row.readTable(chapters));
  }

  /// All local comics regardless of archive state — used to build a full
  /// sync push payload.
  Future<List<Comic>> getAllComicsForSync() async {
    final rows = await select(comics).get();
    return rows.map(_comicFromRow).toList();
  }

  /// Every comic's progress resolved to natural keys, for a push payload.
  /// One row per comic that has been opened, not per chapter.
  Future<List<ComicProgressForSync>> getAllProgressForSync() async {
    final query = select(readingProgress).join([
      innerJoin(comics, comics.id.equalsExp(readingProgress.comicId)),
      innerJoin(chapters, chapters.id.equalsExp(readingProgress.chapterId)),
    ]);
    final rows = await query.get();
    return [
      for (final row in rows)
        ComicProgressForSync(
          comicSourceId: row.readTable(comics).sourceId,
          comicSourceUrl: row.readTable(comics).sourceUrl,
          chapterSourceUrl: row.readTable(chapters).sourceUrl,
          lastImageIndex: row.readTable(readingProgress).lastImageIndex,
          lastScrollOffset: row.readTable(readingProgress).lastScrollOffset,
          updatedAt: row.readTable(readingProgress).updatedAt,
        ),
    ];
  }

  /// Stages progress for a comic whose chapter list hasn't been scraped here
  /// yet — [mergeChapters] materialises it once the chapter exists.
  Future<void> upsertPendingReadingProgress({
    required String comicSourceId,
    required String comicSourceUrl,
    required String chapterSourceUrl,
    required int lastImageIndex,
    required double lastScrollOffset,
    required DateTime updatedAt,
  }) {
    return into(pendingReadingProgress).insertOnConflictUpdate(
      PendingReadingProgressCompanion.insert(
        comicSourceId: comicSourceId,
        comicSourceUrl: comicSourceUrl,
        chapterSourceUrl: chapterSourceUrl,
        lastImageIndex: Value(lastImageIndex),
        lastScrollOffset: Value(lastScrollOffset),
        updatedAt: updatedAt,
      ),
    );
  }

  Future<void> setChapterParseStatus(
    String chapterId,
    ChapterParseStatus status, {
    DateTime? parsedAt,
  }) {
    return (update(chapters)..where((c) => c.id.equals(chapterId))).write(
      ChaptersCompanion(
        parseStatus: Value(status.name),
        parsedAt: parsedAt == null ? const Value.absent() : Value(parsedAt),
      ),
    );
  }

  // ---- Comic images ----

  Future<List<ComicImage>> getChapterImages(String chapterId) async {
    final rows = await (select(comicImages)
          ..where((i) => i.chapterId.equals(chapterId))
          ..orderBy([(i) => OrderingTerm.asc(i.imageOrder)]))
        .get();
    return rows.map(_imageFromRow).toList();
  }

  /// Replaces all images for [chapterId] with [images] in one transaction —
  /// used both for the first parse and for "重新解析章节" (delete-then-write,
  /// never partial).
  Future<void> replaceChapterImages(
    String chapterId,
    List<ComicImage> images,
  ) async {
    await transaction(() async {
      await (delete(comicImages)..where((i) => i.chapterId.equals(chapterId)))
          .go();
      for (final image in images) {
        await into(comicImages).insert(ComicImagesCompanion.insert(
          id: image.id,
          chapterId: chapterId,
          imageOrder: image.imageOrder,
          url: image.url,
          referer: Value(image.referer),
          headersJson: Value(jsonEncode(image.headers)),
        ));
      }
    });
  }

  static Comic _comicFromRow(ComicRow row) => Comic(
        id: row.id,
        title: row.title,
        sourceUrl: row.sourceUrl,
        sourceId: row.sourceId,
        coverUrl: row.coverUrl,
        isArchived: row.isArchived,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  static Chapter _chapterFromRow(ChapterRow row) => Chapter(
        id: row.id,
        comicId: row.comicId,
        title: row.title,
        sourceUrl: row.sourceUrl,
        chapterOrder: row.chapterOrder,
        parseStatus: ChapterParseStatus.fromName(row.parseStatus),
        updatedAt: row.updatedAt,
        parsedAt: row.parsedAt,
      );

  static ComicProgress _progressFromRow(ReadingProgressRow row) => ComicProgress(
        comicId: row.comicId,
        chapterId: row.chapterId,
        lastImageIndex: row.lastImageIndex,
        lastScrollOffset: row.lastScrollOffset,
        updatedAt: row.updatedAt,
      );

  static ComicImage _imageFromRow(ComicImageRow row) => ComicImage(
        id: row.id,
        chapterId: row.chapterId,
        imageOrder: row.imageOrder,
        url: row.url,
        referer: row.referer,
        headers: Map<String, String>.from(
          jsonDecode(row.headersJson) as Map,
        ),
      );
}
