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

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {comicId, sourceUrl},
      ];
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
