-- Password reset requests (admin-approved codes, schema v8 client era).
-- A request starts pending (code_hash NULL); an admin approves it, which
-- generates a 6-digit code (only its hash is stored) valid for 15 minutes
-- and single-use. No email delivery: the admin reads the code in the app
-- and hands it to the user.
CREATE TABLE IF NOT EXISTS reset_requests (
  id TEXT PRIMARY KEY,
  account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  requested_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  code_hash TEXT,
  expires_at TIMESTAMPTZ,
  used_at TIMESTAMPTZ
);
CREATE INDEX IF NOT EXISTS reset_requests_pending_idx
  ON reset_requests (account_id, used_at, requested_at DESC);
