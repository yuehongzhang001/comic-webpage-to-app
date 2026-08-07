import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/database/app_database.dart';
import 'core/network/dio_client.dart';
import 'features/library/data/comic_repository.dart';
import 'features/reader/data/chapter_image_repository.dart';
import 'sources/conch_source/conch_source.dart';
import 'sources/mangadex_source/mangadex_source.dart';
import 'sources/source_registry.dart';

final dioProvider = Provider<Dio>((ref) => buildDioClient());

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final comicSourceRegistryProvider = Provider<ComicSourceRegistry>((ref) {
  final dio = ref.watch(dioProvider);
  return ComicSourceRegistry([
    MangaDexSource(dio),
    ConchSource(dio),
  ]);
});

final comicRepositoryProvider = Provider<ComicRepository>((ref) {
  return ComicRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(comicSourceRegistryProvider),
  );
});

final chapterImageRepositoryProvider = Provider<ChapterImageRepository>((ref) {
  return ChapterImageRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(comicSourceRegistryProvider),
  );
});

final libraryProvider = StreamProvider((ref) {
  return ref.watch(comicRepositoryProvider).watchLibrary();
});

final archivedLibraryProvider = StreamProvider((ref) {
  return ref.watch(comicRepositoryProvider).watchArchivedLibrary();
});
