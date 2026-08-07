import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../../../core/auth/token_storage.dart';
import '../../../core/database/app_database.dart';
import '../../../core/errors/auth_exception.dart';
import '../../../domain/comic.dart';
import 'sync_models.dart';

const _uuid = Uuid();

/// Pulls remote changes into the local drift DB, then pushes the full local
/// library + progress back — both steps use last-write-wins on `updatedAt`.
/// Manually triggered only (no background sync); see the sync/auth plan
/// doc for the full design rationale.
class SyncRepository {
  SyncRepository(this._db, this._dio, this._tokenStorage);

  final AppDatabase _db;
  final Dio _dio;
  final SecureTokenStorage _tokenStorage;

  Future<SyncResult> runFullSync() async {
    try {
      final since = await _tokenStorage.readLastSyncMillis() ?? 0;

      final pullResponse = await _dio.get(
        '/sync/pull',
        queryParameters: {'since': since},
      );
      final pulledComics = (pullResponse.data['comics'] as List)
          .map((e) => ComicSyncDto.fromJson(e as Map<String, dynamic>))
          .toList();
      final pulledProgress = (pullResponse.data['chapterProgress'] as List)
          .map((e) => ChapterProgressSyncDto.fromJson(e as Map<String, dynamic>))
          .toList();

      await _db.transaction(() async {
        for (final dto in pulledComics) {
          await _applyPulledComic(dto);
        }
        for (final dto in pulledProgress) {
          await _applyPulledProgress(dto);
        }
      });

      final pushComics = await _buildComicsPushPayload();
      final pushProgress = await _buildProgressPushPayload();
      final pushResponse = await _dio.post('/sync/push', data: {
        'comics': pushComics.map((e) => e.toJson()).toList(),
        'chapterProgress': pushProgress.map((e) => e.toJson()).toList(),
      });

      final serverTime = pushResponse.data['serverTime'] as int;
      await _tokenStorage.writeLastSyncMillis(serverTime);

      final applied = pushResponse.data['applied'] as Map<String, dynamic>;
      return SyncResult(
        pulledComics: pulledComics.length,
        pulledProgress: pulledProgress.length,
        pushedComics: applied['comics'] as int,
        pushedProgress: applied['chapterProgress'] as int,
        syncedAt: DateTime.fromMillisecondsSinceEpoch(serverTime),
      );
    } on DioException catch (e) {
      final code = e.response?.data is Map ? e.response?.data['error'] as String? : null;
      throw AuthException(code ?? 'network_error');
    }
  }

  Future<void> _applyPulledComic(ComicSyncDto dto) async {
    final remoteUpdatedAt = DateTime.fromMillisecondsSinceEpoch(dto.updatedAtMillis);
    final local = await _db.findComicByNaturalKey(dto.sourceId, dto.sourceUrl);

    if (local == null) {
      await _db.upsertComic(Comic(
        id: _uuid.v4(),
        title: dto.title,
        sourceUrl: dto.sourceUrl,
        sourceId: dto.sourceId,
        coverUrl: dto.coverUrl,
        isArchived: dto.isArchived,
        createdAt: remoteUpdatedAt,
        updatedAt: remoteUpdatedAt,
      ));
      return;
    }

    if (!remoteUpdatedAt.isAfter(local.updatedAt)) return; // local is newer or equal: keep it

    String? lastReadChapterId = local.lastReadChapterId;
    if (dto.lastReadChapterSourceUrl != null) {
      final chapter = await _db.findChapterByNaturalKey(
        dto.sourceId,
        dto.sourceUrl,
        dto.lastReadChapterSourceUrl!,
      );
      if (chapter != null) lastReadChapterId = chapter.id;
    }

    await _db.upsertComic(Comic(
      id: local.id,
      title: dto.title,
      sourceUrl: local.sourceUrl,
      sourceId: local.sourceId,
      coverUrl: dto.coverUrl,
      isArchived: dto.isArchived,
      lastReadChapterId: lastReadChapterId,
      createdAt: local.createdAt,
      updatedAt: remoteUpdatedAt,
    ));
  }

  Future<void> _applyPulledProgress(ChapterProgressSyncDto dto) async {
    final remoteUpdatedAt = DateTime.fromMillisecondsSinceEpoch(dto.updatedAtMillis);
    final localChapter = await _db.findChapterByNaturalKey(
      dto.comicSourceId,
      dto.comicSourceUrl,
      dto.chapterSourceUrl,
    );

    if (localChapter == null) {
      await _db.upsertPendingChapterProgress(
        comicSourceId: dto.comicSourceId,
        comicSourceUrl: dto.comicSourceUrl,
        chapterSourceUrl: dto.chapterSourceUrl,
        isRead: dto.isRead,
        lastImageIndex: dto.lastImageIndex,
        lastScrollOffset: dto.lastScrollOffset,
        updatedAt: remoteUpdatedAt,
      );
      return;
    }

    if (!remoteUpdatedAt.isAfter(localChapter.updatedAt)) return;

    await _db.applyRemoteChapterProgress(
      localChapter.id,
      isRead: dto.isRead,
      lastImageIndex: dto.lastImageIndex,
      lastScrollOffset: dto.lastScrollOffset,
      updatedAt: remoteUpdatedAt,
    );
  }

  Future<List<ComicSyncDto>> _buildComicsPushPayload() async {
    final comics = await _db.getAllComicsForSync();
    final dtos = <ComicSyncDto>[];
    for (final comic in comics) {
      String? lastReadChapterSourceUrl;
      if (comic.lastReadChapterId != null) {
        final chapter = await _db.getChapter(comic.lastReadChapterId!);
        lastReadChapterSourceUrl = chapter?.sourceUrl;
      }
      dtos.add(ComicSyncDto(
        sourceId: comic.sourceId,
        sourceUrl: comic.sourceUrl,
        title: comic.title,
        coverUrl: comic.coverUrl,
        isArchived: comic.isArchived,
        lastReadChapterSourceUrl: lastReadChapterSourceUrl,
        updatedAtMillis: comic.updatedAt.millisecondsSinceEpoch,
      ));
    }
    return dtos;
  }

  Future<List<ChapterProgressSyncDto>> _buildProgressPushPayload() async {
    final rows = await _db.getAllChapterProgressForSync();
    return [
      for (final row in rows)
        ChapterProgressSyncDto(
          comicSourceId: row.comicSourceId,
          comicSourceUrl: row.comicSourceUrl,
          chapterSourceUrl: row.chapter.sourceUrl,
          isRead: row.chapter.isRead,
          lastImageIndex: row.chapter.lastImageIndex,
          lastScrollOffset: row.chapter.lastScrollOffset,
          updatedAtMillis: row.chapter.updatedAt.millisecondsSinceEpoch,
        ),
    ];
  }
}
