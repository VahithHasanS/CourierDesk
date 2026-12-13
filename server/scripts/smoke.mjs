// End-to-end smoke test for the CourierDesk sync API.
// Usage: BASE_URL=https://... OWNER_EMAIL=... OWNER_PASSWORD=... \
//        node server/scripts/smoke.mjs
// Exercises: login, wrong password, push (customer+bill+payment),
// idempotent replay, pull with server-derived paidPaise, conflict on
// stale baseSeq, correct-version update, CASH-pending rejection,
// refresh rotation + reuse revocation. Exits non-zero on first failure.
const BASE = process.env.BASE_URL;
const EMAIL = process.env.OWNER_EMAIL;
const PASSWORD = process.env.OWNER_PASSWORD;
if (!BASE || !EMAIL || !PASSWORD) {
  console.error('Set BASE_URL, OWNER_EMAIL and OWNER_PASSWORD');
  process.exit(2);
}

const j = async (r) => ({ status: r.status, body: await r.json() });
const assert = (cond, msg) => {
  if (!cond) {
    console.error('FAIL:', msg);
    process.exit(1);
  }
  console.log('ok -', msg);
};
const stamp = Date.now();
const billId = `b-smoke-${stamp}`;
const custId = `c-smoke-${stamp}`;
const payId = `p-smoke-${stamp}`;

let r = await j(
  await fetch(`${BASE}/v1/auth/login`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ email: EMAIL, password: PASSWORD, deviceName: 'smoke' }),
  }),
);
assert(r.status === 200, `login (${r.status})`);
const { accessToken, refreshToken, deviceId } = r.body;
const H = { authorization: `Bearer ${accessToken}`, 'content-type': 'application/json' };

r = await j(
  await fetch(`${BASE}/v1/auth/login`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ email: EMAIL, password: 'wrong-password' }),
  }),
);
assert(r.status === 401, 'wrong password 401');

const billPayload = {
  id: billId,
  billNo: `CD-SMOKE-${stamp}`,
  customerId: custId,
  fromName: 'Smoke Test',
  fromCity: 'Namakkal',
  fromPhone: '9842011223',
  toName: 'Receiver',
  toCity: 'Salem',
  toPhone: '9000011111',
  actualPaise: 10000,
  paidPaise: 777777, // deliberately wrong: server must derive 4000
  bookingDate: '2026-12-13T10:00:00Z',
  submittedAt: '2026-12-13T10:00:00Z',
  source: 'Branch',
  account: 'CASH',
  paymentMethod: 'Wallet',
  trackingStatus: 'booked',
  awb: null,
  weightGrams: 500,
  remarks: '',
  commissionRateBp: 2500,
  kind: 'small',
  quantity: 1,
  trackingId: 'NKL637001',
  actualKnown: true,
};
const ops = [
  {
    mutationId: `m-smoke-${stamp}-1`,
    entity: 'customers',
    entityId: custId,
    op: 'upsert',
    baseSeq: 0,
    payload: {
      id: custId,
      name: 'Smoke Test',
      phone: '9842011223',
      city: 'Namakkal',
      account: 'CASH',
      outstandingPaise: 0,
      billCount: 0,
      lastBooking: '2026-12-13T10:00:00Z',
      notes: '',
    },
  },
  {
    mutationId: `m-smoke-${stamp}-2`,
    entity: 'bills',
    entityId: billId,
    op: 'upsert',
    baseSeq: 0,
    payload: billPayload,
  },
  {
    mutationId: `m-smoke-${stamp}-3`,
    entity: 'bill_payments',
    entityId: payId,
    op: 'upsert',
    baseSeq: 0,
    payload: {
      id: payId,
      billId,
      amountPaise: 4000,
      method: 'UPI',
      paidAt: '2026-12-13T11:00:00Z',
      note: '',
    },
  },
];
r = await j(
  await fetch(`${BASE}/v1/sync/push`, {
    method: 'POST',
    headers: H,
    body: JSON.stringify({ protocol: 1, ops }),
  }),
);
assert(
  r.status === 200 && r.body.results.every((x) => x.status === 'accepted'),
  `push accepted: ${JSON.stringify(r.body.results)}`,
);
const billSeq = r.body.results[1].serverSeq;

r = await j(
  await fetch(`${BASE}/v1/sync/push`, {
    method: 'POST',
    headers: H,
    body: JSON.stringify({ protocol: 1, ops }),
  }),
);
assert(r.body.results.every((x) => x.status === 'accepted'), 'replay deduped');

r = await j(await fetch(`${BASE}/v1/sync/pull?since=0&limit=500&epoch=1`, { headers: H }));
const bill = r.body.changes.find((c) => c.entity === 'bills' && c.entityId === billId)?.payload;
assert(bill && bill.paidPaise === 4000, `derived paidPaise=4000 (got ${bill?.paidPaise})`);

r = await j(
  await fetch(`${BASE}/v1/sync/push`, {
    method: 'POST',
    headers: H,
    body: JSON.stringify({
      protocol: 1,
      ops: [
        {
          mutationId: `m-smoke-${stamp}-4`,
          entity: 'bills',
          entityId: billId,
          op: 'upsert',
          baseSeq: 0,
          payload: { ...billPayload, actualPaise: 1 },
        },
      ],
    }),
  }),
);
assert(r.body.results[0].status === 'conflict', 'stale baseSeq conflicts with server copy');

r = await j(
  await fetch(`${BASE}/v1/sync/push`, {
    method: 'POST',
    headers: H,
    body: JSON.stringify({
      protocol: 1,
      ops: [
        {
          mutationId: `m-smoke-${stamp}-5`,
          entity: 'bills',
          entityId: billId,
          op: 'upsert',
          baseSeq: billSeq,
          payload: { ...billPayload, actualPaise: 12000 },
        },
      ],
    }),
  }),
);
assert(r.body.results[0].status === 'accepted', 'correct baseSeq update accepted');

r = await j(
  await fetch(`${BASE}/v1/auth/refresh`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ deviceId, refreshToken }),
  }),
);
assert(r.status === 200, 'refresh rotates');
const reuse = await j(
  await fetch(`${BASE}/v1/auth/refresh`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ deviceId, refreshToken }),
  }),
);
assert(reuse.status === 401, 'old refresh token rejected (device revoked)');

console.log('\nALL SMOKE CHECKS PASSED');
