import { hashPassword } from "../auth/password";
import { signJwt } from "../auth/jwt";
import { jsonResponse } from "../db";
import type { Env } from "../types";

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

export async function handleRegister(request: Request, env: Env): Promise<Response> {
  let body: { email?: unknown; password?: unknown };
  try {
    body = await request.json();
  } catch {
    return jsonResponse({ error: "invalid_json" }, 400);
  }

  const email = typeof body.email === "string" ? body.email.trim().toLowerCase() : "";
  const password = typeof body.password === "string" ? body.password : "";

  if (!EMAIL_RE.test(email)) return jsonResponse({ error: "invalid_email" }, 400);
  if (password.length < 8) return jsonResponse({ error: "password_too_short" }, 400);

  const existing = await env.DB.prepare("SELECT id FROM users WHERE email = ?").bind(email).first();
  if (existing) return jsonResponse({ error: "email_taken" }, 409);

  const id = crypto.randomUUID();
  const passwordHash = await hashPassword(password);
  await env.DB.prepare(
    "INSERT INTO users (id, email, password_hash, created_at) VALUES (?, ?, ?, ?)",
  )
    .bind(id, email, passwordHash, Date.now())
    .run();

  const token = await signJwt({ sub: id }, env.JWT_SECRET);
  return jsonResponse({ token, userId: id, email });
}
