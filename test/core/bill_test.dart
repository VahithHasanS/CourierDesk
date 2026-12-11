import 'package:courierdesk/core/demo/models.dart';
import 'package:flutter_test/flutter_test.dart';

Bill bill({required int actual, required int paid, String account = 'CASH'}) {
  final now = DateTime(2026, 12, 11, 10);
  return Bill(
    id: 'test',
    billNo: 'CD-2612-0001',
    customerId: 'c1',
    fromName: 'Test Customer',
    fromCity: 'NAMAKKAL',
    fromPhone: '9842011223',
    toName: 'Receiver',
    toCity: 'Chennai',
    toPhone: '9842099887',
    actualPaise: actual,
    paidPaise: paid,
    bookingDate: now,
    submittedAt: now,
    source: 'Branch',
    account: account,
    paymentMethod: 'Wallet',
    trackingStatus: ShipmentStatus.booked,
  );
}

void main() {
  group('Derived balance', () {
    test('negative balance is a due', () {
      final value = bill(actual: 10000, paid: 4000);
      expect(value.balancePaise, -6000);
      expect(value.duePaise, 6000);
      expect(value.excessPaise, 0);
    });

    test('positive balance is an excess', () {
      final value = bill(actual: 10000, paid: 12000);
      expect(value.balancePaise, 2000);
      expect(value.duePaise, 0);
      expect(value.excessPaise, 2000);
    });

    test('settled bills have neither due nor excess', () {
      final value = bill(actual: 10000, paid: 10000);
      expect(value.balancePaise, 0);
      expect(value.duePaise, 0);
      expect(value.excessPaise, 0);
    });
  });

  group('Derived payment status', () {
    test('nothing paid is unpaid', () {
      expect(bill(actual: 10000, paid: 0).paymentStatus, PaymentStatus.unpaid);
    });

    test('part payment is pending', () {
      expect(
        bill(actual: 10000, paid: 9999).paymentStatus,
        PaymentStatus.pending,
      );
    });

    test('full and over payment are paid', () {
      expect(
        bill(actual: 10000, paid: 10000).paymentStatus,
        PaymentStatus.paid,
      );
      expect(
        bill(actual: 10000, paid: 15000).paymentStatus,
        PaymentStatus.paid,
      );
    });

    test('a zero-value bill is settled rather than unpaid', () {
      expect(bill(actual: 0, paid: 0).paymentStatus, PaymentStatus.paid);
    });
  });

  group('Bill helpers', () {
    test('route summary and credit detection', () {
      final value = bill(actual: 5000, paid: 0, account: 'CREDIT');
      expect(value.routeSummary, 'NAMAKKAL → Chennai');
      expect(value.isCredit, isTrue);
    });

    test('copyWith changes payments without touching the actual amount', () {
      final value = bill(actual: 5000, paid: 0);
      final updated = value.copyWith(paidPaise: 5000);
      expect(updated.paidPaise, 5000);
      expect(updated.actualPaise, 5000);
      expect(updated.paymentStatus, PaymentStatus.paid);
    });
  });

  group('Customer initials', () {
    test('uses first and last initials', () {
      final customer = Customer(
        id: 'c1',
        name: 'Senthil Kumar',
        phone: '',
        city: 'Namakkal',
        account: 'CASH',
        outstandingPaise: 0,
        billCount: 1,
        lastBooking: DateTime(2026, 12, 11),
      );
      expect(customer.initials, 'SK');
    });

    test('handles a single name and blank input safely', () {
      final single = Customer(
        id: 'c2',
        name: 'Priya',
        phone: '',
        city: 'Erode',
        account: 'CASH',
        outstandingPaise: 0,
        billCount: 1,
        lastBooking: DateTime(2026, 12, 11),
      );
      final blank = Customer(
        id: 'c3',
        name: '   ',
        phone: '',
        city: 'Erode',
        account: 'CASH',
        outstandingPaise: 0,
        billCount: 1,
        lastBooking: DateTime(2026, 12, 11),
      );
      expect(single.initials, 'P');
      expect(blank.initials, '?');
    });
  });
}
