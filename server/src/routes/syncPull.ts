import { fetchComicsSince, fetchProgressSince, jsonResponse } from "../db";
import type { Env, PullResponseBody } from "../types";

export async function handleSyncPull(request: Request, env: Env, userId: string): Promise<Response> {
  const url = new URL(request.url);
  const sinceParam = url.searchParams.get("since");
  const since = sinceParam ? Number(sinceParam) : 0;

  const [comics, progress] = await Promise.all([
    fetchComicsSince(env, userId, Number.isFinite(since) ? since : 0),
    fetchProgressSince(env, userId, Number.isFinite(since) ? since : 0),
  ]);

  const body: PullResponseBody = {
    serverTime: Date.now(),
    comics,
    progress,
  };
  return jsonResponse(body);
}
