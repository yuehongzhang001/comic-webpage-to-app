import { verifyPassword } from "../auth/password";
import { signJwt } from "../auth/jwt";
import { jsonResponse } from "../db";
import type { Env } from "../types";

export async function handleLogin(request: Request, env: Env): Promise<Response> {
  let body: { email?: unknown; password?: unknown };
  try {
    body = await request.json();
  } catch {
    return jsonResponse({ error: "invalid_json" }, 400);
  }

  const email = typeof body.email === "string" ? body.email.trim().toLowerCase() : "";
  const password = typeof body.password === "string" ? body.password : "";

  const user = await env.DB.prepare("SELECT id, password_hash FROM users WHERE email = ?")
    .bind(email)
    .first<{ id: string; password_hash: string }>();

  if (!user || !(await verifyPassword(password, user.password_hash))) {
    return jsonResponse({ error: "invalid_credentials" }, 401);
  }

  const token = await signJwt({ sub: user.id }, env.JWT_SECRET);
  return jsonResponse({ token, userId: user.id, email });
}
