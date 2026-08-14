CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  created_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS comics (
  user_id TEXT NOT NULL REFERENCES users(id),
  source_id TEXT NOT NULL,
  source_url TEXT NOT NULL,
  title TEXT NOT NULL,
  cover_url TEXT,
  is_archived INTEGER NOT NULL DEFAULT 0,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (user_id, source_id, source_url)
);

-- One reading position per comic: which chapter it was left on, and how far
-- into it. Previously keyed per chapter, which stored a row for every chapter
-- ever opened when only the latest one is ever read back.
CREATE TABLE IF NOT EXISTS progress (
  user_id TEXT NOT NULL REFERENCES users(id),
  comic_source_id TEXT NOT NULL,
  comic_source_url TEXT NOT NULL,
  chapter_source_url TEXT NOT NULL,
  last_image_index INTEGER NOT NULL DEFAULT 0,
  last_scroll_offset REAL NOT NULL DEFAULT 0,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (user_id, comic_source_id, comic_source_url),
  FOREIGN KEY (user_id, comic_source_id, comic_source_url)
    REFERENCES comics(user_id, source_id, source_url)
);

CREATE INDEX IF NOT EXISTS idx_comics_user_updated ON comics(user_id, updated_at);
CREATE INDEX IF NOT EXISTS idx_progress_user_updated ON progress(user_id, updated_at);
