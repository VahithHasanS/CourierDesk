import 'models.dart';

/// Pure builders for remittance statements and customer invoices
/// (schema v7, ADR-036).
///
/// Both aggregate from priced bills only: an amount-pending bill has no
/// known value yet, so it is excluded from every figure and counted
/// separately — the same rule the settlement tab and mobile strips use.
/// Periods are inclusive date ranges (`from`..`toInclusive`, local days).
abstract final class Statements {
  static DateTime _dayStart(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  /// Whether [date] falls in the inclusive day range from..toInclusive.
  static bool inInclusiveRange(
    DateTime date,
    DateTime from,
    DateTime toInclusive,
  ) {
    final start = _dayStart(from);
    final endExclusive = _dayStart(toInclusive).add(const Duration(days: 1));
    return !date.isBefore(start) && date.isBefore(endExclusive);
  }

  static int _commissionOf(Bill bill, int? fallbackRateBp) {
    return bill.commissionPaiseAmount ??
        (fallbackRateBp == null
            ? 0
            : (bill.actualPaise * fallbackRateBp / 10000).round());
  }

  /// Snapshots gross/commission/payable for [from]..[toInclusive] from
  /// [bills]. Commission prefers each bill's snapshot, falling back to
  /// [commissionRateBp]; with no rate anywhere the commission is 0 and the
  /// payable equals gross (callers surface "rate not set" separately).
  static Remittance buildRemittance({
    required String id,
    required List<Bill> bills,
    required DateTime from,
    required DateTime toInclusive,
    required int? commissionRateBp,
    String note = '',
    required DateTime createdAt,
  }) {
    var gross = 0;
    var commission = 0;
    var billCount = 0;
    var bookingCount = 0;
    var excluded = 0;
    for (final bill in bills) {
      if (!inInclusiveRange(bill.bookingDate, from, toInclusive)) continue;
      if (!bill.actualKnown) {
        excluded++;
        continue;
      }
      gross += bill.actualPaise;
      commission += _commissionOf(bill, commissionRateBp);
      billCount++;
      bookingCount += bill.bookingCount;
    }
    return Remittance(
      id: id,
      periodStart: _dayStart(from),
      periodEnd: _dayStart(toInclusive),
      grossPaise: gross,
      commissionPaise: commission,
      payablePaise: gross - commission,
      billCount: billCount,
      bookingCount: bookingCount,
      excludedPendingCount: excluded,
      note: note,
      createdAt: createdAt,
    );
  }

  /// Builds an invoice for [customer] over the inclusive range: priced
  /// bills of that customer become frozen lines (date order), pending ones
  /// are counted as excluded. [number] comes from [nextInvoiceNumber].
  static Invoice buildInvoice({
    required String id,
    required String number,
    required Customer customer,
    required List<Bill> bills,
    required DateTime from,
    required DateTime toInclusive,
    required DateTime createdAt,
  }) {
    final name = customer.name.trim().toLowerCase();
    final inRange =
        [
          for (final bill in bills)
            if ((bill.customerId == customer.id ||
                    (name.isNotEmpty &&
                        bill.fromName.trim().toLowerCase() == name)) &&
                inInclusiveRange(bill.bookingDate, from, toInclusive))
              bill,
        ]..sort((a, b) {
          final byDate = a.bookingDate.compareTo(b.bookingDate);
          return byDate != 0 ? byDate : a.billNo.compareTo(b.billNo);
        });
    final lines = <InvoiceLine>[];
    var subtotal = 0;
    var excluded = 0;
    for (final bill in inRange) {
      if (!bill.actualKnown) {
        excluded++;
        continue;
      }
      subtotal += bill.actualPaise;
      lines.add(
        InvoiceLine(
          billId: bill.id,
          billNo: bill.billNo,
          date: bill.bookingDate,
          toName: bill.toName,
          toCity: bill.toCity,
          actualPaise: bill.actualPaise,
          paidPaise: bill.paidPaise,
        ),
      );
    }
    return Invoice(
      id: id,
      number: number,
      customerId: customer.id,
      customerName: customer.name,
      customerPhone: customer.phone,
      fromDate: _dayStart(from),
      toDate: _dayStart(toInclusive),
      subtotalPaise: subtotal,
      billCount: lines.length,
      excludedPendingCount: excluded,
      lines: lines,
      createdAt: createdAt,
    );
  }

  /// Next `INV-<year>-<seq>` for [issuedAt]'s year: one above the highest
  /// sequence already issued that year (tombstoned invoices included by
  /// the caller passing the full stored list, so numbers never repeat).
  static String nextInvoiceNumber(List<Invoice> existing, DateTime issuedAt) {
    final prefix = 'INV-${issuedAt.year}-';
    var maxSeq = 0;
    for (final invoice in existing) {
      if (!invoice.number.startsWith(prefix)) continue;
      final seq = int.tryParse(invoice.number.substring(prefix.length));
      if (seq != null && seq > maxSeq) maxSeq = seq;
    }
    return '$prefix${(maxSeq + 1).toString().padLeft(4, '0')}';
  }
}
