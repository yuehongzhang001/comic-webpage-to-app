export interface Env {
  DB: D1Database;
  JWT_SECRET: string;
}

export interface ComicSyncDto {
  sourceId: string;
  sourceUrl: string;
  title: string;
  coverUrl: string | null;
  isArchived: boolean;
  lastReadChapterSourceUrl: string | null;
  updatedAt: number;
}

export interface ChapterProgressSyncDto {
  comicSourceId: string;
  comicSourceUrl: string;
  chapterSourceUrl: string;
  isRead: boolean;
  lastImageIndex: number;
  lastScrollOffset: number;
  updatedAt: number;
}

export interface PushRequestBody {
  comics: ComicSyncDto[];
  chapterProgress: ChapterProgressSyncDto[];
}

export interface PullResponseBody {
  serverTime: number;
  comics: ComicSyncDto[];
  chapterProgress: ChapterProgressSyncDto[];
}
