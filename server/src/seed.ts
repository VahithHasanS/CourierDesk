import { randomUUID } from 'node:crypto';

import { hashPassword } from './auth.js';
import { loadConfig } from './config.js';
import { createPool, runMigrations } from './db.js';

/**
 * Seed (or reset) the single owner account.
 * Usage: node dist/seed.js <email> <password> [account-name]
 * Creating the owner is deliberately a shell operation on the box —
 * there is no public signup endpoint.
 */
const [email, password, accountName] = process.argv.slice(2);
if (!email || !password || password.length < 8) {
  console.error(
    'usage: node dist/seed.js <email> <password>=8+ chars> [account-name]',
  );
  process.exit(2);
}

const config = loadConfig();
const pool = createPool(config.databaseUrl);
await runMigrations(pool);

const existing = await pool.query<{ id: string; account_id: string }>(
  'SELECT id, account_id FROM users WHERE lower(email) = lower($1)',
  [email],
);
const hash = await hashPassword(password);

if (existing.rows.length > 0) {
  const user = existing.rows[0];
  await pool.query('UPDATE users SET password_hash = $2, disabled_at = NULL WHERE id = $1', [
    user.id,
    hash,
  ]);
  await pool.query(
    'UPDATE devices SET revoked_at = now() WHERE user_id = $1 AND revoked_at IS NULL',
    [user.id],
  );
  console.log(`owner password reset for ${email} (all devices signed out)`);
} else {
  const accountId = randomUUID();
  const userId = randomUUID();
  await pool.query('INSERT INTO accounts(id, name) VALUES ($1, $2)', [
    accountId,
    accountName ?? 'PC-4 Courier Desk',
  ]);
  await pool.query(
    `INSERT INTO users(id, account_id, email, password_hash, role)
     VALUES ($1,$2,$3,$4,'owner')`,
    [userId, accountId, email.toLowerCase(), hash],
  );
  console.log(`owner created: ${email} (account ${accountId})`);
}

await pool.end();
