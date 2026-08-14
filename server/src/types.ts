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
  updatedAt: number;
}

/// One record per comic — the chapter it was left on and the position in it.
export interface ProgressSyncDto {
  comicSourceId: string;
  comicSourceUrl: string;
  chapterSourceUrl: string;
  lastImageIndex: number;
  lastScrollOffset: number;
  updatedAt: number;
}

export interface PushRequestBody {
  comics: ComicSyncDto[];
  progress: ProgressSyncDto[];
}

export interface PullResponseBody {
  serverTime: number;
  comics: ComicSyncDto[];
  progress: ProgressSyncDto[];
}
