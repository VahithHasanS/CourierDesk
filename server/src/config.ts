export interface Config {
  port: number;
  host: string;
  databaseUrl: string;
  jwtSecret: string;
  accessTokenMinutes: number;
  refreshDays: number;
}

export function loadConfig(): Config {
  const jwtSecret = process.env.JWT_SECRET ?? '';
  if (jwtSecret.length < 32) {
    throw new Error(
      'JWT_SECRET must be set to at least 32 characters (openssl rand -hex 32)',
    );
  }
  const databaseUrl = process.env.DATABASE_URL ?? '';
  if (!databaseUrl) {
    throw new Error('DATABASE_URL must be set');
  }
  return {
    port: Number(process.env.PORT ?? 3000),
    host: process.env.HOST ?? '0.0.0.0',
    databaseUrl,
    jwtSecret,
    accessTokenMinutes: Number(process.env.ACCESS_TOKEN_MINUTES ?? 15),
    refreshDays: Number(process.env.REFRESH_DAYS ?? 90),
  };
}
