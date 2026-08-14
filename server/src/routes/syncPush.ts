import { jsonResponse, upsertComicIfNewer, upsertProgressIfNewer } from "../db";
import type { ComicSyncDto, Env, ProgressSyncDto, PushRequestBody } from "../types";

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

function isProgressDto(value: unknown): value is ProgressSyncDto {
  if (typeof value !== "object" || value === null) return false;
  const v = value as Record<string, unknown>;
  return (
    typeof v.comicSourceId === "string" &&
    typeof v.comicSourceUrl === "string" &&
    typeof v.chapterSourceUrl === "string" &&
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
  const progress = Array.isArray(body.progress) ? body.progress.filter(isProgressDto) : [];

  let comicsApplied = 0;
  for (const comic of comics) {
    if (await upsertComicIfNewer(env, userId, comic)) comicsApplied++;
  }

  let progressApplied = 0;
  for (const entry of progress) {
    if (await upsertProgressIfNewer(env, userId, entry)) progressApplied++;
  }

  return jsonResponse({
    applied: { comics: comicsApplied, progress: progressApplied },
    serverTime: Date.now(),
  });
}
