import { randomInt, randomUUID, timingSafeEqual } from 'node:crypto';

import Fastify, {
  type FastifyInstance,
  type FastifyReply,
  type FastifyRequest,
} from 'fastify';
import { z } from 'zod';

import {
  hashPassword,
  hashToken,
  newRefreshToken,
  signAccessToken,
  verifyAccessToken,
  verifyPassword,
  type AccessClaims,
} from './auth.js';
import type { Config } from './config.js';
import type { Queryable } from './db.js';
import {
  ENTITIES,
  latestSeq,
  pullChanges,
  pushOps,
  type SyncOp,
} from './sync.js';
import type pg from 'pg';

declare module 'fastify' {
  interface FastifyRequest {
    claims?: AccessClaims;
  }
}

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(1),
  deviceName: z.string().max(100).optional(),
});

const refreshSchema = z.object({
  deviceId: z.string().min(1),
  refreshToken: z.string().min(1),
});

const changePasswordSchema = z.object({
  currentPassword: z.string().min(1),
  newPassword: z.string().min(8).max(200),
});

const createUserSchema = z.object({
  email: z.string().email(),
  password: z.string().min(8).max(200),
  role: z.enum(['owner', 'staff']),
});

const adminResetSchema = z.object({
  newPassword: z.string().min(8).max(200),
});

const requestResetSchema = z.object({
  email: z.string().email(),
});

const resetWithCodeSchema = z.object({
  email: z.string().email(),
  code: z.string().regex(/^\d{6}$/),
  newPassword: z.string().min(8).max(200),
});

const pushSchema = z.object({
  protocol: z.number().int().default(1),
  ops: z
    .array(
      z.object({
        mutationId: z.string().min(1).max(128),
        entity: z.string().min(1).max(50),
        entityId: z.string().max(128),
        op: z.enum(['upsert', 'delete', 'reset']),
        baseSeq: z.number().int().min(0).default(0),
        payload: z.record(z.unknown()).optional(),
      }),
    )
    .max(200),
});

/** Tiny in-memory login rate limiter (single API instance by design). */
class LoginLimiter {
  private hits = new Map<string, number[]>();

  tooMany(key: string): boolean {
    const now = Date.now();
    const windowMs = 60_000;
    const recent = (this.hits.get(key) ?? []).filter((t) => now - t < windowMs);
    recent.push(now);
    this.hits.set(key, recent);
    return recent.length > 10;
  }
}

export function buildApp(config: Config, pool: pg.Pool): FastifyInstance {
  const app = Fastify({
    logger: true,
    trustProxy: true,
    bodyLimit: 2 * 1024 * 1024,
  });
  const limiter = new LoginLimiter();

  app.get('/healthz', async () => {
    await pool.query('SELECT 1');
    return { ok: true, time: new Date().toISOString() };
  });

  async function requireAuth(req: FastifyRequest): Promise<AccessClaims | null> {
    const header = req.headers.authorization ?? '';
    if (!header.startsWith('Bearer ')) return null;
    const claims = verifyAccessToken(config.jwtSecret, header.slice(7));
    if (!claims) return null;
    // Device must still be active (revocation takes effect immediately).
    const { rows } = await pool.query<{ revoked_at: Date | null }>(
      'SELECT revoked_at FROM devices WHERE id = $1',
      [claims.dev],
    );
    if (rows.length === 0 || rows[0].revoked_at) return null;
    req.claims = claims;
    return claims;
  }

  function unauthorized(reply: FastifyReply) {
    return reply
      .code(401)
      .send({ error: { code: 'unauthorized', message: 'Sign in required' } });
  }

  function forbidden(reply: FastifyReply) {
    return reply
      .code(403)
      .send({ error: { code: 'forbidden', message: 'Admin only' } });
  }

  /// Admin = the account owner role. Staff may use every business feature
  /// but never user management (server-enforced, not just hidden in UI).
  async function requireAdmin(
    req: FastifyRequest,
    reply: FastifyReply,
  ): Promise<AccessClaims | null> {
    const claims = await requireAuth(req);
    if (!claims) {
      unauthorized(reply);
      return null;
    }
    if (claims.role !== 'owner') {
      forbidden(reply);
      return null;
    }
    return claims;
  }

  async function revokeUserDevices(userId: string, exceptDevice?: string) {
    await pool.query(
      `UPDATE devices SET revoked_at = now()
        WHERE user_id = $1 AND revoked_at IS NULL${
          exceptDevice ? ' AND id <> $2' : ''
        }`,
      exceptDevice ? [userId, exceptDevice] : [userId],
    );
  }

  function hashResetCode(userId: string, code: string): string {
    return hashToken(`${userId}:${code}`);
  }

  async function issueSession(
    user: { id: string; account_id: string; role: string },
    deviceName: string,
  ) {
    const deviceId = randomUUID();
    const refreshToken = newRefreshToken();
    await pool.query(
      `INSERT INTO devices(id, user_id, account_id, name, refresh_hash, last_seen_at)
       VALUES ($1,$2,$3,$4,$5, now())`,
      [deviceId, user.id, user.account_id, deviceName, hashToken(refreshToken)],
    );
    const accessToken = signAccessToken(
      config.jwtSecret,
      { sub: user.id, acc: user.account_id, dev: deviceId, role: user.role },
      config.accessTokenMinutes,
    );
    return { accessToken, refreshToken, deviceId };
  }

  app.post('/v1/auth/login', async (req, reply) => {
    const ip = req.ip || 'unknown';
    if (limiter.tooMany(ip)) {
      return reply.code(429).send({
        error: { code: 'rate_limited', message: 'Too many attempts. Try again in a minute.' },
      });
    }
    const parsed = loginSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({
        error: { code: 'validation', message: 'Email and password are required' },
      });
    }
    const { email, password, deviceName } = parsed.data;
    const { rows } = await pool.query<{
      id: string;
      account_id: string;
      password_hash: string;
      role: string;
      disabled_at: Date | null;
    }>(
      `SELECT id, account_id, password_hash, role, disabled_at FROM users
        WHERE lower(email) = lower($1)`,
      [email],
    );
    const user = rows[0];
    const valid =
      user != null &&
      !user.disabled_at &&
      (await verifyPassword(password, user.password_hash));
    if (!valid) {
      return reply.code(401).send({
        error: { code: 'invalid_credentials', message: 'Email or password is wrong' },
      });
    }
    const session = await issueSession(
      { id: user.id, account_id: user.account_id, role: user.role },
      deviceName ?? 'CourierDesk device',
    );
    return { ...session, user: { id: user.id, email, role: user.role, accountId: user.account_id } };
  });

  app.post('/v1/auth/refresh', async (req, reply) => {
    const parsed = refreshSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({ error: { code: 'validation', message: 'deviceId and refreshToken are required' } });
    }
    const { deviceId, refreshToken } = parsed.data;
    const presented = hashToken(refreshToken);
    const { rows } = await pool.query<{
      user_id: string;
      account_id: string;
      refresh_hash: string | null;
      prev_refresh_hash: string | null;
      revoked_at: Date | null;
    }>(
      `SELECT user_id, account_id, refresh_hash, prev_refresh_hash, revoked_at
         FROM devices WHERE id = $1`,
      [deviceId],
    );
    const device = rows[0];
    if (!device || device.revoked_at) {
      return reply.code(401).send({ error: { code: 'unauthorized', message: 'Sign in again' } });
    }
    if (device.refresh_hash !== presented) {
      if (device.prev_refresh_hash === presented) {
        // Rotated token replayed: treat as theft, revoke this device.
        await pool.query('UPDATE devices SET revoked_at = now() WHERE id = $1', [deviceId]);
      }
      return reply.code(401).send({ error: { code: 'unauthorized', message: 'Sign in again' } });
    }
    const { rows: userRows } = await pool.query<{ email: string; role: string }>(
      'SELECT email, role FROM users WHERE id = $1',
      [device.user_id],
    );
    const nextRefresh = newRefreshToken();
    await pool.query(
      `UPDATE devices
          SET prev_refresh_hash = refresh_hash, refresh_hash = $2, last_seen_at = now()
        WHERE id = $1`,
      [deviceId, hashToken(nextRefresh)],
    );
    const accessToken = signAccessToken(
      config.jwtSecret,
      {
        sub: device.user_id,
        acc: device.account_id,
        dev: deviceId,
        role: userRows[0]?.role ?? 'owner',
      },
      config.accessTokenMinutes,
    );
    return {
      accessToken,
      refreshToken: nextRefresh,
      deviceId,
      user: {
        id: device.user_id,
        email: userRows[0]?.email ?? '',
        role: userRows[0]?.role ?? 'owner',
      },
    };
  });

  app.post('/v1/auth/logout', async (req, reply) => {
    const claims = await requireAuth(req);
    if (!claims) return unauthorized(reply);
    await pool.query('UPDATE devices SET revoked_at = now() WHERE id = $1', [claims.dev]);
    return { ok: true };
  });

  app.post('/v1/auth/change-password', async (req, reply) => {
    const claims = await requireAuth(req);
    if (!claims) return unauthorized(reply);
    const parsed = changePasswordSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({ error: { code: 'validation', message: 'Check the passwords' } });
    }
    const { rows } = await pool.query<{ password_hash: string }>(
      'SELECT password_hash FROM users WHERE id = $1',
      [claims.sub],
    );
    if (!(await verifyPassword(parsed.data.currentPassword, rows[0].password_hash))) {
      return reply.code(401).send({
        error: { code: 'invalid_credentials', message: 'Current password is wrong' },
      });
    }
    const hash = await hashPassword(parsed.data.newPassword);
    await pool.query('UPDATE users SET password_hash = $2 WHERE id = $1', [claims.sub, hash]);
    // Sign out every other device.
    await pool.query(
      `UPDATE devices SET revoked_at = now()
        WHERE user_id = $1 AND id <> $2 AND revoked_at IS NULL`,
      [claims.sub, claims.dev],
    );
    return { ok: true };
  });

  app.get('/v1/me', async (req, reply) => {
    const claims = await requireAuth(req);
    if (!claims) return unauthorized(reply);
    const { rows } = await pool.query<{
      email: string;
      role: string;
      account_id: string;
      account_name: string;
      sync_epoch: number;
    }>(
      `SELECT u.email, u.role, u.account_id, a.name AS account_name, a.sync_epoch
         FROM users u JOIN accounts a ON a.id = u.account_id
        WHERE u.id = $1`,
      [claims.sub],
    );
    if (rows.length === 0) return unauthorized(reply);
    const u = rows[0];
    return {
      user: { id: claims.sub, email: u.email, role: u.role },
      account: { id: u.account_id, name: u.account_name, epoch: u.sync_epoch },
      deviceId: claims.dev,
    };
  });

  app.post('/v1/sync/push', async (req, reply) => {
    const claims = await requireAuth(req);
    if (!claims) return unauthorized(reply);
    const parsed = pushSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({
        error: { code: 'validation', message: 'Invalid push payload' },
      });
    }
    const ops = parsed.data.ops as SyncOp[];
    const outcome = await pushOps(pool, claims.acc, claims.sub, claims.dev, ops);
    return { protocol: 1, results: outcome.results };
  });

  app.get('/v1/sync/pull', async (req, reply) => {
    const claims = await requireAuth(req);
    if (!claims) return unauthorized(reply);
    const query = req.query as { since?: string; limit?: string; epoch?: string };
    const since = Math.max(0, Number(query.since ?? 0) || 0);
    const limit = Math.min(1000, Math.max(1, Number(query.limit ?? 500) || 500));
    const clientEpoch =
      query.epoch == null ? null : Number(query.epoch);
    const outcome = await pullChanges(pool, claims.acc, since, limit, clientEpoch);
    return { protocol: 1, ...outcome };
  });

  app.get('/v1/sync/status', async (req, reply) => {
    const claims = await requireAuth(req);
    if (!claims) return unauthorized(reply);
    const seq = await latestSeq(pool, claims.acc);
    const { rows } = await pool.query<{ sync_epoch: number }>(
      'SELECT sync_epoch FROM accounts WHERE id = $1',
      [claims.acc],
    );
    return {
      latestSeq: seq,
      epoch: rows[0]?.sync_epoch ?? 1,
      serverTime: new Date().toISOString(),
      entities: ENTITIES,
    };
  });

  // --- Password reset (no email: admin-approved codes) -------------------

  app.post('/v1/auth/request-reset', async (req, reply) => {
    const ip = req.ip || 'unknown';
    if (limiter.tooMany(`reset:${ip}`)) {
      return reply.code(429).send({
        error: { code: 'rate_limited', message: 'Too many attempts. Try again in a minute.' },
      });
    }
    const parsed = requestResetSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({
        error: { code: 'validation', message: 'Enter a valid email' },
      });
    }
    // Always answer ok: never reveal whether the account exists.
    const { rows } = await pool.query<{
      id: string;
      account_id: string;
      disabled_at: Date | null;
    }>('SELECT id, account_id, disabled_at FROM users WHERE lower(email) = lower($1)', [
      parsed.data.email,
    ]);
    const user = rows[0];
    if (user && !user.disabled_at) {
      await pool.query(
        'DELETE FROM reset_requests WHERE user_id = $1 AND used_at IS NULL',
        [user.id],
      );
      await pool.query(
        'INSERT INTO reset_requests (id, account_id, user_id) VALUES ($1, $2, $3)',
        [randomUUID(), user.account_id, user.id],
      );
    }
    return { ok: true };
  });

  app.post('/v1/auth/reset-with-code', async (req, reply) => {
    const ip = req.ip || 'unknown';
    if (limiter.tooMany(`code:${ip}`)) {
      return reply.code(429).send({
        error: { code: 'rate_limited', message: 'Too many attempts. Try again in a minute.' },
      });
    }
    const parsed = resetWithCodeSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({
        error: { code: 'validation', message: 'Check the code and new password' },
      });
    }
    const invalid = () =>
      reply.code(400).send({
        error: { code: 'invalid_code', message: 'That code is invalid or has expired' },
      });
    const { rows: userRows } = await pool.query<{ id: string }>(
      'SELECT id FROM users WHERE lower(email) = lower($1) AND disabled_at IS NULL',
      [parsed.data.email],
    );
    const user = userRows[0];
    if (!user) return invalid();
    const { rows: reqRows } = await pool.query<{
      id: string;
      code_hash: string;
    }>(
      `SELECT id, code_hash FROM reset_requests
        WHERE user_id = $1 AND used_at IS NULL AND code_hash IS NOT NULL
          AND expires_at > now()
        ORDER BY requested_at DESC LIMIT 1`,
      [user.id],
    );
    const request = reqRows[0];
    if (!request) return invalid();
    const presented = Buffer.from(
      hashResetCode(user.id, parsed.data.code),
      'hex',
    );
    const stored = Buffer.from(request.code_hash, 'hex');
    if (
      presented.length !== stored.length ||
      !timingSafeEqual(presented, stored)
    ) {
      return invalid();
    }
    const hash = await hashPassword(parsed.data.newPassword);
    await pool.query('UPDATE users SET password_hash = $2 WHERE id = $1', [
      user.id,
      hash,
    ]);
    await pool.query('UPDATE reset_requests SET used_at = now() WHERE id = $1', [
      request.id,
    ]);
    await revokeUserDevices(user.id);
    return { ok: true };
  });

  // --- Admin: user management ------------------------------------------------

  app.get('/v1/admin/users', async (req, reply) => {
    const claims = await requireAdmin(req, reply);
    if (!claims) return;
    const { rows } = await pool.query<{
      id: string;
      email: string;
      role: string;
      disabled_at: Date | null;
      created_at: Date;
    }>(
      `SELECT id, email, role, disabled_at, created_at FROM users
        WHERE account_id = $1 ORDER BY created_at, email`,
      [claims.acc],
    );
    return {
      users: rows.map((u) => ({
        id: u.id,
        email: u.email,
        role: u.role,
        disabled: u.disabled_at !== null,
        createdAt: u.created_at,
      })),
    };
  });

  app.post('/v1/admin/users', async (req, reply) => {
    const claims = await requireAdmin(req, reply);
    if (!claims) return;
    const parsed = createUserSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({
        error: { code: 'validation', message: 'Enter a valid email, password (8+ chars) and role' },
      });
    }
    const { rows: existing } = await pool.query<{ id: string }>(
      'SELECT id FROM users WHERE lower(email) = lower($1)',
      [parsed.data.email],
    );
    if (existing.length > 0) {
      return reply.code(409).send({
        error: { code: 'conflict', message: 'An account with that email already exists' },
      });
    }
    const id = randomUUID();
    const hash = await hashPassword(parsed.data.password);
    await pool.query(
      'INSERT INTO users (id, account_id, email, password_hash, role) VALUES ($1, $2, $3, $4, $5)',
      [id, claims.acc, parsed.data.email, hash, parsed.data.role],
    );
    return { user: { id, email: parsed.data.email, role: parsed.data.role } };
  });

  app.post('/v1/admin/users/:id/access', async (req, reply) => {
    const claims = await requireAdmin(req, reply);
    if (!claims) return;
    const targetId = (req.params as { id: string }).id;
    const parsed = z
      .object({ disabled: z.boolean() })
      .safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({
        error: { code: 'validation', message: 'disabled must be a boolean' },
      });
    }
    const { rows } = await pool.query<{ role: string; disabled_at: Date | null }>(
      'SELECT role, disabled_at FROM users WHERE id = $1 AND account_id = $2',
      [targetId, claims.acc],
    );
    const target = rows[0];
    if (!target) {
      return reply.code(404).send({
        error: { code: 'not_found', message: 'User not found' },
      });
    }
    if (parsed.data.disabled) {
      if (targetId === claims.sub) {
        return reply.code(400).send({
          error: { code: 'validation', message: 'You cannot disable your own account' },
        });
      }
      if (target.role === 'owner') {
        const { rows: owners } = await pool.query<{ count: string }>(
          `SELECT count(*)::text AS count FROM users
            WHERE account_id = $1 AND role = 'owner' AND disabled_at IS NULL`,
          [claims.acc],
        );
        if (Number(owners[0].count) <= 1) {
          return reply.code(409).send({
            error: { code: 'conflict', message: 'The last admin cannot be disabled' },
          });
        }
      }
      await pool.query('UPDATE users SET disabled_at = now() WHERE id = $1', [targetId]);
      await revokeUserDevices(targetId);
    } else {
      await pool.query('UPDATE users SET disabled_at = NULL WHERE id = $1', [targetId]);
    }
    return { ok: true };
  });

  app.post('/v1/admin/users/:id/reset-password', async (req, reply) => {
    const claims = await requireAdmin(req, reply);
    if (!claims) return;
    const parsed = adminResetSchema.safeParse(req.body);
    if (!parsed.success) {
      return reply.code(400).send({
        error: { code: 'validation', message: 'Password must be at least 8 characters' },
      });
    }
    const targetId = (req.params as { id: string }).id;
    const { rows } = await pool.query<{ id: string }>(
      'SELECT id FROM users WHERE id = $1 AND account_id = $2',
      [targetId, claims.acc],
    );
    if (rows.length === 0) {
      return reply.code(404).send({
        error: { code: 'not_found', message: 'User not found' },
      });
    }
    const hash = await hashPassword(parsed.data.newPassword);
    await pool.query('UPDATE users SET password_hash = $2 WHERE id = $1', [
      targetId,
      hash,
    ]);
    await revokeUserDevices(targetId, targetId === claims.sub ? claims.dev : undefined);
    return { ok: true };
  });

  app.get('/v1/admin/reset-requests', async (req, reply) => {
    const claims = await requireAdmin(req, reply);
    if (!claims) return;
    const { rows } = await pool.query<{
      id: string;
      email: string;
      requested_at: Date;
      approved: boolean;
      expires_at: Date | null;
    }>(
      `SELECT r.id, u.email, r.requested_at, r.code_hash IS NOT NULL AS approved,
              r.expires_at
         FROM reset_requests r JOIN users u ON u.id = r.user_id
        WHERE r.account_id = $1 AND r.used_at IS NULL
        ORDER BY r.requested_at DESC LIMIT 50`,
      [claims.acc],
    );
    return {
      requests: rows.map((r) => ({
        id: r.id,
        email: r.email,
        requestedAt: r.requested_at,
        approved: r.approved,
        expiresAt: r.expires_at,
      })),
    };
  });

  app.post('/v1/admin/reset-requests/:id/approve', async (req, reply) => {
    const claims = await requireAdmin(req, reply);
    if (!claims) return;
    const requestId = (req.params as { id: string }).id;
    const { rows } = await pool.query<{
      user_id: string;
      code_hash: string | null;
      used_at: Date | null;
    }>(
      'SELECT user_id, code_hash, used_at FROM reset_requests WHERE id = $1 AND account_id = $2',
      [requestId, claims.acc],
    );
    const request = rows[0];
    if (!request || request.used_at) {
      return reply.code(404).send({
        error: { code: 'not_found', message: 'Reset request not found' },
      });
    }
    if (request.code_hash) {
      return reply.code(409).send({
        error: { code: 'conflict', message: 'This request already has a code' },
      });
    }
    const code = String(randomInt(100000, 1000000));
    await pool.query(
      `UPDATE reset_requests
          SET code_hash = $2, expires_at = now() + interval '15 minutes'
        WHERE id = $1`,
      [requestId, hashResetCode(request.user_id, code)],
    );
    // The plaintext code leaves the server exactly once, to the admin.
    return { code };
  });

  return app;
}

export type { Queryable };
