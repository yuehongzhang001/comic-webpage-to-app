import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'core/auth/token_storage.dart';
import 'core/database/app_database.dart';
import 'core/network/auth_interceptor.dart';
import 'core/network/dio_client.dart';
import 'core/network/sync_dio_client.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/library/data/comic_repository.dart';
import 'features/reader/data/chapter_image_repository.dart';
import 'features/sync/data/sync_repository.dart';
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

// ---- Auth / sync ----

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final tokenStorageProvider = Provider<SecureTokenStorage>((ref) {
  return SecureTokenStorage(ref.watch(secureStorageProvider));
});

final authInterceptorProvider = Provider<AuthInterceptor>((ref) {
  return AuthInterceptor(ref.watch(tokenStorageProvider));
});

final syncDioProvider = Provider<Dio>((ref) {
  return buildSyncDioClient(ref.watch(authInterceptorProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final repo = AuthRepository(ref.watch(syncDioProvider), ref.watch(tokenStorageProvider));
  ref.onDispose(repo.dispose);
  return repo;
});

final authStateProvider = StreamProvider<bool>((ref) async* {
  final repo = ref.watch(authRepositoryProvider);
  yield await repo.isLoggedIn();
  yield* repo.authStateChanges;
});

final syncRepositoryProvider = Provider<SyncRepository>((ref) {
  return SyncRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(syncDioProvider),
    ref.watch(tokenStorageProvider),
  );
});
