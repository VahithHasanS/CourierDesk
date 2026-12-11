import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../settings/setup_controller.dart';
import 'demo_data.dart';
import 'insights.dart';
import 'models.dart';

/// In-memory demo state for Phase 0. Phase 1 swaps these controllers for
/// repository-backed notifiers without changing the widget layer.
class BillsController extends Notifier<List<Bill>> {
  @override
  List<Bill> build() => DemoData.bills();

  void add(Bill bill) => state = [bill, ...state];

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
  }) {
    final now = DateTime.now();
    final date = bookingDate ?? now;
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
      actualPaise: actualPaise,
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
    );
    state = [bill, ...state];
    return bill;
  }

  void recordPayment(String billId, int amountPaise, String method) {
    if (amountPaise <= 0) return;
    state = [
      for (final bill in state)
        if (bill.id == billId)
          bill.copyWith(
            paidPaise: bill.paidPaise + amountPaise,
            paymentMethod: method,
          )
        else
          bill,
    ];
  }

  void updateTracking(String billId, ShipmentStatus status, {String? awb}) {
    state = [
      for (final bill in state)
        if (bill.id == billId)
          bill.copyWith(trackingStatus: status, awb: awb ?? bill.awb)
        else
          bill,
    ];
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
  List<Customer> build() => DemoData.customers();

  Customer add({
    required String name,
    required String phone,
    required String city,
  }) {
    final customer = Customer(
      id: 'c-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      phone: phone.trim(),
      city: city.trim().isEmpty ? 'Namakkal' : city.trim(),
      account: 'CASH',
      outstandingPaise: 0,
      billCount: 0,
      lastBooking: DateTime.now(),
    );
    state = [customer, ...state];
    return customer;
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
  }
}

class ExpensesController extends Notifier<List<Expense>> {
  @override
  List<Expense> build() => DemoData.expenses();

  void add(Expense expense) => state = [expense, ...state];
}

class ComplaintsController extends Notifier<List<Complaint>> {
  @override
  List<Complaint> build() => DemoData.complaints();

  void add(Complaint complaint) => state = [complaint, ...state];

  void setStatus(String id, ComplaintStatus status) {
    state = [
      for (final complaint in state)
        if (complaint.id == id)
          complaint.copyWith(status: status)
        else
          complaint,
    ];
  }
}

final billsProvider = NotifierProvider<BillsController, List<Bill>>(
  BillsController.new,
);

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
