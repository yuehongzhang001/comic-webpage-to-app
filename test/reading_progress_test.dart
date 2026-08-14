import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webtoapp/core/database/app_database.dart';
import 'package:webtoapp/domain/chapter.dart';
import 'package:webtoapp/domain/chapter_parse_status.dart';
import 'package:webtoapp/domain/comic.dart';

/// A comic carries exactly one reading position: the chapter it was left on
/// and how far into it. Chapters themselves hold no position at all.
void main() {
  late AppDatabase db;

  Chapter chapterAt(int i, {String comicId = 'comic-1'}) => Chapter(
        id: '$comicId-ch-$i',
        comicId: comicId,
        title: '第 $i 话',
        sourceUrl: 'https://example.test/$comicId/ch/$i',
        chapterOrder: i,
        parseStatus: ChapterParseStatus.notParsed,
        updatedAt: DateTime.now(),
      );

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final now = DateTime.now();
    await db.upsertComic(Comic(
      id: 'comic-1',
      title: '测试漫画',
      sourceUrl: 'https://example.test/comic',
      sourceId: 'conch',
      createdAt: now,
      updatedAt: now,
    ));
    await db.mergeChapters('comic-1', [for (var i = 0; i < 3; i++) chapterAt(i)]);
  });

  tearDown(() => db.close());

  test('switching chapters replaces the position rather than adding one',
      () async {
    await db.saveProgress('comic-1', 'comic-1-ch-0',
        lastImageIndex: 12, lastScrollOffset: 0);
    await db.saveProgress('comic-1', 'comic-1-ch-1',
        lastImageIndex: 3, lastScrollOffset: 0);

    final progress = await db.getProgress('comic-1');
    expect(progress!.chapterId, 'comic-1-ch-1');
    expect(progress.lastImageIndex, 3);
  });

  test('a position only resumes the chapter it was recorded for', () async {
    await db.saveProgress('comic-1', 'comic-1-ch-1',
        lastImageIndex: 7, lastScrollOffset: 0);
    final progress = (await db.getProgress('comic-1'))!;

    expect(progress.startIndexFor('comic-1-ch-1'), 7);
    // The chapter the comic was left on moved on, so ch-0 starts at the top.
    expect(progress.startIndexFor('comic-1-ch-0'), 0);
  });

  test('progress is per comic, not shared', () async {
    final now = DateTime.now();
    await db.upsertComic(Comic(
      id: 'comic-2',
      title: '另一本',
      sourceUrl: 'https://example.test/other',
      sourceId: 'conch',
      createdAt: now,
      updatedAt: now,
    ));
    await db.mergeChapters('comic-2', [chapterAt(0, comicId: 'comic-2')]);

    await db.saveProgress('comic-1', 'comic-1-ch-2',
        lastImageIndex: 4, lastScrollOffset: 0);
    await db.saveProgress('comic-2', 'comic-2-ch-0',
        lastImageIndex: 9, lastScrollOffset: 0);

    expect((await db.getProgress('comic-1'))!.lastImageIndex, 4);
    expect((await db.getProgress('comic-2'))!.lastImageIndex, 9);
  });

  test('deleting a comic takes its progress with it', () async {
    await db.saveProgress('comic-1', 'comic-1-ch-0',
        lastImageIndex: 4, lastScrollOffset: 0);
    await db.deleteComic('comic-1');
    expect(await db.getProgress('comic-1'), isNull);
  });

  test('progress pulled before the chapter list is materialised on merge',
      () async {
    final now = DateTime.now();
    await db.upsertComic(Comic(
      id: 'comic-3',
      title: '同步来的',
      sourceUrl: 'https://example.test/synced',
      sourceId: 'conch',
      createdAt: now,
      updatedAt: now,
    ));
    // Arrives from a pull before this device has scraped the chapter list, so
    // there is no local chapter to point at yet.
    await db.upsertPendingReadingProgress(
      comicSourceId: 'conch',
      comicSourceUrl: 'https://example.test/synced',
      chapterSourceUrl: 'https://example.test/comic-3/ch/1',
      lastImageIndex: 15,
      lastScrollOffset: 0,
      updatedAt: now,
    );
    expect(await db.getProgress('comic-3'), isNull);

    await db.mergeChapters(
      'comic-3',
      [for (var i = 0; i < 2; i++) chapterAt(i, comicId: 'comic-3')],
      comicSourceId: 'conch',
      comicSourceUrl: 'https://example.test/synced',
    );

    final progress = await db.getProgress('comic-3');
    expect(progress!.chapterId, 'comic-3-ch-1');
    expect(progress.lastImageIndex, 15);
  });
}
