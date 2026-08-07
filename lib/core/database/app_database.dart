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
import 'tables.dart';

part 'app_database.g.dart';

/// A local chapter's progress paired with its parent comic's natural key —
/// the shape the sync layer needs to build a push payload, since local
/// chapter/comic ids are device-generated and not sent to the backend.
class ChapterProgressForSync {
  const ChapterProgressForSync({
    required this.comicSourceId,
    required this.comicSourceUrl,
    required this.chapter,
  });

  final String comicSourceId;
  final String comicSourceUrl;
  final Chapter chapter;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'webtoapp.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

@DriftDatabase(tables: [Comics, Chapters, ComicImages, PendingChapterProgress])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(comics, comics.isArchived);
          }
          if (from < 3) {
            // SQLite's ALTER TABLE ADD COLUMN forbids a non-constant default
            // (drift's `currentDateAndTime` compiles to a function call) on a
            // NOT NULL column, so this can't go through `m.addColumn` as
            // declared on the table — issue the DDL with a literal instead.
            final nowEpochSeconds =
                DateTime.now().millisecondsSinceEpoch ~/ 1000;
            await customStatement(
              'ALTER TABLE chapters ADD COLUMN updated_at INTEGER NOT NULL '
              'DEFAULT $nowEpochSeconds',
            );
            await m.createTable(pendingChapterProgress);
          }
        },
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
      lastReadChapterId: Value(comic.lastReadChapterId),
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

  Future<void> setLastReadChapter(String comicId, String chapterId) {
    return (update(comics)..where((c) => c.id.equals(comicId))).write(
      ComicsCompanion(
        lastReadChapterId: Value(chapterId),
        updatedAt: Value(DateTime.now()),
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
  /// sourceUrl`, never by title) and leaves existing rows — and their read
  /// progress — untouched. Runs in a single transaction. Newly inserted
  /// chapters consume any matching [PendingChapterProgress] staged by a
  /// sync pull that arrived before this comic's chapter list was ever
  /// scraped on this device.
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

        PendingChapterProgressRow? pending;
        if (comicSourceId != null && comicSourceUrl != null) {
          pending = await (select(pendingChapterProgress)
                ..where((p) =>
                    p.comicSourceId.equals(comicSourceId) &
                    p.comicSourceUrl.equals(comicSourceUrl) &
                    p.chapterSourceUrl.equals(chapter.sourceUrl)))
              .getSingleOrNull();
        }

        await into(chapters).insert(ChaptersCompanion.insert(
          id: chapter.id,
          comicId: comicId,
          title: chapter.title,
          sourceUrl: chapter.sourceUrl,
          chapterOrder: chapter.chapterOrder,
          isRead: Value(pending?.isRead ?? false),
          lastImageIndex: Value(pending?.lastImageIndex ?? 0),
          lastScrollOffset: Value(pending?.lastScrollOffset ?? 0),
          updatedAt: Value(pending?.updatedAt ?? DateTime.now()),
        ));

        if (pending != null) {
          await (delete(pendingChapterProgress)
                ..where((p) =>
                    p.comicSourceId.equals(comicSourceId!) &
                    p.comicSourceUrl.equals(comicSourceUrl!) &
                    p.chapterSourceUrl.equals(chapter.sourceUrl)))
              .go();
        }
      }
    });
  }

  Future<void> updateChapterProgress(
    String chapterId, {
    required int lastImageIndex,
    required double lastScrollOffset,
    bool? isRead,
  }) {
    return (update(chapters)..where((c) => c.id.equals(chapterId))).write(
      ChaptersCompanion(
        lastImageIndex: Value(lastImageIndex),
        lastScrollOffset: Value(lastScrollOffset),
        isRead: isRead == null ? const Value.absent() : Value(isRead),
        updatedAt: Value(DateTime.now()),
      ),
    );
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

  /// All local chapter progress joined with its comic's natural key, for
  /// building a full sync push payload.
  Future<List<ChapterProgressForSync>> getAllChapterProgressForSync() async {
    final query = select(chapters).join([
      innerJoin(comics, comics.id.equalsExp(chapters.comicId)),
    ]);
    final rows = await query.get();
    return rows
        .map((row) => ChapterProgressForSync(
              comicSourceId: row.readTable(comics).sourceId,
              comicSourceUrl: row.readTable(comics).sourceUrl,
              chapter: _chapterFromRow(row.readTable(chapters)),
            ))
        .toList();
  }

  Future<void> applyRemoteChapterProgress(
    String chapterId, {
    required bool isRead,
    required int lastImageIndex,
    required double lastScrollOffset,
    required DateTime updatedAt,
  }) {
    return (update(chapters)..where((c) => c.id.equals(chapterId))).write(
      ChaptersCompanion(
        isRead: Value(isRead),
        lastImageIndex: Value(lastImageIndex),
        lastScrollOffset: Value(lastScrollOffset),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  Future<void> upsertPendingChapterProgress({
    required String comicSourceId,
    required String comicSourceUrl,
    required String chapterSourceUrl,
    required bool isRead,
    required int lastImageIndex,
    required double lastScrollOffset,
    required DateTime updatedAt,
  }) {
    return into(pendingChapterProgress).insertOnConflictUpdate(
      PendingChapterProgressCompanion.insert(
        comicSourceId: comicSourceId,
        comicSourceUrl: comicSourceUrl,
        chapterSourceUrl: chapterSourceUrl,
        isRead: Value(isRead),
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
        lastReadChapterId: row.lastReadChapterId,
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
        isRead: row.isRead,
        lastImageIndex: row.lastImageIndex,
        lastScrollOffset: row.lastScrollOffset,
        updatedAt: row.updatedAt,
        parsedAt: row.parsedAt,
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
