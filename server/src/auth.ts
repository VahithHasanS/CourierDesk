import {
  createHmac,
  randomBytes,
  scrypt,
  timingSafeEqual,
  type ScryptOptions,
} from 'node:crypto';

const scryptAsync = promisifySlot(scrypt);

function promisifySlot(fn: typeof scrypt) {
  return (
    password: string | Buffer,
    salt: string | Buffer,
    keylen: number,
    options?: ScryptOptions,
  ): Promise<Buffer> =>
    new Promise((resolve, reject) => {
      fn(password, salt, keylen, options ?? {}, (err, derived) => {
        if (err) reject(err);
        else resolve(derived);
      });
    });
}

// --- Password hashing (built-in scrypt; no native deps to compile) --------
const SCRYPT_N = 16384;
const SCRYPT_R = 8;
const SCRYPT_P = 1;
const KEY_LEN = 32;

export async function hashPassword(password: string): Promise<string> {
  const salt = randomBytes(16);
  const derived = (await scryptAsync(password, salt, KEY_LEN, {
    N: SCRYPT_N,
    r: SCRYPT_R,
    p: SCRYPT_P,
  })) as Buffer;
  return [
    'scrypt',
    SCRYPT_N,
    SCRYPT_R,
    SCRYPT_P,
    salt.toString('base64'),
    derived.toString('base64'),
  ].join('$');
}

export async function verifyPassword(
  password: string,
  stored: string,
): Promise<boolean> {
  const parts = stored.split('$');
  if (parts.length !== 6 || parts[0] !== 'scrypt') return false;
  const [, nStr, rStr, pStr, saltB64, hashB64] = parts;
  const salt = Buffer.from(saltB64, 'base64');
  const expected = Buffer.from(hashB64, 'base64');
  const derived = (await scryptAsync(password, salt, expected.length, {
    N: Number(nStr),
    r: Number(rStr),
    p: Number(pStr),
  })) as Buffer;
  return (
    derived.length === expected.length &&
    timingSafeEqual(derived, expected)
  );
}

// --- Opaque refresh tokens (only SHA-256 hashes are stored) ----------------
export function newRefreshToken(): string {
  return randomBytes(32).toString('base64url');
}

export function hashToken(token: string): string {
  return createHmac('sha256', 'courierdesk-refresh').update(token).digest('hex');
}

// --- HS256 access JWTs (pinned alg, no algorithm confusion) -----------------
export interface AccessClaims {
  sub: string; // user id
  acc: string; // account id
  dev: string; // device id
  role: string;
  iat: number;
  exp: number;
}

function b64url(input: Buffer | string): string {
  return Buffer.from(input).toString('base64url');
}

export function signAccessToken(
  secret: string,
  claims: Omit<AccessClaims, 'iat' | 'exp'>,
  minutes: number,
): string {
  const now = Math.floor(Date.now() / 1000);
  const header = b64url(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
  const payload = b64url(
    JSON.stringify({ ...claims, iat: now, exp: now + minutes * 60 }),
  );
  const sig = createHmac('sha256', secret)
    .update(`${header}.${payload}`)
    .digest('base64url');
  return `${header}.${payload}.${sig}`;
}

export function verifyAccessToken(
  secret: string,
  token: string,
): AccessClaims | null {
  const parts = token.split('.');
  if (parts.length !== 3) return null;
  const [header, payload, sig] = parts;
  const expected = createHmac('sha256', secret)
    .update(`${header}.${payload}`)
    .digest('base64url');
  const a = Buffer.from(sig);
  const b = Buffer.from(expected);
  if (a.length !== b.length || !timingSafeEqual(a, b)) return null;
  try {
    const parsedHeader = JSON.parse(Buffer.from(header, 'base64url').toString());
    if (parsedHeader.alg !== 'HS256') return null;
    const claims = JSON.parse(
      Buffer.from(payload, 'base64url').toString(),
    ) as AccessClaims;
    if (!claims.exp || claims.exp < Math.floor(Date.now() / 1000)) return null;
    return claims;
  } catch {
    return null;
  }
}
