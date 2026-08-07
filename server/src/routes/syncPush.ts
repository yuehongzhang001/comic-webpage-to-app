import { jsonResponse, upsertChapterProgressIfNewer, upsertComicIfNewer } from "../db";
import type { ChapterProgressSyncDto, ComicSyncDto, Env, PushRequestBody } from "../types";

function isComicDto(value: unknown): value is ComicSyncDto {
  if (typeof value !== "object" || value === null) return false;
  const v = value as Record<string, unknown>;
  return (
    typeof v.sourceId === "string" &&
    typeof v.sourceUrl === "string" &&
    typeof v.title === "string" &&
    typeof v.isArchived === "boolean" &&
    typeof v.updatedAt === "number"
  );
}

function isProgressDto(value: unknown): value is ChapterProgressSyncDto {
  if (typeof value !== "object" || value === null) return false;
  const v = value as Record<string, unknown>;
  return (
    typeof v.comicSourceId === "string" &&
    typeof v.comicSourceUrl === "string" &&
    typeof v.chapterSourceUrl === "string" &&
    typeof v.isRead === "boolean" &&
    typeof v.lastImageIndex === "number" &&
    typeof v.lastScrollOffset === "number" &&
    typeof v.updatedAt === "number"
  );
}

export async function handleSyncPush(request: Request, env: Env, userId: string): Promise<Response> {
  let body: Partial<PushRequestBody>;
  try {
    body = await request.json();
  } catch {
    return jsonResponse({ error: "invalid_json" }, 400);
  }

  const comics = Array.isArray(body.comics) ? body.comics.filter(isComicDto) : [];
  const chapterProgress = Array.isArray(body.chapterProgress)
    ? body.chapterProgress.filter(isProgressDto)
    : [];

  let comicsApplied = 0;
  for (const comic of comics) {
    if (await upsertComicIfNewer(env, userId, comic)) comicsApplied++;
  }

  let progressApplied = 0;
  for (const progress of chapterProgress) {
    if (await upsertChapterProgressIfNewer(env, userId, progress)) progressApplied++;
  }

  return jsonResponse({
    applied: { comics: comicsApplied, chapterProgress: progressApplied },
    serverTime: Date.now(),
  });
}
