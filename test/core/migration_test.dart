import 'dart:io';

import 'package:courierdesk/core/database/app_database.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

/// Real v1 -> v2 migration test (ADR-004/ADR-014): builds a v1-shaped
/// database file by hand, inserts real bills, then opens it with the v2
/// AppDatabase and verifies the upgrade backfilled snapshots + ledger rows.
void main() {
  test(
    'v1 bills migrate: commission snapshot + opening payment rows',
    () async {
      final dir = await Directory.systemTemp.createTemp('courierdesk_mig_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/v1.db');

      final raw = sqlite3.sqlite3.open(file.path);
      raw.execute('PRAGMA user_version = 1');
      raw.execute('''
CREATE TABLE bills_table (
  id TEXT NOT NULL PRIMARY KEY,
  bill_no TEXT NOT NULL,
  customer_id TEXT NOT NULL,
  from_name TEXT NOT NULL,
  from_city TEXT NOT NULL,
  from_phone TEXT NOT NULL,
  to_name TEXT NOT NULL,
  to_city TEXT NOT NULL,
  to_phone TEXT NOT NULL,
  actual_paise INTEGER NOT NULL,
  paid_paise INTEGER NOT NULL,
  source TEXT NOT NULL,
  account TEXT NOT NULL,
  payment_method TEXT NOT NULL,
  tracking_status TEXT NOT NULL,
  awb TEXT,
  weight_grams INTEGER,
  remarks TEXT NOT NULL,
  booking_date INTEGER NOT NULL,
  submitted_at INTEGER NOT NULL
)''');
      final stamp = DateTime(2026, 12, 1).millisecondsSinceEpoch ~/ 1000;
      raw.execute(
        "INSERT INTO bills_table VALUES "
        "('b-paid','CD-2612-0001','c1','Sender','Namakkal','9842011223',"
        "'Receiver','Chennai','9842099887',185000,100000,'PC-4','CREDIT',"
        "'UPI','booked','AWB1',2500,'',$stamp,$stamp)",
      );
      raw.execute(
        "INSERT INTO bills_table VALUES "
        "('b-unpaid','CD-2612-0002','c1','Sender','Namakkal','9842011223',"
        "'Receiver','Salem','9842099887',50000,0,'Branch','CASH',"
        "'Wallet','booked',NULL,NULL,'',$stamp,$stamp)",
      );
      raw.close();

      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);

      final bills = await db.loadBills();
      expect(bills, hasLength(2));
      final paid = bills.firstWhere((b) => b.id == 'b-paid');
      // Snapshot backfilled with the owner-confirmed 25%.
      expect(paid.commissionRateBp, 2500);
      expect(paid.paidPaise, 100000);

      final payments = await db.loadPayments();
      // Only the paid bill gets an opening payment row.
      expect(payments, hasLength(1));
      expect(payments.single.billId, 'b-paid');
      expect(payments.single.amountPaise, 100000);
      expect(payments.single.method, 'UPI');
    },
  );

  test(
    'v2 bills migrate: every existing bill becomes a small, priced bill',
    () async {
      final dir = await Directory.systemTemp.createTemp('courierdesk_mig3_');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/v2.db');

      final raw = sqlite3.sqlite3.open(file.path);
      raw.execute('PRAGMA user_version = 2');
      raw.execute('''
CREATE TABLE bills_table (
  id TEXT NOT NULL PRIMARY KEY,
  bill_no TEXT NOT NULL,
  customer_id TEXT NOT NULL,
  from_name TEXT NOT NULL,
  from_city TEXT NOT NULL,
  from_phone TEXT NOT NULL,
  to_name TEXT NOT NULL,
  to_city TEXT NOT NULL,
  to_phone TEXT NOT NULL,
  actual_paise INTEGER NOT NULL,
  paid_paise INTEGER NOT NULL,
  source TEXT NOT NULL,
  account TEXT NOT NULL,
  payment_method TEXT NOT NULL,
  tracking_status TEXT NOT NULL,
  awb TEXT,
  weight_grams INTEGER,
  remarks TEXT NOT NULL,
  booking_date INTEGER NOT NULL,
  submitted_at INTEGER NOT NULL,
  commission_rate_bp INTEGER
)''');
      raw.execute('''
CREATE TABLE bill_payments_table (
  id TEXT NOT NULL PRIMARY KEY,
  bill_id TEXT NOT NULL,
  amount_paise INTEGER NOT NULL,
  method TEXT NOT NULL,
  paid_at INTEGER NOT NULL,
  note TEXT
)''');
      final stamp = DateTime(2026, 12, 1).millisecondsSinceEpoch ~/ 1000;
      raw.execute(
        "INSERT INTO bills_table VALUES "
        "('b-v2','CD-2612-0001','c1','Sender','Namakkal','9842011223',"
        "'Receiver','Chennai','9842099887',185000,100000,'PC-4','CREDIT',"
        "'UPI','booked','AWB1',2500,'',$stamp,$stamp,2500)",
      );
      raw.execute(
        "INSERT INTO bill_payments_table VALUES "
        "('p-v2','b-v2',100000,'UPI',$stamp,'Opening balance')",
      );
      raw.close();

      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);

      final bills = await db.loadBills();
      expect(bills, hasLength(1));
      final bill = bills.single;
      expect(bill.kind, BillKind.small);
      expect(bill.quantity, 1);
      expect(bill.trackingId, isNull);
      expect(bill.actualKnown, isTrue);
      // v2 data is untouched by the v3 step.
      expect(bill.paidPaise, 100000);
      expect(bill.commissionRateBp, 2500);
      expect(await db.loadPayments(), hasLength(1));

      // The new bulk-documents table exists and is writable.
      expect(await db.loadBulkDocuments(), isEmpty);
      await db.upsertBulkDocument(
        BulkDocument(
          id: 'd1',
          billId: 'b-v2',
          toName: 'Consignee',
          toCity: 'Salem',
          status: ShipmentStatus.booked,
          createdAt: DateTime(2026, 12, 2),
          updatedAt: DateTime(2026, 12, 2),
        ),
      );
      expect(await db.loadBulkDocuments(), hasLength(1));
    },
  );

  test('v6 database gains remittance + invoice tables (v7)', () async {
    final dir = await Directory.systemTemp.createTemp('courierdesk_mig7_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/v6.db');

    // A bare v6 file: the v7 step only creates the two new tables.
    final raw = sqlite3.sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = 6');
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);

    expect(await db.loadRemittances(), isEmpty);
    expect(await db.loadInvoices(), isEmpty);

    final remittance = Remittance(
      id: 'r1',
      periodStart: DateTime(2026, 12, 1),
      periodEnd: DateTime(2026, 12, 7),
      grossPaise: 1757400,
      commissionPaise: 439350,
      payablePaise: 1318050,
      billCount: 9,
      bookingCount: 82,
      excludedPendingCount: 1,
      createdAt: DateTime(2026, 12, 14),
    );
    await db.upsertRemittance(remittance);
    expect((await db.loadRemittances()).single.grossPaise, 1757400);

    final invoice = Invoice(
      id: 'i1',
      number: 'INV-2026-0001',
      customerId: 'c1',
      customerName: 'Ravi Kumar',
      fromDate: DateTime(2026, 12, 1),
      toDate: DateTime(2026, 12, 31),
      subtotalPaise: 185000,
      billCount: 1,
      lines: [
        InvoiceLine(
          billId: 'b1',
          billNo: 'CD-1',
          date: DateTime(2026, 12, 10),
          toName: 'Ravi Kumar',
          toCity: 'Chennai',
          actualPaise: 185000,
          paidPaise: 100000,
        ),
      ],
      createdAt: DateTime(2026, 12, 14),
    );
    await db.upsertInvoice(invoice);
    final loaded = (await db.loadInvoices()).single;
    expect(loaded.number, 'INV-2026-0001');
    expect(loaded.lines.single.billNo, 'CD-1');
    expect(loaded.lines.single.paidPaise, 100000);
  });

  test('v7 complaints gain tracking_id (v8)', () async {
    final dir = await Directory.systemTemp.createTemp('courierdesk_mig8_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/v7.db');

    final raw = sqlite3.sqlite3.open(file.path);
    raw.execute('PRAGMA user_version = 7');
    raw.execute('''
CREATE TABLE complaints_table (
  id TEXT NOT NULL PRIMARY KEY,
  customer_name TEXT NOT NULL,
  category TEXT NOT NULL,
  description TEXT NOT NULL,
  priority TEXT NOT NULL,
  status TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  bill_no TEXT,
  follow_up_at INTEGER,
  sync_version INTEGER NOT NULL DEFAULT 0,
  deleted_at INTEGER,
  updated_at INTEGER
)''');
    final stamp = DateTime(2026, 12, 10).millisecondsSinceEpoch ~/ 1000;
    raw.execute(
      "INSERT INTO complaints_table VALUES "
      "('cm1','Ravi','Delay','Late','medium','open',$stamp,"
      "'CD-2612-0001',NULL,0,NULL,NULL)",
    );
    raw.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);

    final loaded = await db.loadComplaints();
    expect(loaded, hasLength(1));
    expect(loaded.single.trackingId, isNull);
    expect(loaded.single.billNo, 'CD-2612-0001');

    final withTracking = loaded.single.copyWith(trackingId: 'NKL637001');
    await db.upsertComplaint(withTracking);
    expect((await db.loadComplaints()).single.trackingId, 'NKL637001');
  });
}
