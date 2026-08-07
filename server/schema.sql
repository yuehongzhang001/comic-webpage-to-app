CREATE TABLE users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  created_at INTEGER NOT NULL
);

CREATE TABLE comics (
  user_id TEXT NOT NULL REFERENCES users(id),
  source_id TEXT NOT NULL,
  source_url TEXT NOT NULL,
  title TEXT NOT NULL,
  cover_url TEXT,
  is_archived INTEGER NOT NULL DEFAULT 0,
  last_read_chapter_source_url TEXT,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (user_id, source_id, source_url)
);

CREATE TABLE chapter_progress (
  user_id TEXT NOT NULL REFERENCES users(id),
  comic_source_id TEXT NOT NULL,
  comic_source_url TEXT NOT NULL,
  chapter_source_url TEXT NOT NULL,
  is_read INTEGER NOT NULL DEFAULT 0,
  last_image_index INTEGER NOT NULL DEFAULT 0,
  last_scroll_offset REAL NOT NULL DEFAULT 0,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (user_id, comic_source_id, comic_source_url, chapter_source_url),
  FOREIGN KEY (user_id, comic_source_id, comic_source_url)
    REFERENCES comics(user_id, source_id, source_url)
);

CREATE INDEX idx_comics_user_updated ON comics(user_id, updated_at);
CREATE INDEX idx_progress_user_updated ON chapter_progress(user_id, updated_at);
