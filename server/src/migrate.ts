import { loadConfig } from './config.js';
import { createPool, runMigrations } from './db.js';

const config = loadConfig();
const pool = createPool(config.databaseUrl);
await runMigrations(pool);
console.log('migrations applied');
await pool.end();
