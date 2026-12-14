-- Complaints gain the small-bill Tracking ID (client schema v8).
ALTER TABLE complaints ADD COLUMN IF NOT EXISTS tracking_id TEXT;
