import { randomUUID } from 'node:crypto';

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
    const { rows: userRows } = await pool.query<{ role: string }>(
      'SELECT role FROM users WHERE id = $1',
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
    return { accessToken, refreshToken: nextRefresh, deviceId };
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

  return app;
}

export type { Queryable };
