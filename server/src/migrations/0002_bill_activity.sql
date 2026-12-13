-- Bill activity history (sync entity, append-only like payments).
CREATE TABLE IF NOT EXISTS bill_activity (
  id TEXT PRIMARY KEY,
  account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  bill_id TEXT NOT NULL REFERENCES bills(id) ON DELETE CASCADE,
  kind TEXT NOT NULL,
  summary TEXT NOT NULL,
  detail_json TEXT,
  created_at TIMESTAMPTZ NOT NULL,
  actor TEXT NOT NULL DEFAULT 'This device'
);
CREATE INDEX IF NOT EXISTS bill_activity_bill_idx
  ON bill_activity (account_id, bill_id, created_at DESC);
