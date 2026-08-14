#!/usr/bin/env node
// Runs a .sql file against D1 via `wrangler d1 execute --command`.
//
// The obvious `--file=` route instead goes through D1's *import* endpoint,
// which uploads the file and then ingests it — two extra network round trips
// that have proven flaky here (auth failures against /import on an OAuth
// token, and "fetch failed" mid-ingest on older wrangler/Node). `--command`
// uses the plain query API and just works. The .sql files stay the single
// source of truth either way; this only changes how they're delivered.
//
// Usage: node scripts/d1-exec.mjs <file.sql> --remote|--local
import { spawnSync } from "node:child_process";
import { readFileSync } from "node:fs";

const [file, ...passthrough] = process.argv.slice(2);
if (!file) {
  console.error("usage: d1-exec.mjs <file.sql> [--remote|--local]");
  process.exit(1);
}

// Strip `--` line comments before collapsing: on a single line they would
// comment out every statement that follows. These schema files contain no
// string literals, so a plain line-wise strip is safe here.
const sql = readFileSync(file, "utf8")
  .split("\n")
  .map((line) => line.replace(/--.*$/, ""))
  .join("\n")
  .split(/\s+/)
  .join(" ")
  .trim();

if (!sql) {
  console.error(`${file} has no statements`);
  process.exit(1);
}

const result = spawnSync(
  "wrangler",
  ["d1", "execute", "webtoapp-sync-db", ...passthrough, "--command", sql],
  { stdio: "inherit", shell: false },
);
process.exit(result.status ?? 1);
