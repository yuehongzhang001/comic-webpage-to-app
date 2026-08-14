import 'package:drift/drift.dart';

@DataClassName('ComicRow')
class Comics extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get sourceUrl => text()();
  TextColumn get sourceId => text()();
  TextColumn get coverUrl => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {sourceId, sourceUrl},
      ];
}

@DataClassName('ChapterRow')
class Chapters extends Table {
  TextColumn get id => text()();
  TextColumn get comicId =>
      text().references(Comics, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get sourceUrl => text()();
  IntColumn get chapterOrder => integer()();
  TextColumn get parseStatus =>
      text().withDefault(const Constant('notParsed'))();
  DateTimeColumn get parsedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {comicId, sourceUrl},
      ];
}

/// Where a comic is being read: which chapter, and how far into it.
///
/// One row per comic, not per chapter — a comic only ever needs a single
/// resume point, and keeping one per chapter meant every page turn wrote a
/// row that nothing would ever read again.
@DataClassName('ReadingProgressRow')
class ReadingProgress extends Table {
  TextColumn get comicId =>
      text().references(Comics, #id, onDelete: KeyAction.cascade)();
  TextColumn get chapterId =>
      text().references(Chapters, #id, onDelete: KeyAction.cascade)();
  IntColumn get lastImageIndex => integer().withDefault(const Constant(0))();
  RealColumn get lastScrollOffset => real().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {comicId};
}

/// Progress pulled from the server for a comic whose chapter list hasn't been
/// scraped on this device yet, so there's no local chapter to point at. Keyed
/// by natural identity and materialised into [ReadingProgress] once the named
/// chapter shows up.
@DataClassName('PendingReadingProgressRow')
class PendingReadingProgress extends Table {
  TextColumn get comicSourceId => text()();
  TextColumn get comicSourceUrl => text()();
  TextColumn get chapterSourceUrl => text()();
  IntColumn get lastImageIndex => integer().withDefault(const Constant(0))();
  RealColumn get lastScrollOffset => real().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {comicSourceId, comicSourceUrl};
}

@DataClassName('ComicImageRow')
class ComicImages extends Table {
  TextColumn get id => text()();
  TextColumn get chapterId =>
      text().references(Chapters, #id, onDelete: KeyAction.cascade)();
  IntColumn get imageOrder => integer()();
  TextColumn get url => text()();
  TextColumn get referer => text().nullable()();
  TextColumn get headersJson => text().withDefault(const Constant('{}'))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {chapterId, imageOrder},
      ];
}
