import type pg from 'pg';
import { z } from 'zod';

import type { Queryable } from './db.js';

/**
 * Offline-first sync protocol (docs/SYNC.md in the project repo).
 *
 * Push: client sends ops with a unique mutationId and the baseSeq it last
 * saw for the entity. The server applies each op in its own transaction,
 * dedupes by mutationId, and answers per-op. Conflicts (baseSeq mismatch)
 * never overwrite — the server copy is returned for explicit resolution.
 * Payments are append-only and merge by derivation.
 *
 * Pull: cursor-based delta from the sync_changes feed (BIGSERIAL seq).
 */

export const ENTITIES = [
  'bills',
  'bill_payments',
  'bulk_documents',
  'customers',
  'expenses',
  'complaints',
  'bill_activity',
  'remittances',
  'invoices',
] as const;
export type EntityName = (typeof ENTITIES)[number];

const SNAKE: Record<string, string> = {
  billNo: 'bill_no',
  customerId: 'customer_id',
  fromName: 'from_name',
  fromCity: 'from_city',
  fromPhone: 'from_phone',
  toName: 'to_name',
  toCity: 'to_city',
  toPhone: 'to_phone',
  actualPaise: 'actual_paise',
  bookingDate: 'booking_date',
  submittedAt: 'submitted_at',
  paymentMethod: 'payment_method',
  trackingStatus: 'tracking_status',
  trackingId: 'tracking_id',
  actualKnown: 'actual_known',
  weightGrams: 'weight_grams',
  commissionRateBp: 'commission_rate_bp',
  billId: 'bill_id',
  amountPaise: 'amount_paise',
  paidAt: 'paid_at',
  toPincode: 'to_pincode',
  toAddress: 'to_address',
  followUpAt: 'follow_up_at',
  billNoRef: 'bill_no',
  customerName: 'customer_name',
  detailJson: 'detail_json',
  outstandingPaise: 'outstanding_paise',
  billCount: 'bill_count',
  lastBooking: 'last_booking',
  spentAt: 'spent_at',
  createdAt: 'created_at',
  updatedAt: 'updated_at',
  periodStart: 'period_start',
  periodEnd: 'period_end',
  grossPaise: 'gross_paise',
  commissionPaise: 'commission_paise',
  payablePaise: 'payable_paise',
  bookingCount: 'booking_count',
  excludedPendingCount: 'excluded_pending_count',
  subtotalPaise: 'subtotal_paise',
  customerPhone: 'customer_phone',
  fromDate: 'from_date',
  toDate: 'to_date',
  linesJson: 'lines_json',
};

interface EntityConfig {
  table: string;
  /** camelCase payload keys stored as columns, excluding id/account linkage. */
  fields: string[];
  immutable?: boolean;
}

const BILL_FIELDS = [
  'billNo', 'customerId', 'fromName', 'fromCity', 'fromPhone', 'toName',
  'toCity', 'toPhone', 'actualPaise', 'bookingDate', 'submittedAt',
  'source', 'account', 'paymentMethod', 'trackingStatus', 'kind',
  'quantity', 'trackingId', 'actualKnown', 'awb', 'weightGrams', 'remarks',
  'commissionRateBp',
];

export const ENTITY_CONFIG: Record<EntityName, EntityConfig> = {
  bills: { table: 'bills', fields: BILL_FIELDS },
  bill_payments: {
    table: 'bill_payments',
    fields: ['billId', 'amountPaise', 'method', 'paidAt', 'note'],
    immutable: true,
  },
  bulk_documents: {
    table: 'bulk_documents',
    fields: [
      'billId', 'toName', 'toCity', 'toPhone', 'toPincode', 'toAddress',
      'trackingId', 'status', 'createdAt', 'updatedAt',
    ],
  },
  customers: {
    table: 'customers',
    fields: [
      'name', 'phone', 'city', 'account', 'outstandingPaise', 'billCount',
      'lastBooking', 'notes',
    ],
  },
  expenses: {
    table: 'expenses',
    fields: ['category', 'amountPaise', 'spentAt', 'method', 'note'],
  },
  bill_activity: {
    table: 'bill_activity',
    fields: ['billId', 'kind', 'summary', 'detailJson', 'createdAt', 'actor'],
    immutable: true,
  },
  remittances: {
    table: 'remittances',
    fields: [
      'periodStart', 'periodEnd', 'grossPaise', 'commissionPaise',
      'payablePaise', 'billCount', 'bookingCount', 'excludedPendingCount',
      'note', 'createdAt',
    ],
  },
  invoices: {
    table: 'invoices',
    fields: [
      'number', 'customerId', 'customerName', 'customerPhone', 'fromDate',
      'toDate', 'subtotalPaise', 'billCount', 'excludedPendingCount',
      'linesJson', 'createdAt',
    ],
  },
  complaints: {
    table: 'complaints',
    fields: [
      'customerName', 'category', 'description', 'priority', 'status',
      // billNo maps to bill_no_ref to avoid clashing with bills.bill_no
      // in generic code; complaints table column is bill_no.
      'createdAt', 'billNo', 'trackingId', 'followUpAt',
    ],
  },
};

const idStr = z.string().min(1).max(128);
const money = z.number().int().min(0).max(9_000_000_000_000);
// Accept ISO timestamps with offset/Z, and naive ones (treated as UTC)
// so older clients that emit naive local strings still sync.
const isoDate = z.preprocess((v) => {
  if (typeof v !== 'string') return v;
  return /(Z|[+-]\d{2}:?\d{2})$/.test(v) ? v : `${v}Z`;
}, z.string().datetime({ offset: true }));
const optStr = z.string().max(2000).nullish();
const reqStr = z.string().max(2000);

const billSchema = z
  .object({
    id: idStr,
    billNo: reqStr,
    customerId: z.string().max(128),
    fromName: reqStr,
    fromCity: z.string().max(200),
    fromPhone: z.string().max(40),
    toName: z.string().max(500),
    toCity: z.string().max(200),
    toPhone: z.string().max(40),
    actualPaise: money,
    paidPaise: money.optional(), // accepted, ignored: server re-derives
    bookingDate: isoDate,
    submittedAt: isoDate,
    source: reqStr.max(100),
    account: z.enum(['CASH', 'CREDIT']),
    paymentMethod: reqStr.max(100),
    trackingStatus: reqStr.max(50),
    awb: optStr,
    weightGrams: z.number().int().min(0).max(10_000_000).nullish(),
    remarks: z.string().max(2000).optional(),
    commissionRateBp: z.number().int().min(0).max(10000).nullish(),
    kind: z.enum(['small', 'bulk']),
    quantity: z.number().int().min(1).max(5000),
    trackingId: optStr,
    actualKnown: z.boolean(),
  })
  .passthrough();

const paymentSchema = z
  .object({
    id: idStr,
    billId: idStr,
    amountPaise: z.number().int().positive().max(9_000_000_000_000),
    method: reqStr.max(100),
    paidAt: isoDate,
    note: z.string().max(2000).optional(),
  })
  .passthrough();

const bulkDocSchema = z
  .object({
    id: idStr,
    billId: idStr,
    toName: z.string().max(500),
    toCity: z.string().max(200),
    toPhone: z.string().max(40).optional(),
    toPincode: z.string().max(20).optional(),
    toAddress: z.string().max(2000).optional(),
    trackingId: optStr,
    status: reqStr.max(50),
    createdAt: isoDate,
    updatedAt: isoDate,
  })
  .passthrough();

const customerSchema = z
  .object({
    id: idStr,
    name: reqStr,
    phone: z.string().max(40),
    city: z.string().max(200),
    account: z.enum(['CASH', 'CREDIT']),
    outstandingPaise: money,
    billCount: z.number().int().min(0),
    lastBooking: isoDate,
    notes: z.string().max(2000).optional(),
  })
  .passthrough();

const expenseSchema = z
  .object({
    id: idStr,
    category: reqStr.max(50),
    amountPaise: money,
    spentAt: isoDate,
    method: reqStr.max(100),
    note: z.string().max(2000).optional(),
  })
  .passthrough();

const billActivitySchema = z
  .object({
    id: idStr,
    billId: idStr,
    kind: reqStr.max(50),
    summary: z.string().max(500),
    detailJson: z.string().max(5000).nullish(),
    createdAt: isoDate,
    actor: z.string().max(100).optional(),
  })
  .passthrough();

const remittanceSchema = z
  .object({
    id: idStr,
    periodStart: isoDate,
    periodEnd: isoDate,
    grossPaise: money,
    commissionPaise: money,
    payablePaise: money,
    billCount: z.number().int().min(0),
    bookingCount: z.number().int().min(0),
    excludedPendingCount: z.number().int().min(0).optional(),
    note: z.string().max(2000).optional(),
    createdAt: isoDate,
  })
  .passthrough();

const invoiceSchema = z
  .object({
    id: idStr,
    number: reqStr.max(50),
    customerId: idStr,
    customerName: reqStr.max(500),
    customerPhone: z.string().max(40).optional(),
    fromDate: isoDate,
    toDate: isoDate,
    subtotalPaise: money,
    billCount: z.number().int().min(0),
    excludedPendingCount: z.number().int().min(0).optional(),
    linesJson: z.string().max(2_000_000),
    createdAt: isoDate,
  })
  .passthrough();

const complaintSchema = z
  .object({
    id: idStr,
    customerName: reqStr,
    category: reqStr.max(100),
    description: reqStr,
    priority: reqStr.max(50),
    status: reqStr.max(50),
    createdAt: isoDate,
    billNo: optStr,
    trackingId: optStr,
    followUpAt: isoDate.nullish(),
  })
  .passthrough();

export const ENTITY_SCHEMAS: Record<EntityName, z.ZodTypeAny> = {
  bills: billSchema,
  bill_payments: paymentSchema,
  bulk_documents: bulkDocSchema,
  customers: customerSchema,
  expenses: expenseSchema,
  complaints: complaintSchema,
  bill_activity: billActivitySchema,
  remittances: remittanceSchema,
  invoices: invoiceSchema,
};

export interface SyncOp {
  mutationId: string;
  entity: string;
  entityId: string;
  op: 'upsert' | 'delete' | 'reset';
  baseSeq: number;
  payload?: Record<string, unknown>;
}

export interface OpResult {
  mutationId: string;
  status: 'accepted' | 'conflict' | 'rejected';
  serverSeq?: number;
  serverVersion?: number;
  serverPayload?: Record<string, unknown> | null;
  error?: string;
}

type Row = Record<string, unknown>;

function toPayload(
  entity: EntityName,
  row: Row,
  paidPaiseByBill?: Map<string, number>,
): Record<string, unknown> {
  const cfg = ENTITY_CONFIG[entity];
  const out: Record<string, unknown> = { id: row.id };
  for (const field of cfg.fields) {
    const column =
      entity === 'complaints' && field === 'billNo'
        ? 'bill_no'
        : (SNAKE[field] ?? field);
    let value = row[column];
    if (value instanceof Date) value = value.toISOString();
    if (typeof value === 'string' && BIGINT_FIELDS.has(column)) {
      value = Number(value);
    }
    out[field] = value ?? null;
  }
  if (entity === 'bills') {
    out.paidPaise = paidPaiseByBill?.get(String(row.id)) ?? 0;
  }
  return out;
}

const BIGINT_FIELDS = new Set([
  'actual_paise',
  'amount_paise',
  'outstanding_paise',
  'gross_paise',
  'commission_paise',
  'payable_paise',
  'subtotal_paise',
]);

async function paidTotals(
  db: Queryable,
  accountId: string,
  billIds: string[],
): Promise<Map<string, number>> {
  const map = new Map<string, number>();
  if (billIds.length === 0) return map;
  const { rows } = await db.query<{ bill_id: string; total: string }>(
    `SELECT bill_id, COALESCE(SUM(amount_paise),0)::text AS total
       FROM bill_payments
      WHERE account_id = $1 AND bill_id = ANY($2)
      GROUP BY bill_id`,
    [accountId, billIds],
  );
  for (const r of rows) map.set(r.bill_id, Number(r.total));
  return map;
}

async function audit(
  db: Queryable,
  accountId: string,
  userId: string | null,
  deviceId: string | null,
  action: string,
  entity: string,
  entityId: string,
  detail: Record<string, unknown>,
): Promise<void> {
  await db.query(
    `INSERT INTO audit_log(account_id, user_id, device_id, action, entity, entity_id, detail)
     VALUES ($1,$2,$3,$4,$5,$6,$7)`,
    [accountId, userId, deviceId, action, entity, entityId, JSON.stringify(detail)],
  );
}

async function recordMutation(
  db: Queryable,
  accountId: string,
  op: SyncOp,
  result: OpResult,
): Promise<void> {
  // Rejected ops are NOT recorded: a repaired client may retry the same
  // mutation id, and recording the failure would dedupe it forever.
  if (result.status === 'rejected') return;
  await db.query(
    `INSERT INTO processed_mutations(account_id, mutation_id, entity, entity_id, status, server_seq)
     VALUES ($1,$2,$3,$4,$5,$6)
     ON CONFLICT (account_id, mutation_id) DO NOTHING`,
    [
      accountId,
      op.mutationId,
      op.entity,
      op.entityId,
      result.status,
      result.serverSeq ?? null,
    ],
  );
}

async function emitChange(
  db: Queryable,
  accountId: string,
  entity: string,
  entityId: string,
  op: 'upsert' | 'delete',
): Promise<number> {
  const { rows } = await db.query<{ seq: string }>(
    `INSERT INTO sync_changes(account_id, entity, entity_id, op)
     VALUES ($1,$2,$3,$4) RETURNING seq`,
    [accountId, entity, entityId, op],
  );
  return Number(rows[0].seq);
}

async function applyReset(
  client: pg.PoolClient,
  accountId: string,
  userId: string,
  deviceId: string,
  op: SyncOp,
): Promise<OpResult> {
  const epoch = Number(op.payload?.epoch ?? 0);
  if (!Number.isInteger(epoch) || epoch < 1) {
    return { mutationId: op.mutationId, status: 'rejected', error: 'invalid epoch' };
  }
  const { rows } = await client.query<{ sync_epoch: number }>(
    'SELECT sync_epoch FROM accounts WHERE id = $1 FOR UPDATE',
    [accountId],
  );
  const current = rows[0]?.sync_epoch ?? 1;
  if (epoch <= current) {
    return { mutationId: op.mutationId, status: 'accepted', serverSeq: 0 };
  }
  await client.query(
    'DELETE FROM bill_payments WHERE account_id = $1',
    [accountId],
  );
  await client.query(
    'DELETE FROM bulk_documents WHERE account_id = $1',
    [accountId],
  );
  await client.query('DELETE FROM bills WHERE account_id = $1', [accountId]);
  await client.query('DELETE FROM customers WHERE account_id = $1', [accountId]);
  await client.query('DELETE FROM expenses WHERE account_id = $1', [accountId]);
  await client.query('DELETE FROM complaints WHERE account_id = $1', [accountId]);
  await client.query(
    'DELETE FROM bill_activity WHERE account_id = $1',
    [accountId],
  );
  await client.query('DELETE FROM sync_changes WHERE account_id = $1', [accountId]);
  await client.query('UPDATE accounts SET sync_epoch = $2 WHERE id = $1', [
    accountId,
    epoch,
  ]);
  await audit(client, accountId, userId, deviceId, 'account_reset', '_account', accountId, { epoch });
  return { mutationId: op.mutationId, status: 'accepted', serverSeq: 0 };
}

async function applyOp(
  client: pg.PoolClient,
  accountId: string,
  userId: string,
  deviceId: string,
  op: SyncOp,
): Promise<OpResult> {
  // Idempotency: replay returns the stored outcome.
  const seen = await client.query<{ status: string; server_seq: string | null }>(
    `SELECT status, server_seq FROM processed_mutations
      WHERE account_id = $1 AND mutation_id = $2`,
    [accountId, op.mutationId],
  );
  if (seen.rows.length > 0) {
    const r = seen.rows[0];
    return {
      mutationId: op.mutationId,
      status: r.status as OpResult['status'],
      serverSeq: r.server_seq == null ? undefined : Number(r.server_seq),
    };
  }

  if (op.entity === '_account' && op.op === 'reset') {
    const result = await applyReset(client, accountId, userId, deviceId, op);
    await recordMutation(client, accountId, op, result);
    return result;
  }

  const entity = op.entity as EntityName;
  const cfg = ENTITY_CONFIG[entity];
  if (!cfg) {
    const rejected: OpResult = {
      mutationId: op.mutationId,
      status: 'rejected',
      error: `unknown entity ${op.entity}`,
    };
    await recordMutation(client, accountId, op, rejected);
    return rejected;
  }

  if (op.op === 'delete' && cfg.immutable) {
    const rejected: OpResult = {
      mutationId: op.mutationId,
      status: 'rejected',
      error: 'payments are immutable and cannot be deleted',
    };
    await recordMutation(client, accountId, op, rejected);
    return rejected;
  }

  // Current server state of the entity (locked for the transaction).
  const existing = await client.query<Row>(
    `SELECT * FROM ${cfg.table} WHERE id = $1 AND account_id = $2 FOR UPDATE`,
    [op.entityId, accountId],
  );
  const existingRow = existing.rows[0] as Row | undefined;
  const serverVersion = existingRow ? Number(existingRow.version_seq ?? 0) : 0;

  const conflictResult = async (): Promise<OpResult> => {
    let serverPayload: Record<string, unknown> | null = null;
    if (existingRow && !existingRow.deleted_at) {
      const totals =
        entity === 'bills'
          ? await paidTotals(client, accountId, [String(existingRow.id)])
          : undefined;
      serverPayload = toPayload(entity, existingRow, totals);
    }
    const result: OpResult = {
      mutationId: op.mutationId,
      status: 'conflict',
      serverSeq: serverVersion,
      serverVersion,
      serverPayload,
    };
    await recordMutation(client, accountId, op, result);
    return result;
  };

  if (op.op === 'upsert') {
    const parsed = ENTITY_SCHEMAS[entity].safeParse(op.payload ?? {});
    if (!parsed.success) {
      const rejected: OpResult = {
        mutationId: op.mutationId,
        status: 'rejected',
        error: parsed.error.issues
          .slice(0, 3)
          .map((i) => `${i.path.join('.')}: ${i.message}`)
          .join('; '),
      };
      await recordMutation(client, accountId, op, rejected);
      return rejected;
    }
    const data = parsed.data as Record<string, unknown>;
    if (String(data.id) !== op.entityId) {
      const rejected: OpResult = {
        mutationId: op.mutationId,
        status: 'rejected',
        error: 'payload id does not match entityId',
      };
      await recordMutation(client, accountId, op, rejected);
      return rejected;
    }

    if (entity === 'bills') {
      const account = String(data.account ?? '');
      const actualKnown = data.actualKnown !== false;
      if (!actualKnown && account !== 'CREDIT') {
        const rejected: OpResult = {
          mutationId: op.mutationId,
          status: 'rejected',
          error: 'amount-pending is only allowed for CREDIT accounts',
        };
        await recordMutation(client, accountId, op, rejected);
        return rejected;
      }
    }

    if (cfg.immutable) {
      if (entity === 'bill_payments') {
        const bill = await client.query(
          `SELECT 1 FROM bills WHERE id = $1 AND account_id = $2 AND deleted_at IS NULL`,
          [String(data.billId), accountId],
        );
        if (bill.rows.length === 0) {
          const rejected: OpResult = {
            mutationId: op.mutationId,
            status: 'rejected',
            error: 'bill not found',
          };
          await recordMutation(client, accountId, op, rejected);
          return rejected;
        }
      }
      // Insert-only: duplicate ids dedupe to accepted.
      const columns = cfg.fields.map(
        (f) =>
          entity === 'complaints' && f === 'billNo'
            ? 'bill_no'
            : (SNAKE[f] ?? f),
      );
      const values = cfg.fields.map((f) => data[f] ?? null);
      const placeholders = columns.map((_, i) => `$${i + 3}`).join(', ');
      await client.query(
        `INSERT INTO ${cfg.table} (id, account_id, ${columns.join(', ')})
         VALUES ($1, $2, ${placeholders})
         ON CONFLICT (id) DO NOTHING`,
        [op.entityId, accountId, ...values],
      );
      const seq = await emitChange(client, accountId, entity, op.entityId, 'upsert');
      if (entity === 'bill_payments') {
        await audit(client, accountId, userId, deviceId, 'payment_recorded', entity, op.entityId, {
          billId: String(data.billId),
          amountPaise: Number(data.amountPaise),
        });
      }
      const result: OpResult = { mutationId: op.mutationId, status: 'accepted', serverSeq: seq };
      await recordMutation(client, accountId, op, result);
      return result;
    }

    // Version check for mutable entities.
    if (existingRow) {
      if (Number(op.baseSeq ?? 0) !== serverVersion) return conflictResult();
    } else if (Number(op.baseSeq ?? 0) !== 0) {
      return conflictResult();
    }

    // updated_at/deleted_at are server-managed below; a client field that maps
    // to them (bulk_documents sends updatedAt) would otherwise be written
    // twice and PostgreSQL rejects the whole statement.
    const serverManaged = new Set(['updated_at', 'deleted_at']);
    const fieldColumns = cfg.fields
      .map((f) => ({
        column:
          entity === 'complaints' && f === 'billNo'
            ? 'bill_no'
            : (SNAKE[f] ?? f),
        value: data[f] ?? null,
      }))
      .filter((f) => !serverManaged.has(f.column));
    const columns = fieldColumns.map((f) => f.column);
    const values = fieldColumns.map((f) => f.value);
    const placeholders = columns.map((_, i) => `$${i + 3}`).join(', ');
    const updates = columns
      .map((c) => `${c} = EXCLUDED.${c}`)
      .join(', ');
    await client.query(
      `INSERT INTO ${cfg.table} (id, account_id, ${columns.join(', ')}, deleted_at, updated_at)
       VALUES ($1, $2, ${placeholders}, NULL, now())
       ON CONFLICT (id) DO UPDATE SET account_id = EXCLUDED.account_id, ${updates},
         deleted_at = NULL, updated_at = now()`,
      [op.entityId, accountId, ...values],
    );
    const seq = await emitChange(client, accountId, entity, op.entityId, 'upsert');
    await client.query(
      `UPDATE ${cfg.table} SET version_seq = $3 WHERE id = $1 AND account_id = $2`,
      [op.entityId, accountId, seq],
    );
    if (entity === 'bills') {
      await audit(client, accountId, userId, deviceId, 'bill_upserted', entity, op.entityId, {
        billNo: String(data.billNo ?? ''),
        actualPaise: Number(data.actualPaise ?? 0),
        actualKnown: data.actualKnown !== false,
      });
    }
    const result: OpResult = { mutationId: op.mutationId, status: 'accepted', serverSeq: seq };
    await recordMutation(client, accountId, op, result);
    return result;
  }

  // op === 'delete'
  if (!existingRow) {
    const result: OpResult = { mutationId: op.mutationId, status: 'accepted', serverSeq: 0 };
    await recordMutation(client, accountId, op, result);
    return result;
  }
  if (Number(op.baseSeq ?? 0) !== serverVersion) return conflictResult();
  await client.query(
    `UPDATE ${cfg.table} SET deleted_at = now(), updated_at = now()
      WHERE id = $1 AND account_id = $2`,
    [op.entityId, accountId],
  );
  const seq = await emitChange(client, accountId, entity, op.entityId, 'delete');
  await client.query(
    `UPDATE ${cfg.table} SET version_seq = $3 WHERE id = $1 AND account_id = $2`,
    [op.entityId, accountId, seq],
  );
  const result: OpResult = { mutationId: op.mutationId, status: 'accepted', serverSeq: seq };
  await recordMutation(client, accountId, op, result);
  return result;
}

export interface PushOutcome {
  results: OpResult[];
}

export async function pushOps(
  pool: pg.Pool,
  accountId: string,
  userId: string,
  deviceId: string,
  ops: SyncOp[],
): Promise<PushOutcome> {
  const results: OpResult[] = [];
  for (const op of ops) {
    const client = await pool.connect();
    try {
      await client.query('BEGIN');
      const result = await applyOp(client, accountId, userId, deviceId, op);
      await client.query('COMMIT');
      results.push(result);
    } catch (err) {
      await client.query('ROLLBACK');
      results.push({
        mutationId: op.mutationId,
        status: 'rejected',
        error: err instanceof Error ? err.message : 'internal error',
      });
    } finally {
      client.release();
    }
  }
  return { results };
}

export interface PullChange {
  seq: number;
  entity: string;
  entityId: string;
  op: 'upsert' | 'delete';
  payload: Record<string, unknown> | null;
}

export interface PullOutcome {
  epoch: number;
  epochMismatch: boolean;
  resyncRequired: boolean;
  changes: PullChange[];
  cursor: number;
  hasMore: boolean;
  latestSeq: number;
}

export async function pullChanges(
  pool: pg.Pool,
  accountId: string,
  since: number,
  limit: number,
  clientEpoch: number | null,
): Promise<PullOutcome> {
  const acc = await pool.query<{ sync_epoch: number; max_seq: string | null; min_seq: string | null }>(
    `SELECT a.sync_epoch,
            (SELECT MAX(seq) FROM sync_changes WHERE account_id = a.id) AS max_seq,
            (SELECT MIN(seq) FROM sync_changes WHERE account_id = a.id) AS min_seq
       FROM accounts a WHERE a.id = $1`,
    [accountId],
  );
  const epoch = acc.rows[0]?.sync_epoch ?? 1;
  const latestSeq = acc.rows[0]?.max_seq == null ? 0 : Number(acc.rows[0].max_seq);
  const minSeq = acc.rows[0]?.min_seq == null ? null : Number(acc.rows[0].min_seq);

  if (clientEpoch != null && clientEpoch !== epoch) {
    return {
      epoch,
      epochMismatch: true,
      resyncRequired: true,
      changes: [],
      cursor: since,
      hasMore: false,
      latestSeq,
    };
  }

  const resyncRequired =
    since > 0 && minSeq != null && since < minSeq - 1;

  const { rows } = await pool.query<{
    seq: string;
    entity: string;
    entity_id: string;
    op: 'upsert' | 'delete';
  }>(
    `SELECT seq, entity, entity_id, op FROM sync_changes
      WHERE account_id = $1 AND seq > $2 ORDER BY seq LIMIT $3`,
    [accountId, since, limit + 1],
  );
  const hasMore = rows.length > limit;
  const page = hasMore ? rows.slice(0, limit) : rows;

  const billIds = page
    .filter((r) => r.entity === 'bills')
    .map((r) => r.entity_id);
  const totals = await paidTotals(pool, accountId, billIds);

  const changes: PullChange[] = [];
  for (const row of page) {
    const seq = Number(row.seq);
    if (row.op === 'delete') {
      changes.push({ seq, entity: row.entity, entityId: row.entity_id, op: 'delete', payload: null });
      continue;
    }
    const entity = row.entity as EntityName;
    const cfg = ENTITY_CONFIG[entity];
    if (!cfg) continue;
    const found = await pool.query<Row>(
      `SELECT * FROM ${cfg.table} WHERE id = $1 AND account_id = $2`,
      [row.entity_id, accountId],
    );
    const entityRow = found.rows[0] as Row | undefined;
    if (!entityRow || entityRow.deleted_at) {
      changes.push({ seq, entity: row.entity, entityId: row.entity_id, op: 'delete', payload: null });
      continue;
    }
    changes.push({
      seq,
      entity: row.entity,
      entityId: row.entity_id,
      op: 'upsert',
      payload: toPayload(entity, entityRow, totals),
    });
  }

  return {
    epoch,
    epochMismatch: false,
    resyncRequired,
    changes,
    cursor: changes.length > 0 ? changes[changes.length - 1].seq : since,
    hasMore,
    latestSeq,
  };
}

export async function latestSeq(pool: pg.Pool, accountId: string): Promise<number> {
  const { rows } = await pool.query<{ max: string | null }>(
    'SELECT MAX(seq) AS max FROM sync_changes WHERE account_id = $1',
    [accountId],
  );
  return rows[0]?.max == null ? 0 : Number(rows[0].max);
}
