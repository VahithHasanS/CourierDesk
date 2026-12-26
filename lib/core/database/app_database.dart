import 'dart:convert';

import 'package:drift/drift.dart';

import '../demo/models.dart';
import '../documents/backup_codec.dart';

part 'app_database.g.dart';

// ---------------------------------------------------------------------------
// Tables. Money is integer paise and weight is integer grams — never floats.
// Enum values are stored as their stable Dart names.
// ---------------------------------------------------------------------------

@DataClassName('BillRow')
class BillsTable extends Table {
  TextColumn get id => text()();
  TextColumn get billNo => text()();
  TextColumn get customerId => text()();
  TextColumn get fromName => text()();
  TextColumn get fromCity => text()();
  TextColumn get fromPhone => text()();
  TextColumn get toName => text()();
  TextColumn get toCity => text()();
  TextColumn get toPhone => text()();
  IntColumn get actualPaise => integer()();
  IntColumn get paidPaise => integer()();
  TextColumn get source => text()();
  TextColumn get account => text()();
  TextColumn get paymentMethod => text()();
  TextColumn get trackingStatus => text()();
  TextColumn get awb => text().nullable()();
  IntColumn get weightGrams => integer().nullable()();
  TextColumn get remarks => text()();
  IntColumn get commissionRateBp => integer().nullable()();
  TextColumn get kind => text().withDefault(const Constant('small'))();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  TextColumn get trackingId => text().nullable()();
  BoolColumn get actualKnown => boolean().withDefault(const Constant(true))();
  // Cloud sync (schema v4): server change sequence, tombstone, local edit.
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  DateTimeColumn get bookingDate => dateTime()();
  DateTimeColumn get submittedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Documents completed inside a bulk bill (schema v3). Only completed
/// documents have rows, so bulk quantities stay lightweight.
@DataClassName('BulkDocumentRow')
class BulkDocumentsTable extends Table {
  TextColumn get id => text()();
  TextColumn get billId => text()();
  TextColumn get toName => text()();
  TextColumn get toCity => text()();
  TextColumn get toPhone => text()();
  TextColumn get toPincode => text()();
  TextColumn get toAddress => text()();
  TextColumn get trackingId => text().nullable()();
  TextColumn get status => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('BillPaymentRow')
class BillPaymentsTable extends Table {
  TextColumn get id => text()();
  TextColumn get billId => text()();
  IntColumn get amountPaise => integer()();
  TextColumn get method => text()();
  DateTimeColumn get paidAt => dateTime()();
  TextColumn get note => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CustomerRow')
class CustomersTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text()();
  TextColumn get city => text()();
  TextColumn get account => text()();
  IntColumn get outstandingPaise => integer()();
  IntColumn get billCount => integer()();
  DateTimeColumn get lastBooking => dateTime()();
  TextColumn get notes => text()();
  // Cloud sync (schema v4): server change sequence, tombstone, local edit.
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ExpenseRow')
class ExpensesTable extends Table {
  TextColumn get id => text()();
  TextColumn get category => text()();
  IntColumn get amountPaise => integer()();
  DateTimeColumn get spentAt => dateTime()();
  TextColumn get method => text()();
  TextColumn get note => text()();
  // Cloud sync (schema v4): server change sequence, tombstone, local edit.
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ComplaintRow')
class ComplaintsTable extends Table {
  TextColumn get id => text()();
  TextColumn get customerName => text()();
  TextColumn get category => text()();
  TextColumn get description => text()();
  TextColumn get priority => text()();
  TextColumn get status => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get billNo => text().nullable()();
  TextColumn get trackingId => text().nullable()();
  DateTimeColumn get followUpAt => dateTime().nullable()();
  // Cloud sync (schema v4): server change sequence, tombstone, local edit.
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Pending outbound sync operations (schema v4). Written in the same
/// transaction as the entity change they describe, so offline work is
/// never lost; drained by the sync engine when online.
@DataClassName('SyncOutboxRow')
class SyncOutboxTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get mutationId => text().unique()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  TextColumn get op => text()();
  IntColumn get baseSeq => integer().withDefault(const Constant(0))();
  TextColumn get payloadJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
}

/// Single-row sync cursors/state (schema v4). Row id is always 1.
@DataClassName('SyncMetaRow')
class SyncMetaTable extends Table {
  IntColumn get id => integer()();
  TextColumn get deviceId => text().nullable()();
  TextColumn get accountId => text().nullable()();
  TextColumn get email => text().nullable()();
  IntColumn get lastSeq => integer().withDefault(const Constant(0))();
  IntColumn get epoch => integer().withDefault(const Constant(1))();
  DateTimeColumn get lastSyncAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Push conflicts awaiting the user's Keep mine / Use server choice.
@DataClassName('SyncConflictRow')
class SyncConflictsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get mutationId => text()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  TextColumn get localPayloadJson => text()();
  TextColumn get serverPayloadJson => text().nullable()();
  IntColumn get serverVersion => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Sync activity history (schema v5) powering the analysis view:
/// one row per notable sync outcome, newest first when read.
@DataClassName('SyncEventRow')
class SyncEventsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime()();
  TextColumn get kind => text()();
  TextColumn get summary => text()();
  IntColumn get pushed => integer().withDefault(const Constant(0))();
  IntColumn get pulled => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  BoolColumn get ok => boolean().withDefault(const Constant(true))();
}

/// Append-only bill activity history (schema v6). Rows are immutable and
/// sync like payments; they survive bill deletion (audit retention).
@DataClassName('BillActivityRow')
class BillActivityTable extends Table {
  TextColumn get id => text()();
  TextColumn get billId => text()();
  TextColumn get kind => text()();
  TextColumn get summary => text()();
  TextColumn get detailJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get actor => text().withDefault(const Constant('This device'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Saved remittance statements (schema v7): immutable period snapshots of
/// gross / commission / payable sent to the courier company.
@DataClassName('RemittanceRow')
class RemittancesTable extends Table {
  TextColumn get id => text()();
  DateTimeColumn get periodStart => dateTime()();
  DateTimeColumn get periodEnd => dateTime()();
  IntColumn get grossPaise => integer()();
  IntColumn get commissionPaise => integer()();
  IntColumn get payablePaise => integer()();
  IntColumn get billCount => integer()();
  IntColumn get bookingCount => integer()();
  IntColumn get excludedPendingCount =>
      integer().withDefault(const Constant(0))();
  TextColumn get note => text()();
  DateTimeColumn get createdAt => dateTime()();
  // Cloud sync (schema v4 pattern).
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Saved customer invoices (schema v7): auto-numbered statements with
/// frozen line snapshots (JSON) so issued documents never change.
@DataClassName('InvoiceRow')
class InvoicesTable extends Table {
  TextColumn get id => text()();
  TextColumn get number => text()();
  TextColumn get customerId => text()();
  TextColumn get customerName => text()();
  TextColumn get customerPhone => text()();
  DateTimeColumn get fromDate => dateTime()();
  DateTimeColumn get toDate => dateTime()();
  IntColumn get subtotalPaise => integer()();
  IntColumn get billCount => integer()();
  IntColumn get excludedPendingCount =>
      integer().withDefault(const Constant(0))();
  TextColumn get linesJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  // Cloud sync (schema v4 pattern).
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// Database
// ---------------------------------------------------------------------------

@DriftDatabase(
  tables: [
    BillsTable,
    BillPaymentsTable,
    BulkDocumentsTable,
    CustomersTable,
    ExpensesTable,
    ComplaintsTable,
    SyncOutboxTable,
    SyncMetaTable,
    SyncConflictsTable,
    SyncEventsTable,
    BillActivityTable,
    RemittancesTable,
    InvoicesTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // v2 (ADR-004/ADR-014): auditable payments ledger + per-bill
        // commission snapshot. Existing paid totals become one opening
        // payment row per bill; missing snapshots take the confirmed 25%.
        await m.addColumn(billsTable, billsTable.commissionRateBp);
        await m.createTable(billPaymentsTable);
        await customStatement(
          'UPDATE bills_table SET commission_rate_bp = 2500 '
          'WHERE commission_rate_bp IS NULL',
        );
        await customStatement(
          "INSERT INTO bill_payments_table "
          "(id, bill_id, amount_paise, method, paid_at, note) "
          "SELECT 'p-backfill-' || id, id, paid_paise, payment_method, "
          "submitted_at, 'Opening balance (migrated)' "
          "FROM bills_table WHERE paid_paise > 0",
        );
      }
      if (from < 3) {
        // v3 (ADR-017/ADR-018): small/bulk bill kinds, tracking IDs, bulk
        // document completion, and the "amount pending" flag for CREDIT
        // bills. Every existing bill is a small bill with a known amount.
        await m.addColumn(billsTable, billsTable.kind);
        await m.addColumn(billsTable, billsTable.quantity);
        await m.addColumn(billsTable, billsTable.trackingId);
        await m.addColumn(billsTable, billsTable.actualKnown);
        await m.createTable(bulkDocumentsTable);
        await customStatement(
          "UPDATE bills_table SET kind = 'small', quantity = 1, "
          "actual_known = 1 WHERE kind IS NULL OR quantity IS NULL "
          "OR actual_known IS NULL",
        );
      }
      if (from < 4) {
        // v4 (cloud sync): outbox + sync meta/conflicts, tombstones and
        // per-row server versions on every synced table. Existing rows
        // start at version 0 (never synced) with no tombstone.
        // Columns are added defensively: tables created by an earlier
        // migration step in this same upgrade use the *current* table
        // definition, so they may already carry some v4 columns.
        Future<void> addCol(String table, String name, String def) async {
          final rows = await customSelect('PRAGMA table_info($table)').get();
          if (rows.isEmpty) return; // table absent in partial/legacy DBs
          final names = rows.map((r) => r.read<String>('name')).toSet();
          if (!names.contains(name)) {
            await customStatement('ALTER TABLE $table ADD COLUMN $def');
          }
        }

        const v = 'INTEGER NOT NULL DEFAULT 0';
        const ts = 'INTEGER';
        for (final table in [
          'bills_table',
          'customers_table',
          'expenses_table',
          'complaints_table',
        ]) {
          await addCol(table, 'sync_version', 'sync_version $v');
          await addCol(table, 'deleted_at', 'deleted_at $ts');
          await addCol(table, 'updated_at', 'updated_at $ts');
        }
        await addCol('bulk_documents_table', 'sync_version', 'sync_version $v');
        await addCol('bulk_documents_table', 'deleted_at', 'deleted_at $ts');
        await m.createTable(syncOutboxTable);
        await m.createTable(syncMetaTable);
        await m.createTable(syncConflictsTable);
      }
      if (from < 5) {
        // v5 (sync analysis): append-only sync activity history.
        await m.createTable(syncEventsTable);
      }
      if (from < 6) {
        // v6 (bill activity): per-bill audit timeline, synced like payments.
        await m.createTable(billActivityTable);
      }
      if (from < 7) {
        // v7 (remittances + invoices): stored statements with frozen
        // snapshots. Existing data is untouched; both tables start empty.
        await m.createTable(remittancesTable);
        await m.createTable(invoicesTable);
      }
      if (from < 8) {
        // v8 (complaint tracking): complaints gain the small-bill
        // Tracking ID so a complaint can name the tracked parcel.
        // Guarded like v4: legacy partial DBs may lack the table.
        final info = await customSelect('PRAGMA table_info(complaints_table)')
            .get();
        if (info.isNotEmpty) {
          await m.addColumn(complaintsTable, complaintsTable.trackingId);
        }
      }
    },
    // Future schema bumps: add onUpgrade steps here and increment
    // schemaVersion. Never edit an already-released migration.
  );

  // -- Bills ---------------------------------------------------------------

  Future<List<Bill>> loadBills() async {
    final rows = await select(billsTable).get();
    return rows.map(_billFromRow).toList();
  }

  Future<void> upsertBill(Bill bill) =>
      into(billsTable).insertOnConflictUpdate(_billToCompanion(bill));

  Future<void> deleteAllBills() async {
    await transaction(() async {
      await delete(billPaymentsTable).go();
      await delete(bulkDocumentsTable).go();
      await delete(billsTable).go();
    });
  }

  Future<void> replaceAllBills(List<Bill> bills) async {
    await transaction(() async {
      await delete(billsTable).go();
      if (bills.isNotEmpty) {
        await batch(
          (b) => b.insertAll(billsTable, bills.map(_billToCompanion).toList()),
        );
      }
    });
  }

  // -- Payments ledger -----------------------------------------------------

  Future<List<BillPayment>> loadPayments() async {
    final rows = await select(billPaymentsTable).get();
    return rows.map(_paymentFromRow).toList();
  }

  Future<void> upsertPayment(BillPayment payment) =>
      into(billPaymentsTable)
          .insertOnConflictUpdate(_paymentToCompanion(payment));

  Future<void> deleteAllPayments() => delete(billPaymentsTable).go();

  /// Replaces the whole ledger (backup restore). Bills are replaced
  /// separately; payments are then re-pointed at the restored bills.
  Future<void> replaceAllPayments(List<BillPayment> payments) async {
    await transaction(() async {
      await delete(billPaymentsTable).go();
      if (payments.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            billPaymentsTable,
            payments.map(_paymentToCompanion).toList(),
          ),
        );
      }
    });
  }

  // -- Bulk documents ------------------------------------------------------

  Future<List<BulkDocument>> loadBulkDocuments() async {
    final rows = await select(bulkDocumentsTable).get();
    return rows.map(_bulkDocumentFromRow).toList();
  }

  Future<void> upsertBulkDocument(BulkDocument document) =>
      into(bulkDocumentsTable)
          .insertOnConflictUpdate(_bulkDocumentToCompanion(document));

  Future<void> deleteBulkDocument(String id) =>
      (delete(bulkDocumentsTable)..where((t) => t.id.equals(id))).go();

  Future<void> deleteAllBulkDocuments() => delete(bulkDocumentsTable).go();

  Future<void> replaceAllBulkDocuments(List<BulkDocument> documents) async {
    await transaction(() async {
      await delete(bulkDocumentsTable).go();
      if (documents.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            bulkDocumentsTable,
            documents.map(_bulkDocumentToCompanion).toList(),
          ),
        );
      }
    });
  }

  // -- Customers -----------------------------------------------------------

  Future<List<Customer>> loadCustomers() async {
    final rows = await select(customersTable).get();
    return rows.map(_customerFromRow).toList();
  }

  Future<void> upsertCustomer(Customer customer) =>
      into(customersTable)
          .insertOnConflictUpdate(_customerToCompanion(customer));

  Future<int> deleteCustomer(String id) =>
      (delete(customersTable)..where((t) => t.id.equals(id))).go();

  Future<void> deleteAllCustomers() => delete(customersTable).go();

  Future<void> replaceAllCustomers(List<Customer> customers) async {
    await transaction(() async {
      await delete(customersTable).go();
      if (customers.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            customersTable,
            customers.map(_customerToCompanion).toList(),
          ),
        );
      }
    });
  }

  // -- Expenses ------------------------------------------------------------

  Future<List<Expense>> loadExpenses() async {
    final rows = await select(expensesTable).get();
    return rows.map(_expenseFromRow).toList();
  }

  Future<void> upsertExpense(Expense expense) =>
      into(expensesTable).insertOnConflictUpdate(_expenseToCompanion(expense));

  Future<void> deleteAllExpenses() => delete(expensesTable).go();

  Future<void> replaceAllExpenses(List<Expense> expenses) async {
    await transaction(() async {
      await delete(expensesTable).go();
      if (expenses.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            expensesTable,
            expenses.map(_expenseToCompanion).toList(),
          ),
        );
      }
    });
  }

  // -- Complaints ----------------------------------------------------------

  Future<List<Complaint>> loadComplaints() async {
    final rows = await select(complaintsTable).get();
    return rows.map(_complaintFromRow).toList();
  }

  Future<void> upsertComplaint(Complaint complaint) =>
      into(complaintsTable)
          .insertOnConflictUpdate(_complaintToCompanion(complaint));

  Future<void> deleteAllComplaints() => delete(complaintsTable).go();

  Future<void> replaceAllComplaints(List<Complaint> complaints) async {
    await transaction(() async {
      await delete(complaintsTable).go();
      if (complaints.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            complaintsTable,
            complaints.map(_complaintToCompanion).toList(),
          ),
        );
      }
    });
  }

  // -- Remittances & invoices (schema v7) ----------------------------------

  Future<List<Remittance>> loadRemittances() async {
    final rows = await select(remittancesTable).get();
    return rows.map(_remittanceFromRow).toList();
  }

  Future<void> upsertRemittance(Remittance remittance) =>
      into(remittancesTable)
          .insertOnConflictUpdate(_remittanceToCompanion(remittance));

  Future<void> deleteRemittance(String id) =>
      (delete(remittancesTable)..where((t) => t.id.equals(id))).go();

  Future<void> deleteAllRemittances() => delete(remittancesTable).go();

  Future<void> replaceAllRemittances(List<Remittance> remittances) async {
    await transaction(() async {
      await delete(remittancesTable).go();
      if (remittances.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            remittancesTable,
            remittances.map(_remittanceToCompanion).toList(),
          ),
        );
      }
    });
  }

  Future<List<Invoice>> loadInvoices() async {
    final rows = await select(invoicesTable).get();
    return rows.map(_invoiceFromRow).toList();
  }

  Future<void> upsertInvoice(Invoice invoice) =>
      into(invoicesTable).insertOnConflictUpdate(_invoiceToCompanion(invoice));

  Future<void> deleteInvoice(String id) =>
      (delete(invoicesTable)..where((t) => t.id.equals(id))).go();

  Future<void> deleteAllInvoices() => delete(invoicesTable).go();

  Future<void> replaceAllInvoices(List<Invoice> invoices) async {
    await transaction(() async {
      await delete(invoicesTable).go();
      if (invoices.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            invoicesTable,
            invoices.map(_invoiceToCompanion).toList(),
          ),
        );
      }
    });
  }

  RemittancesTableCompanion _remittanceToCompanion(Remittance r) =>
      RemittancesTableCompanion.insert(
        id: r.id,
        periodStart: r.periodStart,
        periodEnd: r.periodEnd,
        grossPaise: r.grossPaise,
        commissionPaise: r.commissionPaise,
        payablePaise: r.payablePaise,
        billCount: r.billCount,
        bookingCount: r.bookingCount,
        excludedPendingCount: Value(r.excludedPendingCount),
        note: r.note,
        createdAt: r.createdAt,
        syncVersion: Value(r.syncVersion),
        deletedAt: Value(r.deletedAt),
        updatedAt: Value(r.updatedAt),
      );

  Remittance _remittanceFromRow(RemittanceRow r) => Remittance(
    id: r.id,
    periodStart: r.periodStart,
    periodEnd: r.periodEnd,
    grossPaise: r.grossPaise,
    commissionPaise: r.commissionPaise,
    payablePaise: r.payablePaise,
    billCount: r.billCount,
    bookingCount: r.bookingCount,
    excludedPendingCount: r.excludedPendingCount,
    note: r.note,
    createdAt: r.createdAt,
    syncVersion: r.syncVersion,
    deletedAt: r.deletedAt,
    updatedAt: r.updatedAt,
  );

  InvoicesTableCompanion _invoiceToCompanion(Invoice i) =>
      InvoicesTableCompanion.insert(
        id: i.id,
        number: i.number,
        customerId: i.customerId,
        customerName: i.customerName,
        customerPhone: i.customerPhone,
        fromDate: i.fromDate,
        toDate: i.toDate,
        subtotalPaise: i.subtotalPaise,
        billCount: i.billCount,
        excludedPendingCount: Value(i.excludedPendingCount),
        linesJson: jsonEncode(
          i.lines.map(BackupCodec.invoiceLineToJson).toList(),
        ),
        createdAt: i.createdAt,
        syncVersion: Value(i.syncVersion),
        deletedAt: Value(i.deletedAt),
        updatedAt: Value(i.updatedAt),
      );

  Invoice _invoiceFromRow(InvoiceRow r) {
    final decoded = jsonDecode(r.linesJson) as List<dynamic>;
    return Invoice(
      id: r.id,
      number: r.number,
      customerId: r.customerId,
      customerName: r.customerName,
      customerPhone: r.customerPhone,
      fromDate: r.fromDate,
      toDate: r.toDate,
      subtotalPaise: r.subtotalPaise,
      billCount: r.billCount,
      excludedPendingCount: r.excludedPendingCount,
      lines: decoded
          .map(
            (entry) =>
                BackupCodec.invoiceLineFromJson(entry as Map<String, dynamic>),
          )
          .toList(),
      createdAt: r.createdAt,
      syncVersion: r.syncVersion,
      deletedAt: r.deletedAt,
      updatedAt: r.updatedAt,
    );
  }

  /// Wipes every table. Used by Settings → Reset all data.
  Future<void> deleteAllData() async {
    await transaction(() async {
      await delete(invoicesTable).go();
      await delete(remittancesTable).go();
      await delete(billPaymentsTable).go();
      await delete(bulkDocumentsTable).go();
      await delete(billsTable).go();
      await delete(customersTable).go();
      await delete(expensesTable).go();
      await delete(complaintsTable).go();
    });
  }

  // -- Mapping: model <-> row ----------------------------------------------

  BillsTableCompanion _billToCompanion(Bill b) => BillsTableCompanion.insert(
    id: b.id,
    billNo: b.billNo,
    customerId: b.customerId,
    fromName: b.fromName,
    fromCity: b.fromCity,
    fromPhone: b.fromPhone,
    toName: b.toName,
    toCity: b.toCity,
    toPhone: b.toPhone,
    actualPaise: b.actualPaise,
    paidPaise: b.paidPaise,
    source: b.source,
    account: b.account,
    paymentMethod: b.paymentMethod,
    trackingStatus: b.trackingStatus.name,
    awb: Value(b.awb),
    weightGrams: Value(b.weightGrams),
    remarks: b.remarks,
    commissionRateBp: Value(b.commissionRateBp),
    kind: Value(b.kind.name),
    quantity: Value(b.quantity),
    trackingId: Value(b.trackingId),
    actualKnown: Value(b.actualKnown),
    bookingDate: b.bookingDate,
    submittedAt: b.submittedAt,
    syncVersion: Value(b.syncVersion),
    deletedAt: Value(b.deletedAt),
    updatedAt: Value(b.updatedAt),
  );

  Bill _billFromRow(BillRow r) => Bill(
    id: r.id,
    billNo: r.billNo,
    customerId: r.customerId,
    fromName: r.fromName,
    fromCity: r.fromCity,
    fromPhone: r.fromPhone,
    toName: r.toName,
    toCity: r.toCity,
    toPhone: r.toPhone,
    actualPaise: r.actualPaise,
    paidPaise: r.paidPaise,
    bookingDate: r.bookingDate,
    submittedAt: r.submittedAt,
    source: r.source,
    account: r.account,
    paymentMethod: r.paymentMethod,
    trackingStatus: ShipmentStatus.values.firstWhere(
      (s) => s.name == r.trackingStatus,
      orElse: () => ShipmentStatus.booked,
    ),
    awb: r.awb,
    weightGrams: r.weightGrams,
    remarks: r.remarks,
    commissionRateBp: r.commissionRateBp,
    kind: BillKind.values.firstWhere(
      (k) => k.name == r.kind,
      orElse: () => BillKind.small,
    ),
    quantity: r.quantity,
    trackingId: r.trackingId,
    actualKnown: r.actualKnown,
    syncVersion: r.syncVersion,
    deletedAt: r.deletedAt,
    updatedAt: r.updatedAt,
  );

  BulkDocumentsTableCompanion _bulkDocumentToCompanion(BulkDocument d) =>
      BulkDocumentsTableCompanion.insert(
        id: d.id,
        billId: d.billId,
        toName: d.toName,
        toCity: d.toCity,
        toPhone: d.toPhone,
        toPincode: d.toPincode,
        toAddress: d.toAddress,
        trackingId: Value(d.trackingId),
        status: d.status.name,
        createdAt: d.createdAt,
        updatedAt: d.updatedAt,
        syncVersion: Value(d.syncVersion),
        deletedAt: Value(d.deletedAt),
      );

  BulkDocument _bulkDocumentFromRow(BulkDocumentRow r) => BulkDocument(
    id: r.id,
    billId: r.billId,
    toName: r.toName,
    toCity: r.toCity,
    toPhone: r.toPhone,
    toPincode: r.toPincode,
    toAddress: r.toAddress,
    trackingId: r.trackingId,
    status: ShipmentStatus.values.firstWhere(
      (s) => s.name == r.status,
      orElse: () => ShipmentStatus.booked,
    ),
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
    syncVersion: r.syncVersion,
    deletedAt: r.deletedAt,
  );

  BillPaymentsTableCompanion _paymentToCompanion(BillPayment p) =>
      BillPaymentsTableCompanion.insert(
        id: p.id,
        billId: p.billId,
        amountPaise: p.amountPaise,
        method: p.method,
        paidAt: p.paidAt,
        note: p.note,
      );

  BillPayment _paymentFromRow(BillPaymentRow r) => BillPayment(
    id: r.id,
    billId: r.billId,
    amountPaise: r.amountPaise,
    method: r.method,
    paidAt: r.paidAt,
    note: r.note,
  );

  CustomersTableCompanion _customerToCompanion(Customer c) =>
      CustomersTableCompanion.insert(
        id: c.id,
        name: c.name,
        phone: c.phone,
        city: c.city,
        account: c.account,
        outstandingPaise: c.outstandingPaise,
        billCount: c.billCount,
        lastBooking: c.lastBooking,
        notes: c.notes,
        syncVersion: Value(c.syncVersion),
        deletedAt: Value(c.deletedAt),
        updatedAt: Value(c.updatedAt),
      );

  Customer _customerFromRow(CustomerRow r) => Customer(
    id: r.id,
    name: r.name,
    phone: r.phone,
    city: r.city,
    account: r.account,
    outstandingPaise: r.outstandingPaise,
    billCount: r.billCount,
    lastBooking: r.lastBooking,
    notes: r.notes,
    syncVersion: r.syncVersion,
    deletedAt: r.deletedAt,
    updatedAt: r.updatedAt,
  );

  ExpensesTableCompanion _expenseToCompanion(Expense e) =>
      ExpensesTableCompanion.insert(
        id: e.id,
        category: e.category.name,
        amountPaise: e.amountPaise,
        spentAt: e.spentAt,
        method: e.method,
        note: e.note,
        syncVersion: Value(e.syncVersion),
        deletedAt: Value(e.deletedAt),
        updatedAt: Value(e.updatedAt),
      );

  Expense _expenseFromRow(ExpenseRow r) => Expense(
    id: r.id,
    category: ExpenseCategory.values.firstWhere(
      (c) => c.name == r.category,
      orElse: () => ExpenseCategory.other,
    ),
    amountPaise: r.amountPaise,
    spentAt: r.spentAt,
    method: r.method,
    note: r.note,
    syncVersion: r.syncVersion,
    deletedAt: r.deletedAt,
    updatedAt: r.updatedAt,
  );

  ComplaintsTableCompanion _complaintToCompanion(Complaint c) =>
      ComplaintsTableCompanion.insert(
        id: c.id,
        customerName: c.customerName,
        category: c.category,
        description: c.description,
        priority: c.priority.name,
        status: c.status.name,
        createdAt: c.createdAt,
        billNo: Value(c.billNo),
        trackingId: Value(c.trackingId),
        followUpAt: Value(c.followUpAt),
        syncVersion: Value(c.syncVersion),
        deletedAt: Value(c.deletedAt),
        updatedAt: Value(c.updatedAt),
      );

  Complaint _complaintFromRow(ComplaintRow r) => Complaint(
    id: r.id,
    customerName: r.customerName,
    category: r.category,
    description: r.description,
    priority: ComplaintPriority.values.firstWhere(
      (p) => p.name == r.priority,
      orElse: () => ComplaintPriority.medium,
    ),
    status: ComplaintStatus.values.firstWhere(
      (s) => s.name == r.status,
      orElse: () => ComplaintStatus.open,
    ),
    createdAt: r.createdAt,
    billNo: r.billNo,
    trackingId: r.trackingId,
    followUpAt: r.followUpAt,
    syncVersion: r.syncVersion,
    deletedAt: r.deletedAt,
    updatedAt: r.updatedAt,
  );

  // -- Cloud sync (schema v4) ------------------------------------------------

  Future<List<SyncOutboxRow>> loadOutbox({int limit = 200}) {
    return (select(syncOutboxTable)
          ..orderBy([(t) => OrderingTerm.asc(t.id)])
          ..limit(limit))
        .get();
  }

  Future<int> countOutbox() async {
    final rows = await select(syncOutboxTable).get();
    return rows.length;
  }

  Future<void> enqueueOutbox({
    required String mutationId,
    required String entity,
    required String entityId,
    required String op,
    required int baseSeq,
    String? payloadJson,
  }) {
    return into(syncOutboxTable).insert(
      SyncOutboxTableCompanion.insert(
        mutationId: mutationId,
        entity: entity,
        entityId: entityId,
        op: op,
        baseSeq: Value(baseSeq),
        payloadJson: Value(payloadJson),
        createdAt: DateTime.now(),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> deleteOutboxByMutationId(String mutationId) {
    return (delete(
      syncOutboxTable,
    )..where((t) => t.mutationId.equals(mutationId))).go();
  }

  Future<void> touchOutbox(String mutationId, String error) async {
    final row = await (select(
      syncOutboxTable,
    )..where((t) => t.mutationId.equals(mutationId))).getSingleOrNull();
    if (row == null) return;
    await (update(syncOutboxTable)..where((t) => t.id.equals(row.id))).write(
      SyncOutboxTableCompanion(
        attempts: Value(row.attempts + 1),
        lastError: Value(error),
      ),
    );
  }

  Future<SyncMetaRow> loadSyncMeta() async {
    final existing = await (select(
      syncMetaTable,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    if (existing != null) return existing;
    const fallback = SyncMetaRow(
      id: 1,
      deviceId: null,
      accountId: null,
      email: null,
      lastSeq: 0,
      epoch: 1,
      lastSyncAt: null,
      lastError: null,
    );
    await into(syncMetaTable).insert(
      SyncMetaTableCompanion.insert(id: const Value(1)),
      mode: InsertMode.insertOrIgnore,
    );
    return (await (select(
          syncMetaTable,
        )..where((t) => t.id.equals(1))).getSingleOrNull()) ??
        fallback;
  }

  /// Partial updates merge onto the stored row so callers can set single
  /// fields (e.g. lastSeq) without resetting the rest to defaults.
  Future<void> saveSyncMeta(SyncMetaTableCompanion meta) async {
    final existing = await loadSyncMeta();
    await into(syncMetaTable).insertOnConflictUpdate(
      existing
          .toCompanion(true)
          .copyWith(
            id: const Value(1),
            deviceId: meta.deviceId,
            accountId: meta.accountId,
            email: meta.email,
            lastSeq: meta.lastSeq,
            epoch: meta.epoch,
            lastSyncAt: meta.lastSyncAt,
            lastError: meta.lastError,
          ),
    );
  }

  Future<List<SyncConflictRow>> loadConflicts() {
    return (select(
      syncConflictsTable,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
  }

  Future<void> insertConflict({
    required String mutationId,
    required String entity,
    required String entityId,
    required String localPayloadJson,
    String? serverPayloadJson,
    required int serverVersion,
  }) {
    return into(syncConflictsTable).insert(
      SyncConflictsTableCompanion.insert(
        mutationId: mutationId,
        entity: entity,
        entityId: entityId,
        localPayloadJson: localPayloadJson,
        serverPayloadJson: Value(serverPayloadJson),
        serverVersion: Value(serverVersion),
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> deleteConflict(int id) {
    return (delete(syncConflictsTable)..where((t) => t.id.equals(id))).go();
  }

  /// Records the server sequence for an entity without touching user data.
  Future<void> setSyncVersion(String entity, String entityId, int seq) async {
    switch (entity) {
      case 'bills':
        await (update(billsTable)..where((t) => t.id.equals(entityId))).write(
          BillsTableCompanion(syncVersion: Value(seq)),
        );
      case 'bulk_documents':
        await (update(bulkDocumentsTable)..where((t) => t.id.equals(entityId)))
            .write(BulkDocumentsTableCompanion(syncVersion: Value(seq)));
      case 'customers':
        await (update(customersTable)..where((t) => t.id.equals(entityId)))
            .write(CustomersTableCompanion(syncVersion: Value(seq)));
      case 'expenses':
        await (update(expensesTable)..where((t) => t.id.equals(entityId)))
            .write(ExpensesTableCompanion(syncVersion: Value(seq)));
      case 'complaints':
        await (update(complaintsTable)..where((t) => t.id.equals(entityId)))
            .write(ComplaintsTableCompanion(syncVersion: Value(seq)));
      case 'remittances':
        await (update(remittancesTable)..where((t) => t.id.equals(entityId)))
            .write(RemittancesTableCompanion(syncVersion: Value(seq)));
      case 'invoices':
        await (update(invoicesTable)..where((t) => t.id.equals(entityId)))
            .write(InvoicesTableCompanion(syncVersion: Value(seq)));
    }
  }

  /// Server sequence currently stamped on an entity, or null when the
  /// entity is unknown locally (or has no version column). Queued uploads
  /// use it to rebase on what the device has already pulled, so a stale
  /// base sequence does not turn every edit into a conflict.
  Future<int?> syncVersionOf(String entity, String entityId) async {
    switch (entity) {
      case 'bills':
        final row = await (select(
          billsTable,
        )..where((t) => t.id.equals(entityId))).getSingleOrNull();
        return row?.syncVersion;
      case 'bulk_documents':
        final row = await (select(
          bulkDocumentsTable,
        )..where((t) => t.id.equals(entityId))).getSingleOrNull();
        return row?.syncVersion;
      case 'customers':
        final row = await (select(
          customersTable,
        )..where((t) => t.id.equals(entityId))).getSingleOrNull();
        return row?.syncVersion;
      case 'expenses':
        final row = await (select(
          expensesTable,
        )..where((t) => t.id.equals(entityId))).getSingleOrNull();
        return row?.syncVersion;
      case 'complaints':
        final row = await (select(
          complaintsTable,
        )..where((t) => t.id.equals(entityId))).getSingleOrNull();
        return row?.syncVersion;
      case 'remittances':
        final row = await (select(
          remittancesTable,
        )..where((t) => t.id.equals(entityId))).getSingleOrNull();
        return row?.syncVersion;
      case 'invoices':
        final row = await (select(
          invoicesTable,
        )..where((t) => t.id.equals(entityId))).getSingleOrNull();
        return row?.syncVersion;
    }
    return null;
  }

  /// Marks every synced row as never-uploaded (account switch): the
  /// initial-upload sweep re-queues them under the new account. Local
  /// data itself is kept.
  Future<void> resetSyncVersions() async {
    await transaction(() async {
      await customStatement('UPDATE bills_table SET sync_version = 0');
      await customStatement('UPDATE bulk_documents_table SET sync_version = 0');
      await customStatement('UPDATE customers_table SET sync_version = 0');
      await customStatement('UPDATE expenses_table SET sync_version = 0');
      await customStatement('UPDATE complaints_table SET sync_version = 0');
      await customStatement('UPDATE remittances_table SET sync_version = 0');
      await customStatement('UPDATE invoices_table SET sync_version = 0');
    });
  }

  Future<void> insertSyncEvent({
    required String kind,
    required String summary,
    int pushed = 0,
    int pulled = 0,
    int durationMs = 0,
    required bool ok,
  }) async {
    await into(syncEventsTable).insert(
      SyncEventsTableCompanion.insert(
        at: DateTime.now(),
        kind: kind,
        summary: summary,
        pushed: Value(pushed),
        pulled: Value(pulled),
        durationMs: Value(durationMs),
        ok: Value(ok),
      ),
    );
    // Keep the newest 100 events.
    await customStatement(
      'DELETE FROM sync_events_table WHERE id NOT IN '
      '(SELECT id FROM sync_events_table ORDER BY id DESC LIMIT 100)',
    );
  }

  Future<List<SyncEventRow>> loadSyncEvents({int limit = 30}) {
    return (select(syncEventsTable)
          ..orderBy([(t) => OrderingTerm.desc(t.id)])
          ..limit(limit))
        .get();
  }

  /// Deletes one bill with its payments and bulk documents (local row
  /// removal for the sync delete op). Activity rows are kept for audit.
  Future<void> deleteBillCascade(String billId) async {
    await transaction(() async {
      await (delete(
        billPaymentsTable,
      )..where((t) => t.billId.equals(billId))).go();
      await (delete(
        bulkDocumentsTable,
      )..where((t) => t.billId.equals(billId))).go();
      await (delete(billsTable)..where((t) => t.id.equals(billId))).go();
    });
  }

  // -- Bill activity (schema v6) ---------------------------------------------

  Future<void> upsertBillActivity(BillActivity activity) =>
      into(billActivityTable).insertOnConflictUpdate(
        BillActivityTableCompanion.insert(
          id: activity.id,
          billId: activity.billId,
          kind: activity.kind,
          summary: activity.summary,
          detailJson: Value(activity.detailJson),
          createdAt: activity.createdAt,
          actor: Value(activity.actor),
        ),
      );

  Future<List<BillActivity>> loadBillActivity(String billId) async {
    final rows =
        await (select(billActivityTable)
              ..where((t) => t.billId.equals(billId))
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .get();
    return rows.map(_activityFromRow).toList();
  }

  Future<List<BillActivity>> loadAllBillActivity() async {
    final rows = await select(billActivityTable).get();
    return rows.map(_activityFromRow).toList();
  }

  Future<void> replaceAllBillActivity(List<BillActivity> activities) async {
    await transaction(() async {
      await delete(billActivityTable).go();
      if (activities.isNotEmpty) {
        await batch(
          (b) => b.insertAll(
            billActivityTable,
            activities.map(_activityToCompanion).toList(),
          ),
        );
      }
    });
  }

  BillActivityTableCompanion _activityToCompanion(BillActivity a) =>
      BillActivityTableCompanion.insert(
        id: a.id,
        billId: a.billId,
        kind: a.kind,
        summary: a.summary,
        detailJson: Value(a.detailJson),
        createdAt: a.createdAt,
        actor: Value(a.actor),
      );

  BillActivity _activityFromRow(BillActivityRow r) => BillActivity(
    id: r.id,
    billId: r.billId,
    kind: r.kind,
    summary: r.summary,
    detailJson: r.detailJson,
    createdAt: r.createdAt,
    actor: r.actor,
  );

  /// Wipes every synced entity locally (sync epoch reset / account switch).
  Future<void> deleteAllSyncedEntities() async {
    await transaction(() async {
      await delete(billPaymentsTable).go();
      await delete(bulkDocumentsTable).go();
      await delete(billsTable).go();
      await delete(customersTable).go();
      await delete(expensesTable).go();
      await delete(complaintsTable).go();
      await delete(syncOutboxTable).go();
      await delete(syncConflictsTable).go();
      await delete(billActivityTable).go();
      await delete(invoicesTable).go();
      await delete(remittancesTable).go();
    });
  }
}
