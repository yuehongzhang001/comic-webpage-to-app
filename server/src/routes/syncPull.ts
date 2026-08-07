import { fetchChapterProgressSince, fetchComicsSince, jsonResponse } from "../db";
import type { Env, PullResponseBody } from "../types";

export async function handleSyncPull(request: Request, env: Env, userId: string): Promise<Response> {
  const url = new URL(request.url);
  const sinceParam = url.searchParams.get("since");
  const since = sinceParam ? Number(sinceParam) : 0;

  const [comics, chapterProgress] = await Promise.all([
    fetchComicsSince(env, userId, Number.isFinite(since) ? since : 0),
    fetchChapterProgressSince(env, userId, Number.isFinite(since) ? since : 0),
  ]);

  const body: PullResponseBody = {
    serverTime: Date.now(),
    comics,
    chapterProgress,
  };
  return jsonResponse(body);
}
