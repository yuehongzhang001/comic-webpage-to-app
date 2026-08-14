# webtoapp-sync

Cloudflare Worker + D1 backend for account auth and library/reading-progress sync.

## Setup

```bash
cd server
npm install
npx wrangler d1 create webtoapp-sync-db
# copy the returned database_id into wrangler.toml
npx wrangler secret put JWT_SECRET   # any long random string
npm run db:migrate:local              # or db:migrate:remote for production
```

`schema.sql` is idempotent (`CREATE TABLE IF NOT EXISTS`), so re-running it is
safe and only fills in what's missing.

## Resetting the synced tables

When the sync tables change shape, drop and recreate them. This keeps `users`,
so accounts and passwords survive:

```bash
npm run db:reset:remote   # or db:reset:local
```

That runs `drop_sync_tables.sql` (drops `comics` and the progress table) and
then `schema.sql`. To wipe accounts as well, drop `users` by hand first:

```bash
npx wrangler d1 execute webtoapp-sync-db --remote --command "DROP TABLE IF EXISTS users"
```

Clients cache a `lastSyncMillis` watermark, so after a reset each device should
sign out and back in (or reinstall) to push its full library again rather than
only changes since the last sync.

## Run locally

```bash
npm run dev
```

## Deploy

```bash
npm run deploy
```

## API

- `POST /auth/register` `{email, password}` -> `{token, userId, email}`
- `POST /auth/login` `{email, password}` -> `{token, userId, email}`
- `GET /sync/pull?since=<epochMillis>` (Bearer token) -> `{serverTime, comics[], progress[]}`
- `POST /sync/push` (Bearer token) `{comics[], progress[]}` -> `{applied: {comics, progress}, serverTime}`

A `progress` record is **one per comic** — the chapter it was left on
(`chapterSourceUrl`) plus the position in it — not one per chapter.

Conflict resolution is last-write-wins by the `updatedAt` (epoch millis) field on each record.
Deleting a comic locally does not remove it from the cloud — only archiving syncs as a state
change. This is a personal-library backup/sync layer, not a fully synchronized multi-writer store.
