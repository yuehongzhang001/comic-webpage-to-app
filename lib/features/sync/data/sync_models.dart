/// Wire format shared with the webtoapp-sync backend (see
/// `server/src/types.ts`). Local ids never leave the device — everything
/// here is keyed by natural (source-derived) identity.
class ComicSyncDto {
  const ComicSyncDto({
    required this.sourceId,
    required this.sourceUrl,
    required this.title,
    required this.coverUrl,
    required this.isArchived,
    required this.updatedAtMillis,
  });

  factory ComicSyncDto.fromJson(Map<String, dynamic> json) => ComicSyncDto(
        sourceId: json['sourceId'] as String,
        sourceUrl: json['sourceUrl'] as String,
        title: json['title'] as String,
        coverUrl: json['coverUrl'] as String?,
        isArchived: json['isArchived'] as bool,
        updatedAtMillis: json['updatedAt'] as int,
      );

  final String sourceId;
  final String sourceUrl;
  final String title;
  final String? coverUrl;
  final bool isArchived;
  final int updatedAtMillis;

  Map<String, dynamic> toJson() => {
        'sourceId': sourceId,
        'sourceUrl': sourceUrl,
        'title': title,
        'coverUrl': coverUrl,
        'isArchived': isArchived,
        'updatedAt': updatedAtMillis,
      };
}

/// One record per comic — which chapter it was left on and how far into it.
/// [chapterSourceUrl] identifies the chapter, since local ids aren't stable
/// across devices.
class ProgressSyncDto {
  const ProgressSyncDto({
    required this.comicSourceId,
    required this.comicSourceUrl,
    required this.chapterSourceUrl,
    required this.lastImageIndex,
    required this.lastScrollOffset,
    required this.updatedAtMillis,
  });

  factory ProgressSyncDto.fromJson(Map<String, dynamic> json) =>
      ProgressSyncDto(
        comicSourceId: json['comicSourceId'] as String,
        comicSourceUrl: json['comicSourceUrl'] as String,
        chapterSourceUrl: json['chapterSourceUrl'] as String,
        lastImageIndex: json['lastImageIndex'] as int,
        lastScrollOffset: (json['lastScrollOffset'] as num).toDouble(),
        updatedAtMillis: json['updatedAt'] as int,
      );

  final String comicSourceId;
  final String comicSourceUrl;
  final String chapterSourceUrl;
  final int lastImageIndex;
  final double lastScrollOffset;
  final int updatedAtMillis;

  Map<String, dynamic> toJson() => {
        'comicSourceId': comicSourceId,
        'comicSourceUrl': comicSourceUrl,
        'chapterSourceUrl': chapterSourceUrl,
        'lastImageIndex': lastImageIndex,
        'lastScrollOffset': lastScrollOffset,
        'updatedAt': updatedAtMillis,
      };
}

class SyncResult {
  const SyncResult({
    required this.pulledComics,
    required this.pulledProgress,
    required this.pushedComics,
    required this.pushedProgress,
    required this.syncedAt,
  });

  final int pulledComics;
  final int pulledProgress;
  final int pushedComics;
  final int pushedProgress;
  final DateTime syncedAt;
}
