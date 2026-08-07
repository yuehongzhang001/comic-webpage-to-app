import 'package:drift/drift.dart';

@DataClassName('ComicRow')
class Comics extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get sourceUrl => text()();
  TextColumn get sourceId => text()();
  TextColumn get coverUrl => text().nullable()();
  TextColumn get lastReadChapterId => text().nullable()();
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
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  IntColumn get lastImageIndex => integer().withDefault(const Constant(0))();
  RealColumn get lastScrollOffset => real().withDefault(const Constant(0))();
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

/// Reading progress pulled from the sync backend for a chapter that hasn't
/// been scraped on this device yet. Consumed and deleted by `mergeChapters`
/// once a matching `Chapter` row is created locally.
@DataClassName('PendingChapterProgressRow')
class PendingChapterProgress extends Table {
  TextColumn get comicSourceId => text()();
  TextColumn get comicSourceUrl => text()();
  TextColumn get chapterSourceUrl => text()();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  IntColumn get lastImageIndex => integer().withDefault(const Constant(0))();
  RealColumn get lastScrollOffset => real().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {comicSourceId, comicSourceUrl, chapterSourceUrl};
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
