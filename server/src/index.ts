import { requireAuth } from "./auth/middleware";
import { jsonResponse } from "./db";
import { handleLogin } from "./routes/login";
import { handleRegister } from "./routes/register";
import { handleSyncPull } from "./routes/syncPull";
import { handleSyncPush } from "./routes/syncPush";
import type { Env } from "./types";

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    const { pathname } = url;
    const { method } = request;

    if (method === "POST" && pathname === "/auth/register") {
      return handleRegister(request, env);
    }
    if (method === "POST" && pathname === "/auth/login") {
      return handleLogin(request, env);
    }
    if (method === "GET" && pathname === "/sync/pull") {
      const auth = await requireAuth(request, env);
      if (auth instanceof Response) return auth;
      return handleSyncPull(request, env, auth.userId);
    }
    if (method === "POST" && pathname === "/sync/push") {
      const auth = await requireAuth(request, env);
      if (auth instanceof Response) return auth;
      return handleSyncPush(request, env, auth.userId);
    }

    return jsonResponse({ error: "not_found" }, 404);
  },
};
