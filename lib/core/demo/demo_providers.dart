import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../database/app_database.dart';
import '../providers/app_providers.dart';
import '../settings/setup_controller.dart';
import 'insights.dart';
import 'models.dart';

/// In-memory state. Starts empty — no seed/demo records are loaded, so a
/// fresh install shows empty states until the user adds real data. Phase 1
/// swaps these controllers for repository-backed notifiers without changing
/// the widget layer.
class BillsController extends Notifier<List<Bill>> {
  @override
  List<Bill> build() => ref.watch(initialBillsProvider);

  void _save(Future<void> Function(AppDatabase) op) {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    unawaited(() async {
      try {
        await op(db);
      } catch (_) {
        // Best-effort persistence: in-memory state stays authoritative
        // for this session if a write fails.
      }
    }());
  }

  void add(Bill bill) {
    state = [bill, ...state];
    _save((db) => db.upsertBill(bill));
    _ensureOpeningPayment(bill);
  }

  void clearAll() {
    state = const [];
    ref.read(paymentsProvider.notifier).clearAll();
    _save((db) => db.deleteAllBills());
  }

  void replaceAll(List<Bill> bills) {
    state = bills;
    _save((db) => db.replaceAllBills(bills));
    // Restore path: rebuild ledger rows from each bill's paid total.
    // (Backups that carry real payment rows replace these afterwards.)
    ref.read(paymentsProvider.notifier).replaceAll([
      for (final bill in bills)
        if (bill.paidPaise > 0)
          BillPayment(
            id: 'p-opening-${bill.id}',
            billId: bill.id,
            amountPaise: bill.paidPaise,
            method: bill.paymentMethod,
            paidAt: bill.submittedAt,
            note: 'Opening balance',
          ),
    ]);
  }

  /// Guarantees a ledger row exists for a bill's initial paid amount.
  void _ensureOpeningPayment(Bill bill) {
    if (bill.paidPaise <= 0) return;
    final payments = ref.read(paymentsProvider);
    if (payments.any((p) => p.billId == bill.id)) return;
    ref
        .read(paymentsProvider.notifier)
        .add(
          BillPayment(
            id: 'p-opening-${bill.id}',
            billId: bill.id,
            amountPaise: bill.paidPaise,
            method: bill.paymentMethod,
            paidAt: bill.submittedAt,
            note: 'Opening balance',
          ),
        );
  }

  Bill register({
    required String fromName,
    required String fromCity,
    required String fromPhone,
    required String toName,
    required String toCity,
    required String toPhone,
    required int actualPaise,
    required int paidPaise,
    required String source,
    required String account,
    required String paymentMethod,
    String? awb,
    int? weightGrams,
    String remarks = '',
    DateTime? bookingDate,
    BillKind kind = BillKind.small,
    int quantity = 1,
    String? trackingId,
    bool actualKnown = true,
  }) {
    final now = DateTime.now();
    final date = bookingDate ?? now;
    // Only CREDIT bills may be saved before the amount is agreed
    // (requirement: small and bulk alike). CASH always needs a figure.
    final known = account == 'CREDIT' ? actualKnown : true;
    final bill = Bill(
      id: 'b-${now.microsecondsSinceEpoch}',
      billNo: _nextBillNo(date),
      customerId: _customerIdFor(fromName),
      fromName: fromName.trim(),
      fromCity: fromCity.trim().isEmpty ? 'Namakkal' : fromCity.trim(),
      fromPhone: fromPhone.trim(),
      toName: toName.trim(),
      toCity: toCity.trim(),
      toPhone: toPhone.trim(),
      actualPaise: known ? actualPaise : 0,
      paidPaise: paidPaise,
      bookingDate: date,
      submittedAt: now,
      source: source,
      account: account,
      paymentMethod: paymentMethod,
      trackingStatus: ShipmentStatus.booked,
      awb: awb,
      weightGrams: weightGrams,
      remarks: remarks.trim(),
      kind: kind,
      quantity: kind == BillKind.bulk ? (quantity < 1 ? 1 : quantity) : 1,
      trackingId: kind == BillKind.small
          ? (trackingId == null || trackingId.trim().isEmpty
                ? null
                : trackingId.trim())
          : null,
      actualKnown: known,
      // Snapshot the rate in force now (ADR-014); Settings edits later
      // must never rewrite this bill's settlement figures.
      commissionRateBp:
          ref.read(setupControllerProvider).commissionRateBp ?? 2500,
    );
    state = [bill, ...state];
    _save((db) => db.upsertBill(bill));
    _ensureOpeningPayment(bill);
    return bill;
  }

  /// Enters the actual amount for a bill saved while pending (CREDIT bills).
  /// Snapshots the current commission rate if the bill never had one.
  void setAmount(String billId, int actualPaise) {
    if (actualPaise <= 0) return;
    final rate = ref.read(setupControllerProvider).commissionRateBp ?? 2500;
    state = [
      for (final bill in state)
        if (bill.id == billId)
          bill.copyWith(
            actualPaise: actualPaise,
            actualKnown: true,
            commissionRateBp: bill.commissionRateBp ?? rate,
          )
        else
          bill,
    ];
    final updated = state.firstWhereOrNull((bill) => bill.id == billId);
    if (updated != null) _save((db) => db.upsertBill(updated));
  }

  void updateQuantity(String billId, int quantity) {
    if (quantity < 1) return;
    state = [
      for (final bill in state)
        if (bill.id == billId) bill.copyWith(quantity: quantity) else bill,
    ];
    final updated = state.firstWhereOrNull((bill) => bill.id == billId);
    if (updated != null) _save((db) => db.upsertBill(updated));
  }

  void recordPayment(String billId, int amountPaise, String method) {
    if (amountPaise <= 0) return;
    // Ledger first (ADR-004): the bill's paid total is the ledger sum.
    ref
        .read(paymentsProvider.notifier)
        .add(
          BillPayment(
            id: 'p-${DateTime.now().microsecondsSinceEpoch}',
            billId: billId,
            amountPaise: amountPaise,
            method: method,
            paidAt: DateTime.now(),
          ),
        );
    final paidTotal = ref
        .read(paymentsProvider)
        .where((p) => p.billId == billId)
        .fold<int>(0, (sum, p) => sum + p.amountPaise);
    state = [
      for (final bill in state)
        if (bill.id == billId)
          bill.copyWith(paidPaise: paidTotal, paymentMethod: method)
        else
          bill,
    ];
    final updated = state.firstWhereOrNull((bill) => bill.id == billId);
    if (updated != null) _save((db) => db.upsertBill(updated));
  }

  void updateTracking(
    String billId,
    ShipmentStatus status, {
    String? awb,
    String? trackingId,
    bool clearTrackingId = false,
  }) {
    state = [
      for (final bill in state)
        if (bill.id == billId)
          bill.copyWith(
            trackingStatus: status,
            awb: awb ?? bill.awb,
            trackingId: trackingId,
            clearTrackingId: clearTrackingId,
          )
        else
          bill,
    ];
    final updated = state.firstWhereOrNull((bill) => bill.id == billId);
    if (updated != null) _save((db) => db.upsertBill(updated));
  }

  String _nextBillNo(DateTime date) {
    final prefix = 'CD-${DateFormat('yyMM').format(date)}-';
    final highest = state
        .where((bill) => bill.billNo.startsWith(prefix))
        .map((bill) => int.tryParse(bill.billNo.split('-').last) ?? 0)
        .fold<int>(0, (a, b) => a > b ? a : b);
    return '$prefix${(highest + 1).toString().padLeft(4, '0')}';
  }

  String _customerIdFor(String name) {
    final normalised = name.trim().toLowerCase();
    return state
            .where((bill) => bill.fromName.toLowerCase() == normalised)
            .firstOrNull
            ?.customerId ??
        'c-${DateTime.now().microsecondsSinceEpoch}';
  }
}

class CustomersController extends Notifier<List<Customer>> {
  @override
  List<Customer> build() => ref.watch(initialCustomersProvider);

  void _save(Future<void> Function(AppDatabase) op) {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    unawaited(() async {
      try {
        await op(db);
      } catch (_) {
        // Best-effort persistence: in-memory state stays authoritative
        // for this session if a write fails.
      }
    }());
  }

  void clearAll() {
    state = const [];
    _save((db) => db.deleteAllCustomers());
  }

  void replaceAll(List<Customer> customers) {
    state = customers;
    _save((db) => db.replaceAllCustomers(customers));
  }

  Customer add({
    required String name,
    required String phone,
    required String city,
    String account = 'CASH',
    String notes = '',
  }) {
    final customer = Customer(
      id: 'c-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      phone: phone.trim(),
      city: city.trim().isEmpty ? 'Namakkal' : city.trim(),
      account: account == 'CREDIT' ? 'CREDIT' : 'CASH',
      outstandingPaise: 0,
      billCount: 0,
      lastBooking: DateTime.now(),
      notes: notes.trim(),
    );
    state = [customer, ...state];
    _save((db) => db.upsertCustomer(customer));
    return customer;
  }

  void update(Customer customer) {
    state = [
      for (final item in state)
        if (item.id == customer.id) customer else item,
    ];
    _save((db) => db.upsertCustomer(customer));
  }

  void applyBooking({
    required String name,
    required int duePaise,
    DateTime? at,
  }) {
    final normalised = name.trim().toLowerCase();
    final index = state.indexWhere(
      (customer) => customer.name.toLowerCase() == normalised,
    );
    if (index == -1) return;
    final customer = state[index];
    state = [
      for (var i = 0; i < state.length; i++)
        if (i == index)
          customer.copyWith(
            outstandingPaise: customer.outstandingPaise + duePaise,
            billCount: customer.billCount + 1,
            lastBooking: at ?? DateTime.now(),
          )
        else
          state[i],
    ];
    _save((db) => db.upsertCustomer(state[index]));
  }

  void reduceDue(String customerId, int paidPaise) {
    state = [
      for (final customer in state)
        if (customer.id == customerId)
          customer.copyWith(
            outstandingPaise: (customer.outstandingPaise - paidPaise).clamp(
              0,
              1 << 52,
            ),
          )
        else
          customer,
    ];
    final updated = state.firstWhereOrNull((c) => c.id == customerId);
    if (updated != null) _save((db) => db.upsertCustomer(updated));
  }
}

class ExpensesController extends Notifier<List<Expense>> {
  @override
  List<Expense> build() => ref.watch(initialExpensesProvider);

  void _save(Future<void> Function(AppDatabase) op) {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    unawaited(() async {
      try {
        await op(db);
      } catch (_) {
        // Best-effort persistence: in-memory state stays authoritative
        // for this session if a write fails.
      }
    }());
  }

  void clearAll() {
    state = const [];
    _save((db) => db.deleteAllExpenses());
  }

  void replaceAll(List<Expense> expenses) {
    state = expenses;
    _save((db) => db.replaceAllExpenses(expenses));
  }

  void add(Expense expense) {
    state = [expense, ...state];
    _save((db) => db.upsertExpense(expense));
  }
}

class ComplaintsController extends Notifier<List<Complaint>> {
  @override
  List<Complaint> build() => ref.watch(initialComplaintsProvider);

  void _save(Future<void> Function(AppDatabase) op) {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    unawaited(() async {
      try {
        await op(db);
      } catch (_) {
        // Best-effort persistence: in-memory state stays authoritative
        // for this session if a write fails.
      }
    }());
  }

  void clearAll() {
    state = const [];
    _save((db) => db.deleteAllComplaints());
  }

  void replaceAll(List<Complaint> complaints) {
    state = complaints;
    _save((db) => db.replaceAllComplaints(complaints));
  }

  void add(Complaint complaint) {
    state = [complaint, ...state];
    _save((db) => db.upsertComplaint(complaint));
  }

  void setStatus(String id, ComplaintStatus status) {
    state = [
      for (final complaint in state)
        if (complaint.id == id)
          complaint.copyWith(status: status)
        else
          complaint,
    ];
    final updated = state.firstWhereOrNull((c) => c.id == id);
    if (updated != null) _save((db) => db.upsertComplaint(updated));
  }
}

/// Records loaded from Drift in `main` before the first frame. Empty by
/// default (tests, web), so controllers start from these and then own state.
/// Auditable payments ledger (schema v2). Bills derive paid totals and
/// payment status from these rows.
class PaymentsController extends Notifier<List<BillPayment>> {
  @override
  List<BillPayment> build() => ref.watch(initialPaymentsProvider);

  void _save(Future<void> Function(AppDatabase) op) {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    unawaited(() async {
      try {
        await op(db);
      } catch (_) {
        // Best-effort persistence, same policy as the other controllers.
      }
    }());
  }

  void add(BillPayment payment) {
    state = [...state, payment];
    _save((db) => db.upsertPayment(payment));
  }

  void clearAll() {
    state = const [];
    _save((db) => db.deleteAllPayments());
  }

  void replaceAll(List<BillPayment> payments) {
    state = payments;
    _save((db) => db.replaceAllPayments(payments));
  }
}

/// Completed documents inside bulk bills (schema v3). Only documents the
/// user has filled in are stored; progress is rows / bill.quantity.
class BulkDocumentsController extends Notifier<List<BulkDocument>> {
  @override
  List<BulkDocument> build() => ref.watch(initialBulkDocumentsProvider);

  void _save(Future<void> Function(AppDatabase) op) {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    unawaited(() async {
      try {
        await op(db);
      } catch (_) {
        // Best-effort persistence, same policy as the other controllers.
      }
    }());
  }

  void add(BulkDocument document) {
    state = [...state, document];
    _save((db) => db.upsertBulkDocument(document));
  }

  void update(BulkDocument document) {
    state = [
      for (final item in state)
        if (item.id == document.id) document else item,
    ];
    _save((db) => db.upsertBulkDocument(document));
  }

  void remove(String id) {
    state = state.where((document) => document.id != id).toList();
    _save((db) => db.deleteBulkDocument(id));
  }

  void removeForBill(String billId) {
    state = state.where((document) => document.billId != billId).toList();
    _save((db) async {
      await (db.delete(
        db.bulkDocumentsTable,
      )..where((t) => t.billId.equals(billId))).go();
    });
  }

  void clearAll() {
    state = const [];
    _save((db) => db.deleteAllBulkDocuments());
  }

  void replaceAll(List<BulkDocument> documents) {
    state = documents;
    _save((db) => db.replaceAllBulkDocuments(documents));
  }
}

final initialBillsProvider = Provider<List<Bill>>((_) => const []);
final initialPaymentsProvider = Provider<List<BillPayment>>((_) => const []);
final initialBulkDocumentsProvider = Provider<List<BulkDocument>>(
  (_) => const [],
);
final initialCustomersProvider = Provider<List<Customer>>((_) => const []);
final initialExpensesProvider = Provider<List<Expense>>((_) => const []);
final initialComplaintsProvider = Provider<List<Complaint>>((_) => const []);

final billsProvider = NotifierProvider<BillsController, List<Bill>>(
  BillsController.new,
);

final paymentsProvider =
    NotifierProvider<PaymentsController, List<BillPayment>>(
      PaymentsController.new,
    );

final bulkDocumentsProvider =
    NotifierProvider<BulkDocumentsController, List<BulkDocument>>(
      BulkDocumentsController.new,
    );

/// Completed documents for one bulk bill, newest first.
final bulkDocumentsForBillProvider =
    Provider.family<List<BulkDocument>, String>((ref, billId) {
      final rows =
          ref
              .watch(bulkDocumentsProvider)
              .where((document) => document.billId == billId)
              .toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return rows;
    });

/// Every document with a given tracking status (customer analytics).
final documentsByStatusProvider =
    Provider.family<List<BulkDocument>, ShipmentStatus>((ref, status) {
      return ref
          .watch(bulkDocumentsProvider)
          .where((document) => document.status == status)
          .toList();
    });

/// Ledger rows for one bill, oldest first (bill detail payment history).
final paymentsForBillProvider = Provider.family<List<BillPayment>, String>((
  ref,
  billId,
) {
  final rows =
      ref.watch(paymentsProvider).where((p) => p.billId == billId).toList()
        ..sort((a, b) => a.paidAt.compareTo(b.paidAt));
  return rows;
});

final complaintsProvider =
    NotifierProvider<ComplaintsController, List<Complaint>>(
      ComplaintsController.new,
    );

final openComplaintsProvider = Provider<List<Complaint>>((ref) {
  return ref
      .watch(complaintsProvider)
      .where((complaint) => complaint.status != ComplaintStatus.resolved)
      .toList();
});

final customersProvider = NotifierProvider<CustomersController, List<Customer>>(
  CustomersController.new,
);

final expensesProvider = NotifierProvider<ExpensesController, List<Expense>>(
  ExpensesController.new,
);

final billByIdProvider = Provider.family<Bill?, String>((ref, id) {
  return ref.watch(billsProvider).firstWhereOrNull((bill) => bill.id == id);
});

final customerByIdProvider = Provider.family<Customer?, String>((ref, id) {
  return ref
      .watch(customersProvider)
      .firstWhereOrNull((customer) => customer.id == id);
});

/// Bills with money still due, oldest first. Used on Home and Dues.
final attentionBillsProvider = Provider<List<Bill>>((ref) {
  final bills = ref.watch(billsProvider);
  final due = bills.where((bill) => bill.duePaise > 0).toList()
    ..sort((a, b) => a.bookingDate.compareTo(b.bookingDate));
  return due;
});

final todayMetricsProvider = Provider<BusinessMetrics>((ref) {
  final now = DateTime.now();
  return Insights.compute(
    bills: ref.watch(billsProvider),
    expenses: ref.watch(expensesProvider),
    from: Insights.startOfDay(now),
    to: Insights.startOfDay(now).add(const Duration(days: 1)),
    commissionRateBp: ref.watch(setupControllerProvider).commissionRateBp,
  );
});

final weekMetricsProvider = Provider<BusinessMetrics>((ref) {
  final now = DateTime.now();
  final start = Insights.startOfWeek(now);
  return Insights.compute(
    bills: ref.watch(billsProvider),
    expenses: ref.watch(expensesProvider),
    from: start,
    to: start.add(const Duration(days: 7)),
    commissionRateBp: ref.watch(setupControllerProvider).commissionRateBp,
  );
});

final monthMetricsProvider = Provider<BusinessMetrics>((ref) {
  final now = DateTime.now();
  final start = Insights.startOfMonth(now);
  return Insights.compute(
    bills: ref.watch(billsProvider),
    expenses: ref.watch(expensesProvider),
    from: start,
    to: Insights.startOfMonth(DateTime(now.year, now.month + 1)),
    commissionRateBp: ref.watch(setupControllerProvider).commissionRateBp,
  );
});

final weekdayTrendProvider = Provider<List<TrendPoint>>((ref) {
  return Insights.dailyTrend(ref.watch(billsProvider));
});

final agingBucketsProvider = Provider<List<AgingBucket>>((ref) {
  return Insights.aging(ref.watch(billsProvider));
});

final sourceBreakdownProvider = Provider<List<TrendPoint>>((ref) {
  return Insights.sourceBreakdown(ref.watch(billsProvider));
});

final paymentMixProvider = Provider<List<TrendPoint>>((ref) {
  return Insights.paymentMix(ref.watch(billsProvider));
});

final firstDueBillProvider = Provider<Bill?>((ref) {
  final bills = ref.watch(billsProvider);
  final due = bills.where((bill) => bill.duePaise > 0).toList()
    ..sort((a, b) => a.bookingDate.compareTo(b.bookingDate));
  return due.firstOrNull;
});

/// Simple ID selection shared by the tablet master–detail layouts.
class SelectedBillController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedBillIdProvider =
    NotifierProvider<SelectedBillController, String?>(
      SelectedBillController.new,
    );

class SelectedCustomerController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedCustomerIdProvider =
    NotifierProvider<SelectedCustomerController, String?>(
      SelectedCustomerController.new,
    );

/// Which Bills tab is showing. Shared with the shell so its New bill action
/// creates the kind the user is currently looking at (ADR-017).
class BillKindTabController extends Notifier<BillKind> {
  @override
  BillKind build() => BillKind.small;

  void select(BillKind kind) => state = kind;
}

final billKindTabProvider = NotifierProvider<BillKindTabController, BillKind>(
  BillKindTabController.new,
);
