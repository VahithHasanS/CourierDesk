-- CourierDesk server schema v1: tenant tables mirror the Drift client
-- schema (camelCase JSON on the wire, snake_case columns), plus the sync
-- change feed, idempotency store and audit log. Money is BIGINT paise.

CREATE TABLE IF NOT EXISTS accounts (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  sync_epoch INTEGER NOT NULL DEFAULT 1,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  email TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'owner' CHECK (role IN ('owner', 'staff')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  disabled_at TIMESTAMPTZ
);
CREATE UNIQUE INDEX IF NOT EXISTS users_email_lower_idx
  ON users (lower(email));

CREATE TABLE IF NOT EXISTS devices (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  name TEXT NOT NULL DEFAULT '',
  refresh_hash TEXT,
  prev_refresh_hash TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_seen_at TIMESTAMPTZ,
  revoked_at TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS customers (
  id TEXT PRIMARY KEY,
  account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  phone TEXT NOT NULL DEFAULT '',
  city TEXT NOT NULL DEFAULT '',
  account TEXT NOT NULL DEFAULT 'CASH' CHECK (account IN ('CASH', 'CREDIT')),
  outstanding_paise BIGINT NOT NULL DEFAULT 0,
  bill_count INTEGER NOT NULL DEFAULT 0,
  last_booking TIMESTAMPTZ NOT NULL DEFAULT now(),
  notes TEXT NOT NULL DEFAULT '',
  deleted_at TIMESTAMPTZ,
  version_seq BIGINT NOT NULL DEFAULT 0,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bills (
  id TEXT PRIMARY KEY,
  account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  bill_no TEXT NOT NULL,
  customer_id TEXT NOT NULL DEFAULT '',
  from_name TEXT NOT NULL,
  from_city TEXT NOT NULL DEFAULT '',
  from_phone TEXT NOT NULL DEFAULT '',
  to_name TEXT NOT NULL DEFAULT '',
  to_city TEXT NOT NULL DEFAULT '',
  to_phone TEXT NOT NULL DEFAULT '',
  actual_paise BIGINT NOT NULL DEFAULT 0,
  booking_date TIMESTAMPTZ NOT NULL,
  submitted_at TIMESTAMPTZ NOT NULL,
  source TEXT NOT NULL DEFAULT 'Branch',
  account TEXT NOT NULL DEFAULT 'CASH' CHECK (account IN ('CASH', 'CREDIT')),
  payment_method TEXT NOT NULL DEFAULT 'Wallet',
  tracking_status TEXT NOT NULL DEFAULT 'booked',
  kind TEXT NOT NULL DEFAULT 'small' CHECK (kind IN ('small', 'bulk')),
  quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity >= 1),
  tracking_id TEXT,
  actual_known BOOLEAN NOT NULL DEFAULT TRUE,
  awb TEXT,
  weight_grams INTEGER,
  remarks TEXT NOT NULL DEFAULT '',
  commission_rate_bp INTEGER,
  deleted_at TIMESTAMPTZ,
  version_seq BIGINT NOT NULL DEFAULT 0,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS bills_account_booking_idx
  ON bills (account_id, booking_date);

CREATE TABLE IF NOT EXISTS bill_payments (
  id TEXT PRIMARY KEY,
  account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  bill_id TEXT NOT NULL REFERENCES bills(id) ON DELETE CASCADE,
  amount_paise BIGINT NOT NULL CHECK (amount_paise > 0),
  method TEXT NOT NULL DEFAULT 'Wallet',
  paid_at TIMESTAMPTZ NOT NULL,
  note TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS bill_payments_bill_idx
  ON bill_payments (account_id, bill_id);

CREATE TABLE IF NOT EXISTS bulk_documents (
  id TEXT PRIMARY KEY,
  account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  bill_id TEXT NOT NULL REFERENCES bills(id) ON DELETE CASCADE,
  to_name TEXT NOT NULL DEFAULT '',
  to_city TEXT NOT NULL DEFAULT '',
  to_phone TEXT NOT NULL DEFAULT '',
  to_pincode TEXT NOT NULL DEFAULT '',
  to_address TEXT NOT NULL DEFAULT '',
  tracking_id TEXT,
  status TEXT NOT NULL DEFAULT 'booked',
  created_at TIMESTAMPTZ NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL,
  deleted_at TIMESTAMPTZ,
  version_seq BIGINT NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS bulk_documents_bill_idx
  ON bulk_documents (account_id, bill_id);

CREATE TABLE IF NOT EXISTS expenses (
  id TEXT PRIMARY KEY,
  account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  category TEXT NOT NULL,
  amount_paise BIGINT NOT NULL DEFAULT 0,
  spent_at TIMESTAMPTZ NOT NULL,
  method TEXT NOT NULL DEFAULT 'Wallet',
  note TEXT NOT NULL DEFAULT '',
  deleted_at TIMESTAMPTZ,
  version_seq BIGINT NOT NULL DEFAULT 0,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS complaints (
  id TEXT PRIMARY KEY,
  account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  customer_name TEXT NOT NULL,
  category TEXT NOT NULL,
  description TEXT NOT NULL,
  priority TEXT NOT NULL DEFAULT 'medium',
  status TEXT NOT NULL DEFAULT 'open',
  created_at TIMESTAMPTZ NOT NULL,
  bill_no TEXT,
  follow_up_at TIMESTAMPTZ,
  deleted_at TIMESTAMPTZ,
  version_seq BIGINT NOT NULL DEFAULT 0,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

--- Sync infrastructure -----------------------------------------------------

CREATE TABLE IF NOT EXISTS sync_changes (
  seq BIGSERIAL PRIMARY KEY,
  account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  entity TEXT NOT NULL,
  entity_id TEXT NOT NULL,
  op TEXT NOT NULL CHECK (op IN ('upsert', 'delete')),
  changed_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS sync_changes_account_seq_idx
  ON sync_changes (account_id, seq);

CREATE TABLE IF NOT EXISTS processed_mutations (
  account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  mutation_id TEXT NOT NULL,
  entity TEXT NOT NULL,
  entity_id TEXT NOT NULL,
  status TEXT NOT NULL,
  server_seq BIGINT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (account_id, mutation_id)
);

CREATE TABLE IF NOT EXISTS audit_log (
  id BIGSERIAL PRIMARY KEY,
  account_id TEXT NOT NULL,
  user_id TEXT,
  device_id TEXT,
  action TEXT NOT NULL,
  entity TEXT NOT NULL,
  entity_id TEXT NOT NULL,
  detail JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS audit_log_account_idx
  ON audit_log (account_id, created_at DESC);
