import type { ChapterProgressSyncDto, ComicSyncDto, Env } from "./types";

export function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

interface ComicRow {
  source_id: string;
  source_url: string;
  title: string;
  cover_url: string | null;
  is_archived: number;
  last_read_chapter_source_url: string | null;
  updated_at: number;
}

interface ChapterProgressRow {
  comic_source_id: string;
  comic_source_url: string;
  chapter_source_url: string;
  is_read: number;
  last_image_index: number;
  last_scroll_offset: number;
  updated_at: number;
}

export function comicRowToDto(row: ComicRow): ComicSyncDto {
  return {
    sourceId: row.source_id,
    sourceUrl: row.source_url,
    title: row.title,
    coverUrl: row.cover_url,
    isArchived: row.is_archived === 1,
    lastReadChapterSourceUrl: row.last_read_chapter_source_url,
    updatedAt: row.updated_at,
  };
}

export function progressRowToDto(row: ChapterProgressRow): ChapterProgressSyncDto {
  return {
    comicSourceId: row.comic_source_id,
    comicSourceUrl: row.comic_source_url,
    chapterSourceUrl: row.chapter_source_url,
    isRead: row.is_read === 1,
    lastImageIndex: row.last_image_index,
    lastScrollOffset: row.last_scroll_offset,
    updatedAt: row.updated_at,
  };
}

export async function fetchComicsSince(env: Env, userId: string, since: number): Promise<ComicSyncDto[]> {
  const { results } = await env.DB.prepare(
    "SELECT source_id, source_url, title, cover_url, is_archived, last_read_chapter_source_url, updated_at FROM comics WHERE user_id = ? AND updated_at > ?",
  )
    .bind(userId, since)
    .all<ComicRow>();
  return results.map(comicRowToDto);
}

export async function fetchChapterProgressSince(
  env: Env,
  userId: string,
  since: number,
): Promise<ChapterProgressSyncDto[]> {
  const { results } = await env.DB.prepare(
    "SELECT comic_source_id, comic_source_url, chapter_source_url, is_read, last_image_index, last_scroll_offset, updated_at FROM chapter_progress WHERE user_id = ? AND updated_at > ?",
  )
    .bind(userId, since)
    .all<ChapterProgressRow>();
  return results.map(progressRowToDto);
}

async function existingUpdatedAt(
  env: Env,
  table: "comics" | "chapter_progress",
  whereClause: string,
  bindings: unknown[],
): Promise<number | null> {
  const row = await env.DB.prepare(`SELECT updated_at FROM ${table} WHERE ${whereClause}`)
    .bind(...bindings)
    .first<{ updated_at: number }>();
  return row ? row.updated_at : null;
}

export async function upsertComicIfNewer(env: Env, userId: string, comic: ComicSyncDto): Promise<boolean> {
  const current = await existingUpdatedAt(
    env,
    "comics",
    "user_id = ? AND source_id = ? AND source_url = ?",
    [userId, comic.sourceId, comic.sourceUrl],
  );
  if (current !== null && current >= comic.updatedAt) return false;

  await env.DB.prepare(
    `INSERT INTO comics (user_id, source_id, source_url, title, cover_url, is_archived, last_read_chapter_source_url, updated_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)
     ON CONFLICT(user_id, source_id, source_url) DO UPDATE SET
       title = excluded.title,
       cover_url = excluded.cover_url,
       is_archived = excluded.is_archived,
       last_read_chapter_source_url = excluded.last_read_chapter_source_url,
       updated_at = excluded.updated_at`,
  )
    .bind(
      userId,
      comic.sourceId,
      comic.sourceUrl,
      comic.title,
      comic.coverUrl,
      comic.isArchived ? 1 : 0,
      comic.lastReadChapterSourceUrl,
      comic.updatedAt,
    )
    .run();
  return true;
}

export async function upsertChapterProgressIfNewer(
  env: Env,
  userId: string,
  progress: ChapterProgressSyncDto,
): Promise<boolean> {
  const current = await existingUpdatedAt(
    env,
    "chapter_progress",
    "user_id = ? AND comic_source_id = ? AND comic_source_url = ? AND chapter_source_url = ?",
    [userId, progress.comicSourceId, progress.comicSourceUrl, progress.chapterSourceUrl],
  );
  if (current !== null && current >= progress.updatedAt) return false;

  // Parent comic row must exist (FK constraint) — skip silently if the client
  // never pushed the comic (shouldn't happen since push sends comics first).
  const parent = await env.DB.prepare(
    "SELECT 1 FROM comics WHERE user_id = ? AND source_id = ? AND source_url = ?",
  )
    .bind(userId, progress.comicSourceId, progress.comicSourceUrl)
    .first();
  if (!parent) return false;

  await env.DB.prepare(
    `INSERT INTO chapter_progress (user_id, comic_source_id, comic_source_url, chapter_source_url, is_read, last_image_index, last_scroll_offset, updated_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)
     ON CONFLICT(user_id, comic_source_id, comic_source_url, chapter_source_url) DO UPDATE SET
       is_read = excluded.is_read,
       last_image_index = excluded.last_image_index,
       last_scroll_offset = excluded.last_scroll_offset,
       updated_at = excluded.updated_at`,
  )
    .bind(
      userId,
      progress.comicSourceId,
      progress.comicSourceUrl,
      progress.chapterSourceUrl,
      progress.isRead ? 1 : 0,
      progress.lastImageIndex,
      progress.lastScrollOffset,
      progress.updatedAt,
    )
    .run();
  return true;
}
