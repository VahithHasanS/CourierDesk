import 'package:courierdesk/core/demo/insights.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/utils/money.dart';
import 'package:flutter_test/flutter_test.dart';

Bill billAt({
  required String id,
  required DateTime bookingDate,
  int actual = 10000,
  int paid = 0,
  String source = 'Branch',
  String method = 'Wallet',
  String account = 'CASH',
  int? commissionRateBp,
  BillKind kind = BillKind.small,
  int quantity = 1,
  bool actualKnown = true,
}) {
  return Bill(
    id: id,
    billNo: 'CD-2612-000$id',
    customerId: 'c1',
    fromName: 'Customer $id',
    fromCity: 'NAMAKKAL',
    fromPhone: '9842011223',
    toName: kind == BillKind.bulk ? '' : 'Receiver',
    toCity: kind == BillKind.bulk ? '' : 'Chennai',
    toPhone: kind == BillKind.bulk ? '' : '9842099887',
    actualPaise: actual,
    paidPaise: paid,
    bookingDate: bookingDate,
    submittedAt: bookingDate,
    source: source,
    account: account,
    paymentMethod: method,
    trackingStatus: ShipmentStatus.booked,
    commissionRateBp: commissionRateBp,
    kind: kind,
    quantity: quantity,
    actualKnown: actualKnown,
  );
}

void main() {
  final from = DateTime(2026, 12, 1);
  final to = DateTime(2027, 1, 1);

  group('Insights.compute', () {
    test('aggregates gross, collected, dues and excess', () {
      final bills = [
        billAt(id: '1', bookingDate: DateTime(2026, 12, 2), paid: 4000),
        billAt(
          id: '2',
          bookingDate: DateTime(2026, 12, 3),
          actual: 20000,
          paid: 25000,
        ),
        billAt(
          id: '3',
          bookingDate: DateTime(2026, 11, 30),
          actual: 99999,
          paid: 0,
        ),
      ];
      final metrics = Insights.compute(
        bills: bills,
        expenses: const [],
        from: from,
        to: to,
      );

      expect(metrics.billCount, 2, reason: 'November bill is out of range');
      expect(metrics.grossPaise, 30000);
      expect(metrics.collectedPaise, 29000);
      expect(metrics.outstandingPaise, 6000);
      expect(metrics.excessPaise, 5000);
      expect(metrics.commissionPaise, 0, reason: 'rate unknown');
      expect(metrics.courierPayablePaise, 30000);
      expect(metrics.netProfitPaise, 0);
    });

    test('commission uses basis points and never floats', () {
      final bills = [
        billAt(id: '1', bookingDate: DateTime(2026, 12, 2), actual: 12345),
        billAt(id: '2', bookingDate: DateTime(2026, 12, 4), actual: 20000),
      ];
      final metrics = Insights.compute(
        bills: bills,
        expenses: const [],
        from: from,
        to: to,
        commissionRateBp: 1750,
      );
      final expected =
          Money.commissionPaise(12345, 1750) +
          Money.commissionPaise(20000, 1750);

      expect(metrics.commissionPaise, expected);
      expect(metrics.courierPayablePaise, 32345 - expected);
      expect(metrics.netProfitPaise, expected);
    });

    test('expenses inside the period reduce net profit only', () {
      final spend = Expense(
        id: 'e1',
        category: ExpenseCategory.fuel,
        amountPaise: 45000,
        spentAt: DateTime(2026, 12, 5),
        method: 'Cash',
        note: 'Diesel',
      );
      final earlier = Expense(
        id: 'e2',
        category: ExpenseCategory.rent,
        amountPaise: 999000,
        spentAt: DateTime(2026, 11, 1),
        method: 'Bank Transfer',
        note: 'Rent',
      );
      final metrics = Insights.compute(
        bills: [billAt(id: '1', bookingDate: DateTime(2026, 12, 2))],
        expenses: [spend, earlier],
        from: from,
        to: to,
        commissionRateBp: 2000,
      );

      expect(metrics.expensesPaise, 45000);
      expect(metrics.grossPaise, 10000);
      expect(metrics.commissionPaise, 2000);
      expect(metrics.netProfitPaise, 2000 - 45000);
    });

    test('empty input produces the safe zero metrics', () {
      final metrics = Insights.compute(
        bills: const [],
        expenses: const [],
        from: from,
        to: to,
      );
      expect(metrics.billCount, 0);
      expect(metrics.collectionRate, 0);
    });

    test('bulk documents count as bookings; pending amounts wait', () {
      final metrics = Insights.compute(
        bills: [
          billAt(
            id: '1',
            bookingDate: DateTime(2026, 12, 2),
            actual: 30000,
            paid: 5000,
            kind: BillKind.bulk,
            quantity: 20,
          ),
          billAt(
            id: '2',
            bookingDate: DateTime(2026, 12, 3),
            actual: 0,
            paid: 4000,
            account: 'CREDIT',
            actualKnown: false,
          ),
        ],
        expenses: const [],
        from: from,
        to: to,
        commissionRateBp: 2500,
      );

      expect(metrics.billCount, 2);
      expect(metrics.bookingCount, 21, reason: '20 documents + 1 small');
      // Pending bill's amount is excluded from gross but its advance counts.
      expect(metrics.grossPaise, 30000);
      expect(metrics.collectedPaise, 9000);
      expect(metrics.outstandingPaise, 25000);
      expect(metrics.commissionPaise, 7500);
    });
  });

  group('Trends and breakdowns', () {
    test('daily trend always returns the requested number of points', () {
      final points = Insights.dailyTrend([
        billAt(id: '1', bookingDate: DateTime.now()),
      ], days: 7);
      expect(points.length, 7);
      expect(points.last.valuePaise, 10000);
      expect(
        points.fold<int>(0, (sum, point) => sum + point.valuePaise),
        10000,
      );
    });

    test('source breakdown groups and sorts by value', () {
      final points = Insights.sourceBreakdown([
        billAt(id: '1', bookingDate: from, actual: 5000, source: 'Route'),
        billAt(id: '2', bookingDate: from, actual: 15000, source: 'Branch'),
        billAt(id: '3', bookingDate: from, actual: 1000, source: 'Route'),
      ]);
      expect(points.first.label, 'Branch');
      expect(points.first.valuePaise, 15000);
      expect(points.last.label, 'Route');
      expect(points.last.valuePaise, 6000);
    });

    test('payment mix ignores unpaid bills and sums paid amounts', () {
      final points = Insights.paymentMix([
        billAt(id: '1', bookingDate: from, paid: 0, method: 'Cash'),
        billAt(id: '2', bookingDate: from, paid: 2000, method: 'UPI'),
        billAt(id: '3', bookingDate: from, paid: 1000, method: 'UPI'),
      ]);
      expect(points.length, 1);
      expect(points.single.label, 'UPI');
      expect(points.single.valuePaise, 3000);
    });

    test('aging buckets only count dues', () {
      final buckets = Insights.aging([
        billAt(id: '1', bookingDate: DateTime(2026, 12, 8), paid: 0),
        billAt(id: '2', bookingDate: DateTime(2026, 10, 1), paid: 0),
        billAt(id: '3', bookingDate: DateTime(2026, 12, 9), paid: 10000),
      ], asOf: DateTime(2026, 12, 11));
      expect(buckets.length, 4);
      expect(buckets[0].count, 1);
      expect(buckets[0].amountPaise, 10000);
      expect(buckets[3].count, 1);
      expect(buckets.fold<int>(0, (sum, b) => sum + b.amountPaise), 20000);
    });

    test('source and account slices measure bookings and known money', () {
      final bills = [
        billAt(id: '1', bookingDate: from, actual: 10000, source: 'Route'),
        billAt(
          id: '2',
          bookingDate: from,
          actual: 40000,
          source: 'Branch',
          kind: BillKind.bulk,
          quantity: 5,
        ),
        billAt(
          id: '3',
          bookingDate: from,
          actual: 0,
          source: 'Branch',
          account: 'CREDIT',
          actualKnown: false,
        ),
      ];
      final sources = Insights.sourceSlices(bills);
      final branch = sources.firstWhere((s) => s.label == 'Branch');
      expect(sources.first.label, 'Branch', reason: 'sorted by known value');
      expect(branch.count, 6, reason: '5 bulk documents + 1 pending small');
      expect(branch.amountPaise, 40000, reason: 'pending amount excluded');
      final route = sources.firstWhere((s) => s.label == 'Route');
      expect(route.count, 1);
      expect(route.amountPaise, 10000);

      final accounts = Insights.accountSlices(bills);
      expect(accounts.map((s) => s.label).toList(), ['Cash', 'Credit']);
      expect(accounts.first.count, 6);
      expect(accounts.last.count, 1);
    });

    test('payment method slices follow the ledger and payment dates', () {
      final payments = [
        BillPayment(
          id: 'p1',
          billId: 'b1',
          amountPaise: 20000,
          method: 'UPI',
          paidAt: DateTime(2026, 12, 3),
        ),
        BillPayment(
          id: 'p2',
          billId: 'b2',
          amountPaise: 5000,
          method: 'UPI',
          paidAt: DateTime(2026, 12, 4),
        ),
        BillPayment(
          id: 'p3',
          billId: 'b3',
          amountPaise: 9000,
          method: 'Cash',
          paidAt: DateTime(2026, 12, 5),
        ),
        BillPayment(
          id: 'p4',
          billId: 'b4',
          amountPaise: 7700,
          method: 'Cash',
          paidAt: DateTime(2026, 11, 20), // outside the period
        ),
      ];
      final slices = Insights.paymentMethodSlices(payments, from: from, to: to);
      expect(slices.first.label, 'UPI');
      expect(slices.first.count, 2);
      expect(slices.first.amountPaise, 25000);
      final cash = slices.firstWhere((s) => s.label == 'Cash');
      expect(cash.count, 1, reason: 'November payment is out of range');
      expect(cash.amountPaise, 9000);
    });

    test('top customers ranks by outstanding balance', () {
      Customer customer(String id, int due) => Customer(
        id: id,
        name: 'Customer $id',
        phone: '',
        city: 'Namakkal',
        account: 'CASH',
        outstandingPaise: due,
        billCount: 1,
        lastBooking: from,
      );
      final ranked = Insights.topCustomers([
        customer('1', 100),
        customer('2', 900),
        customer('3', 500),
      ]);
      expect(ranked.map((c) => c.id).toList(), ['2', '3', '1']);
    });
  });

  group('Period helpers', () {
    test('week starts on Monday and month/year normalize', () {
      final thursday = DateTime(2026, 12, 10, 15, 30);
      expect(Insights.startOfWeek(thursday), DateTime(2026, 12, 7));
      expect(Insights.startOfMonth(thursday), DateTime(2026, 12, 1));
      expect(Insights.startOfYear(thursday), DateTime(2026, 1, 1));
      expect(Insights.startOfDay(thursday), DateTime(2026, 12, 10));
    });
  });
  test('Insights.compute per-bill snapshot wins over current setting', () {
    final bills = [
      billAt(
        id: '9',
        bookingDate: DateTime(2026, 12, 2),
        actual: 100000,
        commissionRateBp: 1000, // snapshotted 10% at booking time
      ),
    ];
    final metrics = Insights.compute(
      bills: bills,
      expenses: const [],
      from: from,
      to: to,
      commissionRateBp: 2500, // current setting changed to 25% later
    );
    expect(metrics.commissionPaise, 10000);
    expect(metrics.courierPayablePaise, 90000);
  });
}
