import 'package:drift/drift.dart';

import '../demo/models.dart';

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
  DateTimeColumn get followUpAt => dateTime().nullable()();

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
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 3;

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

  /// Wipes every table. Used by Settings → Reset all data.
  Future<void> deleteAllData() async {
    await transaction(() async {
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
  );

  ExpensesTableCompanion _expenseToCompanion(Expense e) =>
      ExpensesTableCompanion.insert(
        id: e.id,
        category: e.category.name,
        amountPaise: e.amountPaise,
        spentAt: e.spentAt,
        method: e.method,
        note: e.note,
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
        followUpAt: Value(c.followUpAt),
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
    followUpAt: r.followUpAt,
  );
}
