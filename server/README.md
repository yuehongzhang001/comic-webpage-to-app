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
- `GET /sync/pull?since=<epochMillis>` (Bearer token) -> `{serverTime, comics[], chapterProgress[]}`
- `POST /sync/push` (Bearer token) `{comics[], chapterProgress[]}` -> `{applied: {comics, chapterProgress}, serverTime}`

Conflict resolution is last-write-wins by the `updatedAt` (epoch millis) field on each record.
Deleting a comic locally does not remove it from the cloud — only archiving syncs as a state
change. This is a personal-library backup/sync layer, not a fully synchronized multi-writer store.
