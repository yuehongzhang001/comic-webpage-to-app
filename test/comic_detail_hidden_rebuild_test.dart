import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webtoapp/app_router.dart';
import 'package:webtoapp/core/database/app_database.dart';
import 'package:webtoapp/domain/chapter.dart';
import 'package:webtoapp/domain/chapter_parse_status.dart';
import 'package:webtoapp/domain/comic.dart';
import 'package:webtoapp/features/comic_detail/presentation/comic_detail_page.dart';
import 'package:webtoapp/providers.dart';

/// The reader writes the comic's reading position as the user scrolls, and
/// `ComicDetailPage` watches the tables behind it. Before the page learned to
/// check whether it was on screen, each of those writes rebuilt its whole
/// chapter list — a `ScrollablePositionedList`, rebuilt inside layout — while
/// buried under the reader. That showed up as a stutter at every page
/// boundary.
///
/// The fix defers those updates while the page is covered, which is what this
/// guards: deferred must not mean dropped. The performance property itself
/// ("no rebuild while covered") isn't asserted here — a widget test can't
/// observe it reliably, since pumping to let the stream deliver also consumes
/// whatever frame a stray `setState` scheduled. That one is verified in the
/// DevTools timeline.
void main() {
  late AppDatabase db;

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
    await db.mergeChapters('comic-1', [
      for (var i = 0; i < 3; i++)
        Chapter(
          id: 'ch-$i',
          comicId: 'comic-1',
          title: '第 $i 话',
          sourceUrl: 'https://example.test/ch/$i',
          chapterOrder: i,
          parseStatus: ChapterParseStatus.notParsed,
          updatedAt: now,
        ),
    ]);
  });

  tearDown(() => db.close());

  /// Enough pumps for the drift streams to deliver and any route transition to
  /// finish. Explicit pumps rather than `pumpAndSettle` throughout: the page
  /// shows a `CircularProgressIndicator` until its first stream event, so the
  /// tree isn't guaranteed to ever go quiescent and `pumpAndSettle` would hang.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  /// Tears the tree down inside the test, so the drift subscriptions cancel
  /// and the zero-duration timer that cancellation schedules gets to run —
  /// otherwise the test ends with a pending timer and fails on that instead of
  /// on its own assertions.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
  }

  /// Pumps the detail page inside a Navigator carrying [routeObserver], the
  /// same wiring `appRouter` uses.
  Future<void> pumpDetail(WidgetTester tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        navigatorObservers: [routeObserver],
        home: const ComicDetailPage(comicId: 'comic-1'),
      ),
    ));
    await settle(tester);
  }

  testWidgets('updates missed while covered are applied on the way back',
      (tester) async {
    await pumpDetail(tester);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(MaterialPageRoute<void>(
      builder: (_) => const Scaffold(body: Text('reader')),
    ));
    await settle(tester);

    await db.mergeChapters('comic-1', [
      Chapter(
        id: 'ch-3',
        comicId: 'comic-1',
        title: '第 3 话',
        sourceUrl: 'https://example.test/ch/3',
        chapterOrder: 3,
        parseStatus: ChapterParseStatus.notParsed,
        updatedAt: DateTime.now(),
      ),
    ]);
    await settle(tester);

    navigator.pop();
    await settle(tester);

    expect(find.text('第 3 话'), findsOneWidget);

    await unmount(tester);
  });
}
