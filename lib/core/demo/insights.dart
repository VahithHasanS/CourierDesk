import '../utils/money.dart';
import 'models.dart';

/// Aggregated business figures for a period.
///
/// Phase 0 computes these from demo data. Phase 1 replaces the source with SQL
/// aggregates but keeps the same shape and definitions.
class BusinessMetrics {
  const BusinessMetrics({
    required this.billCount,
    required this.bookingCount,
    required this.grossPaise,
    required this.collectedPaise,
    required this.outstandingPaise,
    required this.excessPaise,
    required this.commissionPaise,
    required this.courierPayablePaise,
    required this.expensesPaise,
  });

  /// Bill records (one bulk bill counts once).
  final int billCount;

  /// Documents booked — small bills count 1, bulk bills count their quantity.
  final int bookingCount;
  final int grossPaise;
  final int collectedPaise;
  final int outstandingPaise;
  final int excessPaise;
  final int commissionPaise;
  final int courierPayablePaise;
  final int expensesPaise;

  int get netProfitPaise => commissionPaise - expensesPaise;

  double get collectionRate =>
      grossPaise == 0 ? 0 : (collectedPaise / grossPaise).clamp(0, 1);

  static const empty = BusinessMetrics(
    billCount: 0,
    bookingCount: 0,
    grossPaise: 0,
    collectedPaise: 0,
    outstandingPaise: 0,
    excessPaise: 0,
    commissionPaise: 0,
    courierPayablePaise: 0,
    expensesPaise: 0,
  );
}

abstract final class Insights {
  static bool _within(DateTime value, DateTime from, DateTime to) =>
      !value.isBefore(from) && value.isBefore(to);

  static BusinessMetrics compute({
    required List<Bill> bills,
    required List<Expense> expenses,
    required DateTime from,
    required DateTime to,
    int? commissionRateBp,
  }) {
    final scoped = bills
        .where((b) => _within(b.bookingDate, from, to))
        .toList();
    var gross = 0;
    var collected = 0;
    var outstanding = 0;
    var excess = 0;
    var commission = 0;
    var payable = 0;
    var bookings = 0;

    for (final bill in scoped) {
      bookings += bill.bookingCount;
      // Payments are real money, so they count even while an amount is
      // pending. Revenue, dues and commission wait for the price.
      collected += bill.paidPaise;
      if (!bill.actualKnown) continue;
      gross += bill.actualPaise;
      outstanding += bill.duePaise;
      excess += bill.excessPaise;
      // Per-bill snapshot (ADR-014) wins over the current setting, so rate
      // changes never rewrite history.
      final rate = bill.commissionRateBp ?? commissionRateBp;
      if (rate != null && rate > 0) {
        final share = Money.commissionPaise(bill.actualPaise, rate);
        commission += share;
        payable += bill.actualPaise - share;
      } else {
        payable += bill.actualPaise;
      }
    }

    final spend = expenses
        .where((expense) => _within(expense.spentAt, from, to))
        .fold<int>(0, (sum, expense) => sum + expense.amountPaise);

    return BusinessMetrics(
      billCount: scoped.length,
      bookingCount: bookings,
      grossPaise: gross,
      collectedPaise: collected,
      outstandingPaise: outstanding,
      excessPaise: excess,
      commissionPaise: commission,
      courierPayablePaise: payable,
      expensesPaise: spend,
    );
  }

  static List<TrendPoint> dailyTrend(List<Bill> bills, {int days = 7}) {
    final today = DateTime.now();
    final points = <TrendPoint>[];
    for (var offset = days - 1; offset >= 0; offset--) {
      final day = DateTime(
        today.year,
        today.month,
        today.day,
      ).subtract(Duration(days: offset));
      final next = day.add(const Duration(days: 1));
      final total = bills
          .where((bill) => _within(bill.bookingDate, day, next))
          .fold<int>(0, (sum, bill) => sum + bill.actualPaise);
      points.add(
        TrendPoint(label: _weekdayLabel(day.weekday), valuePaise: total),
      );
    }
    return points;
  }

  static List<TrendPoint> sourceBreakdown(List<Bill> bills) {
    final totals = <String, int>{};
    for (final bill in bills) {
      totals.update(
        bill.source,
        (value) => value + bill.actualPaise,
        ifAbsent: () => bill.actualPaise,
      );
    }
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries
        .map((entry) => TrendPoint(label: entry.key, valuePaise: entry.value))
        .toList();
  }

  static List<TrendPoint> paymentMix(List<Bill> bills) {
    final totals = <String, int>{};
    for (final bill in bills) {
      if (bill.paidPaise <= 0) continue;
      totals.update(
        bill.paymentMethod,
        (value) => value + bill.paidPaise,
        ifAbsent: () => bill.paidPaise,
      );
    }
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries
        .map((entry) => TrendPoint(label: entry.key, valuePaise: entry.value))
        .toList();
  }

  /// "Booked by" breakdown: document count + known value per source.
  static List<BreakdownSlice> sourceSlices(List<Bill> bills) {
    final counts = <String, int>{};
    final amounts = <String, int>{};
    for (final bill in bills) {
      counts.update(
        bill.source,
        (value) => value + bill.bookingCount,
        ifAbsent: () => bill.bookingCount,
      );
      if (bill.actualKnown) {
        amounts.update(
          bill.source,
          (value) => value + bill.actualPaise,
          ifAbsent: () => bill.actualPaise,
        );
      }
    }
    final entries = counts.entries.toList()
      ..sort((a, b) {
        final amount = (amounts[b.key] ?? 0).compareTo(amounts[a.key] ?? 0);
        return amount != 0 ? amount : b.value.compareTo(a.value);
      });
    return [
      for (final entry in entries)
        BreakdownSlice(
          label: entry.key,
          count: entry.value,
          amountPaise: amounts[entry.key] ?? 0,
        ),
    ];
  }

  /// Cash vs Credit account breakdown.
  static List<BreakdownSlice> accountSlices(List<Bill> bills) {
    final counts = <String, int>{};
    final amounts = <String, int>{};
    for (final bill in bills) {
      final label = bill.isCredit ? 'Credit' : 'Cash';
      counts.update(
        label,
        (value) => value + bill.bookingCount,
        ifAbsent: () => bill.bookingCount,
      );
      if (bill.actualKnown) {
        amounts.update(
          label,
          (value) => value + bill.actualPaise,
          ifAbsent: () => bill.actualPaise,
        );
      }
    }
    return _sortedSlices(counts, amounts, ['Cash', 'Credit']);
  }

  /// Payment methods from the auditable ledger, scoped by payment date.
  static List<BreakdownSlice> paymentMethodSlices(
    List<BillPayment> payments, {
    required DateTime from,
    required DateTime to,
  }) {
    final counts = <String, int>{};
    final amounts = <String, int>{};
    for (final payment in payments) {
      if (!_within(payment.paidAt, from, to)) continue;
      counts.update(payment.method, (value) => value + 1, ifAbsent: () => 1);
      amounts.update(
        payment.method,
        (value) => value + payment.amountPaise,
        ifAbsent: () => payment.amountPaise,
      );
    }
    return _sortedSlices(counts, amounts, const []);
  }

  static List<BreakdownSlice> _sortedSlices(
    Map<String, int> counts,
    Map<String, int> amounts,
    List<String> preferredOrder,
  ) {
    final labels = counts.keys.toList()
      ..sort((a, b) {
        final amount = (amounts[b] ?? 0).compareTo(amounts[a] ?? 0);
        if (amount != 0) return amount;
        return counts[b]!.compareTo(counts[a]!);
      });
    if (preferredOrder.isNotEmpty) {
      labels.sort((a, b) {
        final ai = preferredOrder.indexOf(a);
        final bi = preferredOrder.indexOf(b);
        if (ai == -1 && bi == -1) return 0;
        if (ai == -1) return 1;
        if (bi == -1) return -1;
        return ai.compareTo(bi);
      });
    }
    return [
      for (final label in labels)
        BreakdownSlice(
          label: label,
          count: counts[label] ?? 0,
          amountPaise: amounts[label] ?? 0,
        ),
    ];
  }

  static List<AgingBucket> aging(List<Bill> bills, {DateTime? asOf}) {
    final now = asOf ?? DateTime.now();
    const labels = ['0–15 days', '16–30 days', '31–60 days', '60+ days'];
    final amounts = List<int>.filled(4, 0);
    final counts = List<int>.filled(4, 0);
    for (final bill in bills) {
      if (bill.duePaise <= 0) continue;
      final age = now.difference(bill.bookingDate).inDays;
      final index = age <= 15
          ? 0
          : age <= 30
          ? 1
          : age <= 60
          ? 2
          : 3;
      amounts[index] += bill.duePaise;
      // Each document inside a bulk bill is a booking still waiting.
      counts[index] += bill.bookingCount;
    }
    return List.generate(
      labels.length,
      (index) => AgingBucket(
        label: labels[index],
        amountPaise: amounts[index],
        count: counts[index],
      ),
    );
  }

  static List<Customer> topCustomers(
    List<Customer> customers, {
    int limit = 5,
  }) {
    final sorted = [...customers]
      ..sort((a, b) => b.outstandingPaise.compareTo(a.outstandingPaise));
    return sorted.take(limit).toList();
  }

  static String _weekdayLabel(int weekday) => switch (weekday) {
    DateTime.monday => 'Mon',
    DateTime.tuesday => 'Tue',
    DateTime.wednesday => 'Wed',
    DateTime.thursday => 'Thu',
    DateTime.friday => 'Fri',
    DateTime.saturday => 'Sat',
    _ => 'Sun',
  };

  static DateTime startOfDay(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime startOfWeek(DateTime value) {
    final day = startOfDay(value);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  static DateTime startOfMonth(DateTime value) =>
      DateTime(value.year, value.month);

  static DateTime startOfYear(DateTime value) => DateTime(value.year);
}
