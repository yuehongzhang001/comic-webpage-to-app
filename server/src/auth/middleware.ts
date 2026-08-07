import { verifyJwt } from "./jwt";
import { jsonResponse } from "../db";
import type { Env } from "../types";

export interface AuthContext {
  userId: string;
}

export async function requireAuth(request: Request, env: Env): Promise<AuthContext | Response> {
  const header = request.headers.get("Authorization") ?? "";
  const match = header.match(/^Bearer (.+)$/);
  if (!match) return jsonResponse({ error: "unauthorized" }, 401);

  const payload = await verifyJwt(match[1], env.JWT_SECRET);
  if (!payload) return jsonResponse({ error: "unauthorized" }, 401);

  return { userId: payload.sub };
}
