import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/demo/statements.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Bill bill({
    required String id,
    required String customerId,
    required DateTime date,
    int actual = 100000,
    int paid = 0,
    bool actualKnown = true,
    int? commissionRateBp,
    BillKind kind = BillKind.small,
    int quantity = 1,
  }) => Bill(
    id: id,
    billNo: 'CD-$id',
    customerId: customerId,
    fromName: 'PC-4 Desk',
    fromCity: 'NAMAKKAL',
    fromPhone: '9842011223',
    toName: 'Consignee $id',
    toCity: 'Chennai',
    toPhone: '9842099887',
    actualPaise: actual,
    paidPaise: paid,
    bookingDate: date,
    submittedAt: date,
    source: 'Branch',
    account: 'CASH',
    paymentMethod: 'UPI',
    trackingStatus: ShipmentStatus.booked,
    actualKnown: actualKnown,
    commissionRateBp: commissionRateBp,
    kind: kind,
    quantity: quantity,
  );

  Customer customer(String id, String name) => Customer(
    id: id,
    name: name,
    phone: '9842099887',
    city: 'Chennai',
    account: 'CREDIT',
    outstandingPaise: 0,
    billCount: 0,
    lastBooking: DateTime(2026, 12, 10),
  );

  group('buildRemittance', () {
    test('snapshots priced bills and counts the pending ones out', () {
      final remittance = Statements.buildRemittance(
        id: 'r1',
        bills: [
          // Priced, snapshot rate 10% → commission 10000.
          bill(
            id: 'b1',
            customerId: 'c1',
            date: DateTime(2026, 12, 3),
            actual: 100000,
            commissionRateBp: 1000,
          ),
          // Priced bulk (5 documents), no snapshot → fallback 25% = 25000.
          bill(
            id: 'b2',
            customerId: 'c2',
            date: DateTime(2026, 12, 5),
            actual: 100000,
            kind: BillKind.bulk,
            quantity: 5,
          ),
          // Amount pending in range: excluded, counted.
          bill(
            id: 'b3',
            customerId: 'c1',
            date: DateTime(2026, 12, 6),
            actualKnown: false,
          ),
          // Outside the period.
          bill(
            id: 'b4',
            customerId: 'c1',
            date: DateTime(2026, 12, 20),
            actual: 500000,
          ),
        ],
        from: DateTime(2026, 12, 1),
        toInclusive: DateTime(2026, 12, 7),
        commissionRateBp: 2500,
        createdAt: DateTime(2026, 12, 8),
      );

      expect(remittance.grossPaise, 200000);
      expect(
        remittance.commissionPaise,
        35000,
      ); // 10000 snapshot + 25000 fallback
      expect(remittance.payablePaise, 165000);
      expect(remittance.billCount, 2);
      expect(remittance.bookingCount, 6); // 1 + 5 documents
      expect(remittance.excludedPendingCount, 1);
      expect(remittance.periodEnd, DateTime(2026, 12, 7));
    });

    test('inclusive end day includes late-evening bookings', () {
      final remittance = Statements.buildRemittance(
        id: 'r2',
        bills: [
          bill(
            id: 'late',
            customerId: 'c1',
            date: DateTime(2026, 12, 7, 23, 30),
            actual: 42000,
          ),
        ],
        from: DateTime(2026, 12, 1),
        toInclusive: DateTime(2026, 12, 7),
        commissionRateBp: 2500,
        createdAt: DateTime(2026, 12, 8),
      );
      expect(remittance.billCount, 1);
      expect(remittance.grossPaise, 42000);
    });
  });

  group('buildInvoice + numbering', () {
    test('freezes priced lines for the customer, counts pending out', () {
      final invoice = Statements.buildInvoice(
        id: 'i1',
        number: 'INV-2026-0001',
        customer: customer('c1', 'Ravi Kumar'),
        bills: [
          bill(
            id: 'b2',
            customerId: 'c1',
            date: DateTime(2026, 12, 12),
            actual: 50000,
            paid: 50000,
          ),
          bill(
            id: 'b1',
            customerId: 'c1',
            date: DateTime(2026, 12, 3),
            actual: 185000,
            paid: 100000,
          ),
          bill(
            id: 'b3',
            customerId: 'c1',
            date: DateTime(2026, 12, 15),
            actualKnown: false,
          ),
          // Another customer's bill: ignored entirely.
          bill(
            id: 'b4',
            customerId: 'c2',
            date: DateTime(2026, 12, 10),
            actual: 999999,
          ),
          // Outside the range.
          bill(
            id: 'b5',
            customerId: 'c1',
            date: DateTime(2026, 11, 20),
            actual: 777000,
          ),
        ],
        from: DateTime(2026, 12, 1),
        toInclusive: DateTime(2026, 12, 31),
        createdAt: DateTime(2026, 12, 31),
      );

      expect(invoice.lines.map((l) => l.billNo), ['CD-b1', 'CD-b2']);
      expect(invoice.subtotalPaise, 235000);
      expect(invoice.billCount, 2);
      expect(invoice.excludedPendingCount, 1);
      expect(invoice.customerName, 'Ravi Kumar');
      expect(invoice.customerPhone, '9842099887');
      expect(invoice.lines.first.paidPaise, 100000);
    });

    test('numbering increments within the year and resets', () {
      Invoice inv(String number) => Invoice(
        id: number,
        number: number,
        customerId: 'c1',
        customerName: 'Ravi',
        fromDate: DateTime(2026, 1, 1),
        toDate: DateTime(2026, 1, 31),
        subtotalPaise: 0,
        billCount: 0,
        createdAt: DateTime(2026, 1, 31),
      );

      expect(
        Statements.nextInvoiceNumber([], DateTime(2026, 12, 14)),
        'INV-2026-0001',
      );
      expect(
        Statements.nextInvoiceNumber([
          inv('INV-2026-0001'),
          inv('INV-2026-0003'),
          inv('INV-2025-0099'),
          inv('INV-2026-xyz'),
        ], DateTime(2026, 12, 14)),
        'INV-2026-0004',
      );
      expect(
        Statements.nextInvoiceNumber([
          inv('INV-2026-0007'),
        ], DateTime(2027, 1, 5)),
        'INV-2027-0001',
      );
    });
  });
}
