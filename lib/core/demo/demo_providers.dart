import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../database/app_database.dart';
import '../providers/app_providers.dart';
import '../settings/setup_controller.dart';
import '../utils/money.dart';
import 'insights.dart';
import 'models.dart';
import '../sync/outbox.dart';
import '../sync/sync_engine.dart';

/// In-memory state. Starts empty — no seed/demo records are loaded, so a
/// fresh install shows empty states until the user adds real data. Phase 1
/// swaps these controllers for repository-backed notifiers without changing
/// the widget layer.

/// Persists a mutation and its sync outbox ops in one transaction, then
/// nudges the sync engine. No-op when there is no database (web/tests
/// without Drift keep the previous in-memory behaviour).
void _persist(
  Ref ref,
  Future<void> Function(AppDatabase) apply,
  List<OutboxDraft> drafts,
) {
  final db = ref.read(appDatabaseProvider);
  if (db == null) return;
  unawaited(() async {
    try {
      await persistWithOutbox(db, apply, drafts);
      _notifySync(ref);
    } catch (_) {
      // Best-effort persistence, same policy as before: in-memory state
      // stays authoritative for this session if a write fails.
    }
  }());
}

void _notifySync(Ref ref) {
  try {
    ref.read(syncEngineProvider.notifier).notifyLocalChange();
  } catch (_) {}
}

/// Appends one entry to a bill's activity history (and queues it for sync
/// like a payment). Best-effort: history must never break the mutation
/// it describes.
void _recordActivity(Ref ref, String billId, String kind, String summary) {
  final db = ref.read(appDatabaseProvider);
  if (db == null) return;
  unawaited(() async {
    try {
      final activity = BillActivity(
        id: 'a-${DateTime.now().microsecondsSinceEpoch}',
        billId: billId,
        kind: kind,
        summary: summary,
        createdAt: DateTime.now(),
      );
      await persistWithOutbox(db, (d) => d.upsertBillActivity(activity), [
        billActivityDraft(activity),
      ]);
      ref.invalidate(billActivityProvider(billId));
      _notifySync(ref);
    } catch (_) {}
  }());
}

/// Human-readable diff for an edit, e.g. "Amount ₹100 → ₹120 · To city".
String _billChangeSummary(Bill before, Bill after) {
  final parts = <String>[];
  if (before.actualPaise != after.actualPaise ||
      before.actualKnown != after.actualKnown) {
    parts.add(
      before.actualKnown
          ? 'Amount ${Money.format(before.actualPaise)} \u2192 '
                '${after.actualKnown ? Money.format(after.actualPaise) : 'pending'}'
          : 'Amount set ${Money.format(after.actualPaise)}',
    );
  }
  if (before.account != after.account) {
    parts.add('Account ${before.account} \u2192 ${after.account}');
  }
  if (before.source != after.source) {
    parts.add('Booked by ${before.source} \u2192 ${after.source}');
  }
  if (before.toCity != after.toCity) {
    parts.add('To city ${before.toCity} \u2192 ${after.toCity}');
  }
  if (before.quantity != after.quantity) {
    parts.add('Documents ${before.quantity} \u2192 ${after.quantity}');
  }
  if (before.fromName != after.fromName) {
    parts.add('From ${before.fromName} \u2192 ${after.fromName}');
  }
  return parts.isEmpty ? 'Bill edited' : 'Edited: ${parts.join(' \u00b7 ')}';
}

/// Activity timeline for one bill (newest first). Falls back to a
/// synthetic "created" row in the UI when no history exists yet.
final billActivityProvider = FutureProvider.family<List<BillActivity>, String>((
  ref,
  billId,
) async {
  final db = ref.watch(appDatabaseProvider);
  if (db == null) return const [];
  return db.loadBillActivity(billId);
});

class BillsController extends Notifier<List<Bill>> {
  @override
  List<Bill> build() => ref.watch(initialBillsProvider);

  void add(Bill bill) {
    state = [bill, ...state];
    _persist(ref, (db) => db.upsertBill(bill), [billDraft(bill, baseSeq: 0)]);
    _ensureOpeningPayment(bill);
  }

  Future<void> reloadFromDb() async {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    state = await db.loadBills();
  }

  void clearAll() {
    state = const [];
    ref.read(paymentsProvider.notifier).clearAll();
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    unawaited(() async {
      try {
        final meta = await db.loadSyncMeta();
        await persistWithOutbox(db, (d) => d.deleteAllBills(), [
          resetDraft(meta.epoch + 1),
        ]);
        _notifySync(ref);
      } catch (_) {}
    }());
  }

  void replaceAll(List<Bill> bills) {
    final previous = state;
    state = bills;
    final incomingIds = bills.map((b) => b.id).toSet();
    _persist(ref, (db) => db.replaceAllBills(bills), [
      for (final bill in bills) billDraft(bill, baseSeq: bill.syncVersion),
      for (final old in previous)
        if (!incomingIds.contains(old.id))
          deleteDraft('bills', old.id, old.syncVersion),
    ]);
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
    _persist(ref, (db) => db.upsertBill(bill), [billDraft(bill, baseSeq: 0)]);
    _ensureOpeningPayment(bill);
    _recordActivity(
      ref,
      bill.id,
      'created',
      known
          ? (kind == BillKind.bulk
                ? 'Bulk bill created · ${bill.quantity} documents · '
                      '${Money.format(bill.actualPaise)}'
                : 'Bill created · ${Money.format(bill.actualPaise)}')
          : 'Bill created · amount pending',
    );
    return bill;
  }

  /// Full-field edit (composer in edit mode). Paid totals stay ledger-
  /// derived — the composer hides Paid-now in edit mode. Quantity may
  /// not drop below [minQuantity] (completed bulk documents).
  void updateBill(
    String billId, {
    required String fromName,
    required String fromCity,
    required String fromPhone,
    required String toName,
    required String toCity,
    required String toPhone,
    required int actualPaise,
    required bool actualKnown,
    required String source,
    required String account,
    required String paymentMethod,
    int? weightGrams,
    String remarks = '',
    required DateTime bookingDate,
    int quantity = 1,
    String? trackingId,
    String? customerId,
    int? minQuantity,
  }) {
    final before = state.firstWhereOrNull((b) => b.id == billId);
    if (before == null) return;
    final nextQuantity = before.isBulk
        ? (quantity < (minQuantity ?? 1) ? (minQuantity ?? 1) : quantity)
        : 1;
    final trimmedTracking = trackingId?.trim();
    final updated = before.copyWith(
      customerId: customerId,
      fromName: fromName.trim(),
      fromCity: fromCity.trim().isEmpty ? 'Namakkal' : fromCity.trim(),
      fromPhone: fromPhone.trim(),
      toName: before.isBulk ? '' : toName.trim(),
      toCity: before.isBulk ? '' : toCity.trim(),
      toPhone: before.isBulk ? '' : toPhone.trim(),
      actualPaise: actualKnown ? actualPaise : 0,
      actualKnown: actualKnown,
      source: source,
      account: account,
      paymentMethod: paymentMethod,
      weightGrams: weightGrams,
      clearWeightGrams: weightGrams == null,
      remarks: remarks.trim(),
      bookingDate: bookingDate,
      quantity: nextQuantity,
      trackingId: trimmedTracking,
      clearTrackingId: trimmedTracking == null || trimmedTracking.isEmpty,
      updatedAt: DateTime.now(),
    );
    state = [
      for (final bill in state)
        if (bill.id == billId) updated else bill,
    ];
    _persist(ref, (db) => db.upsertBill(updated), [
      billDraft(updated, baseSeq: before.syncVersion),
    ]);
    _recordActivity(ref, billId, 'edited', _billChangeSummary(before, updated));
  }

  /// Deletes a bill and cascades its payments/documents locally; the sync
  /// delete tombstones it everywhere. Activity rows are kept for audit.
  void deleteBill(String billId) {
    final before = state.firstWhereOrNull((b) => b.id == billId);
    if (before == null) return;
    state = state.where((bill) => bill.id != billId).toList();
    ref.read(paymentsProvider.notifier).removeForBill(billId);
    ref.read(bulkDocumentsProvider.notifier).removeForBill(billId);
    _persist(ref, (db) => db.deleteBillCascade(billId), [
      deleteDraft('bills', billId, before.syncVersion),
    ]);
    _recordActivity(ref, billId, 'deleted', 'Bill deleted · ${before.billNo}');
  }

  /// Enters the actual amount for a bill saved while pending (CREDIT bills).
  /// Snapshots the current commission rate if the bill never had one.
  void setAmount(String billId, int actualPaise) {
    if (actualPaise <= 0) return;
    final before = state.firstWhereOrNull((b) => b.id == billId);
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
    if (updated != null) {
      _persist(ref, (db) => db.upsertBill(updated), [
        billDraft(updated, baseSeq: before?.syncVersion ?? 0),
      ]);
      _recordActivity(
        ref,
        billId,
        'amount_set',
        'Amount set ${Money.format(actualPaise)}',
      );
    }
  }

  void updateQuantity(String billId, int quantity) {
    if (quantity < 1) return;
    final before = state.firstWhereOrNull((b) => b.id == billId);
    state = [
      for (final bill in state)
        if (bill.id == billId) bill.copyWith(quantity: quantity) else bill,
    ];
    final updated = state.firstWhereOrNull((bill) => bill.id == billId);
    if (updated != null) {
      _persist(ref, (db) => db.upsertBill(updated), [
        billDraft(updated, baseSeq: before?.syncVersion ?? 0),
      ]);
      _recordActivity(
        ref,
        billId,
        'quantity_changed',
        'Documents ${before?.quantity ?? '?'} → $quantity',
      );
    }
  }

  void recordPayment(String billId, int amountPaise, String method) {
    if (amountPaise <= 0) return;
    final beforePayment = state.firstWhereOrNull((b) => b.id == billId);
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
    if (updated != null) {
      _persist(ref, (db) => db.upsertBill(updated), [
        billDraft(updated, baseSeq: beforePayment?.syncVersion ?? 0),
      ]);
      _recordActivity(
        ref,
        billId,
        'payment_recorded',
        'Payment ${Money.format(amountPaise)} via $method',
      );
    }
  }

  void updateTracking(
    String billId,
    ShipmentStatus status, {
    String? awb,
    String? trackingId,
    bool clearTrackingId = false,
  }) {
    final beforeTracking = state.firstWhereOrNull((b) => b.id == billId);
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
    if (updated != null) {
      _persist(ref, (db) => db.upsertBill(updated), [
        billDraft(updated, baseSeq: beforeTracking?.syncVersion ?? 0),
      ]);
      if (beforeTracking != null &&
          beforeTracking.trackingStatus != updated.trackingStatus) {
        _recordActivity(
          ref,
          billId,
          'tracking_updated',
          'Status ${beforeTracking.trackingStatus.label} → '
              '${updated.trackingStatus.label}',
        );
      }
      if (beforeTracking != null &&
          beforeTracking.trackingId != updated.trackingId) {
        _recordActivity(
          ref,
          billId,
          'tracking_id_changed',
          updated.trackingId == null
              ? 'Tracking ID removed'
              : 'Tracking ID set to ${updated.trackingId}',
        );
      }
    }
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
    final previous = state;
    state = customers;
    final incomingIds = customers.map((c) => c.id).toSet();
    _persist(ref, (db) => db.replaceAllCustomers(customers), [
      for (final c in customers) customerDraft(c, baseSeq: c.syncVersion),
      for (final old in previous)
        if (!incomingIds.contains(old.id))
          deleteDraft('customers', old.id, old.syncVersion),
    ]);
  }

  Future<void> reloadFromDb() async {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    state = await db.loadCustomers();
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
    _persist(ref, (db) => db.upsertCustomer(customer), [
      customerDraft(customer, baseSeq: 0),
    ]);
    return customer;
  }

  void update(Customer customer) {
    final before = state.firstWhereOrNull((c) => c.id == customer.id);
    state = [
      for (final item in state)
        if (item.id == customer.id) customer else item,
    ];
    _persist(ref, (db) => db.upsertCustomer(customer), [
      customerDraft(customer, baseSeq: before?.syncVersion ?? 0),
    ]);
  }

  /// Deletes a customer through a sync tombstone. When [deleteBills] is true,
  /// every bill belonging to that customer is removed through the normal
  /// cascade path (payments, documents, activity and bill tombstones). When
  /// false, only the customer row is removed and existing bills keep their
  /// snapshot and remain valid.
  Future<void> delete(String customerId, {required bool deleteBills}) async {
    final customer = state.firstWhereOrNull((c) => c.id == customerId);
    if (customer == null) return;
    if (deleteBills) {
      final name = customer.name.trim().toLowerCase();
      final billIds = [
        for (final bill in ref.read(billsProvider))
          if (bill.customerId == customerId ||
              (name.isNotEmpty && bill.fromName.trim().toLowerCase() == name))
            bill.id,
      ];
      for (final id in billIds) {
        ref.read(billsProvider.notifier).deleteBill(id);
      }
    }
    state = state.where((c) => c.id != customerId).toList();
    _persist(ref, (db) => db.deleteCustomer(customerId), [
      deleteDraft('customers', customerId, customer.syncVersion),
    ]);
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
    final updated = state[index];
    _persist(ref, (db) => db.upsertCustomer(updated), [
      customerDraft(updated, baseSeq: customer.syncVersion),
    ]);
  }

  void reduceDue(String customerId, int paidPaise) {
    final beforeDue = state.firstWhereOrNull((c) => c.id == customerId);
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
    if (updated != null) {
      _persist(ref, (db) => db.upsertCustomer(updated), [
        customerDraft(updated, baseSeq: beforeDue?.syncVersion ?? 0),
      ]);
    }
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
    final previous = state;
    state = expenses;
    final incomingIds = expenses.map((e) => e.id).toSet();
    _persist(ref, (db) => db.replaceAllExpenses(expenses), [
      for (final e in expenses) expenseDraft(e, baseSeq: e.syncVersion),
      for (final old in previous)
        if (!incomingIds.contains(old.id))
          deleteDraft('expenses', old.id, old.syncVersion),
    ]);
  }

  void add(Expense expense) {
    state = [expense, ...state];
    _persist(ref, (db) => db.upsertExpense(expense), [
      expenseDraft(expense, baseSeq: 0),
    ]);
  }

  Future<void> reloadFromDb() async {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    state = await db.loadExpenses();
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
    final previous = state;
    state = complaints;
    final incomingIds = complaints.map((c) => c.id).toSet();
    _persist(ref, (db) => db.replaceAllComplaints(complaints), [
      for (final c in complaints) complaintDraft(c, baseSeq: c.syncVersion),
      for (final old in previous)
        if (!incomingIds.contains(old.id))
          deleteDraft('complaints', old.id, old.syncVersion),
    ]);
  }

  void add(Complaint complaint) {
    state = [complaint, ...state];
    _persist(ref, (db) => db.upsertComplaint(complaint), [
      complaintDraft(complaint, baseSeq: 0),
    ]);
  }

  Future<void> reloadFromDb() async {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    state = await db.loadComplaints();
  }

  void setStatus(String id, ComplaintStatus status) {
    final before = state.firstWhereOrNull((c) => c.id == id);
    state = [
      for (final complaint in state)
        if (complaint.id == id)
          complaint.copyWith(status: status)
        else
          complaint,
    ];
    final updated = state.firstWhereOrNull((c) => c.id == id);
    if (updated != null) {
      _persist(ref, (db) => db.upsertComplaint(updated), [
        complaintDraft(updated, baseSeq: before?.syncVersion ?? 0),
      ]);
    }
  }
}

/// Saved remittance statements (schema v7). Immutable once created; the
/// only mutations are add, remove (tombstoned for sync) and restore
/// replace-all.
class RemittancesController extends Notifier<List<Remittance>> {
  @override
  List<Remittance> build() => ref.watch(initialRemittancesProvider);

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

  void clearAll() {
    state = const [];
    _save((db) => db.deleteAllRemittances());
  }

  void replaceAll(List<Remittance> remittances) {
    final previous = state;
    state = remittances;
    final incomingIds = remittances.map((r) => r.id).toSet();
    _persist(ref, (db) => db.replaceAllRemittances(remittances), [
      for (final r in remittances) remittanceDraft(r, baseSeq: r.syncVersion),
      for (final old in previous)
        if (!incomingIds.contains(old.id))
          deleteDraft('remittances', old.id, old.syncVersion),
    ]);
  }

  void add(Remittance remittance) {
    state = [remittance, ...state];
    _persist(ref, (db) => db.upsertRemittance(remittance), [
      remittanceDraft(remittance, baseSeq: 0),
    ]);
  }

  void remove(String id) {
    final before = state.firstWhereOrNull((r) => r.id == id);
    if (before == null) return;
    state = state.where((r) => r.id != id).toList();
    _persist(ref, (db) => db.deleteRemittance(id), [
      deleteDraft('remittances', id, before.syncVersion),
    ]);
  }

  Future<void> reloadFromDb() async {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    state = await db.loadRemittances();
  }
}

/// Saved customer invoices (schema v7). Same lifecycle as remittances.
class InvoicesController extends Notifier<List<Invoice>> {
  @override
  List<Invoice> build() => ref.watch(initialInvoicesProvider);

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

  void clearAll() {
    state = const [];
    _save((db) => db.deleteAllInvoices());
  }

  void replaceAll(List<Invoice> invoices) {
    final previous = state;
    state = invoices;
    final incomingIds = invoices.map((i) => i.id).toSet();
    _persist(ref, (db) => db.replaceAllInvoices(invoices), [
      for (final i in invoices) invoiceDraft(i, baseSeq: i.syncVersion),
      for (final old in previous)
        if (!incomingIds.contains(old.id))
          deleteDraft('invoices', old.id, old.syncVersion),
    ]);
  }

  void add(Invoice invoice) {
    state = [invoice, ...state];
    _persist(ref, (db) => db.upsertInvoice(invoice), [
      invoiceDraft(invoice, baseSeq: 0),
    ]);
  }

  void remove(String id) {
    final before = state.firstWhereOrNull((i) => i.id == id);
    if (before == null) return;
    state = state.where((i) => i.id != id).toList();
    _persist(ref, (db) => db.deleteInvoice(id), [
      deleteDraft('invoices', id, before.syncVersion),
    ]);
  }

  Future<void> reloadFromDb() async {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    state = await db.loadInvoices();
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
    _persist(ref, (db) => db.upsertPayment(payment), [paymentDraft(payment)]);
  }

  Future<void> reloadFromDb() async {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    state = await db.loadPayments();
  }

  /// Local cascade for a deleted bill. Payments are immutable on the
  /// server, so no delete ops are queued — the bill tombstone covers it.
  void removeForBill(String billId) {
    state = state.where((p) => p.billId != billId).toList();
    _save((db) async {
      await (db.delete(
        db.billPaymentsTable,
      )..where((t) => t.billId.equals(billId))).go();
    });
  }

  void clearAll() {
    state = const [];
    _save((db) => db.deleteAllPayments());
  }

  void replaceAll(List<BillPayment> payments) {
    state = payments;
    _persist(ref, (db) => db.replaceAllPayments(payments), [
      for (final payment in payments) paymentDraft(payment),
    ]);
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
    _persist(ref, (db) => db.upsertBulkDocument(document), [
      bulkDocumentDraft(document, baseSeq: 0),
    ]);
    _recordActivity(
      ref,
      document.billId,
      'document_completed',
      'Document completed for ${document.toName}, ${document.toCity}'
          '${document.trackingId == null ? '' : ' · ${document.trackingId}'}',
    );
  }

  Future<void> reloadFromDb() async {
    final db = ref.read(appDatabaseProvider);
    if (db == null) return;
    state = await db.loadBulkDocuments();
  }

  void update(BulkDocument document) {
    final before = state.firstWhereOrNull((d) => d.id == document.id);
    state = [
      for (final item in state)
        if (item.id == document.id) document else item,
    ];
    _persist(ref, (db) => db.upsertBulkDocument(document), [
      bulkDocumentDraft(document, baseSeq: before?.syncVersion ?? 0),
    ]);
    _recordActivity(
      ref,
      document.billId,
      'document_updated',
      'Document updated for ${document.toName}, ${document.toCity}',
    );
  }

  void remove(String id) {
    final before = state.firstWhereOrNull((d) => d.id == id);
    state = state.where((document) => document.id != id).toList();
    _persist(ref, (db) => db.deleteBulkDocument(id), [
      deleteDraft('bulk_documents', id, before?.syncVersion ?? 0),
    ]);
    if (before != null) {
      _recordActivity(
        ref,
        before.billId,
        'document_deleted',
        'Document removed for ${before.toName}, ${before.toCity}',
      );
    }
  }

  void removeForBill(String billId) {
    final removed = state.where((d) => d.billId == billId).toList();
    state = state.where((document) => document.billId != billId).toList();
    _persist(
      ref,
      (db) async {
        await (db.delete(
          db.bulkDocumentsTable,
        )..where((t) => t.billId.equals(billId))).go();
      },
      [
        for (final d in removed)
          deleteDraft('bulk_documents', d.id, d.syncVersion),
      ],
    );
  }

  void clearAll() {
    state = const [];
    _save((db) => db.deleteAllBulkDocuments());
  }

  void replaceAll(List<BulkDocument> documents) {
    final previous = state;
    state = documents;
    final incomingIds = documents.map((d) => d.id).toSet();
    _persist(ref, (db) => db.replaceAllBulkDocuments(documents), [
      for (final d in documents) bulkDocumentDraft(d, baseSeq: d.syncVersion),
      for (final old in previous)
        if (!incomingIds.contains(old.id))
          deleteDraft('bulk_documents', old.id, old.syncVersion),
    ]);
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
final initialRemittancesProvider = Provider<List<Remittance>>((_) => const []);
final initialInvoicesProvider = Provider<List<Invoice>>((_) => const []);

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

final remittancesProvider =
    NotifierProvider<RemittancesController, List<Remittance>>(
      RemittancesController.new,
    );

final invoicesProvider = NotifierProvider<InvoicesController, List<Invoice>>(
  InvoicesController.new,
);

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
