-- Drops the synced library tables, leaving `users` (and therefore accounts and
-- passwords) alone. Run this before re-running schema.sql when the sync tables
-- change shape.
--
-- `chapter_progress` is the pre-v4 per-chapter progress table, replaced by
-- `progress` (one row per comic). Both are dropped so this works whichever
-- shape the database is currently in.
--
-- Order matters: progress rows reference comics.
DROP TABLE IF EXISTS chapter_progress;
DROP TABLE IF EXISTS progress;
DROP TABLE IF EXISTS comics;
