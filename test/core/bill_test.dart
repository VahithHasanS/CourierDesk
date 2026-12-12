import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Bill bill({
  required int actual,
  required int paid,
  String account = 'CASH',
  BillKind kind = BillKind.small,
  int quantity = 1,
  String? trackingId,
  bool actualKnown = true,
  int? commissionRateBp,
}) {
  final now = DateTime(2026, 12, 11, 10);
  return Bill(
    id: 'test',
    billNo: 'CD-2612-0001',
    customerId: 'c1',
    fromName: 'Test Customer',
    fromCity: 'NAMAKKAL',
    fromPhone: '9842011223',
    toName: kind == BillKind.bulk ? '' : 'Receiver',
    toCity: kind == BillKind.bulk ? '' : 'Chennai',
    toPhone: kind == BillKind.bulk ? '' : '9842099887',
    actualPaise: actual,
    paidPaise: paid,
    bookingDate: now,
    submittedAt: now,
    source: 'Branch',
    account: account,
    paymentMethod: 'Wallet',
    trackingStatus: ShipmentStatus.booked,
    kind: kind,
    quantity: quantity,
    trackingId: trackingId,
    actualKnown: actualKnown,
    commissionRateBp: commissionRateBp,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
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

    test('a credit bill awaiting its amount is amount pending', () {
      final pending = bill(actual: 0, paid: 5000, actualKnown: false);
      expect(pending.paymentStatus, PaymentStatus.amountPending);
      // Dues wait for the price; the advance must not look like an excess.
      expect(pending.balancePaise, 0);
      expect(pending.duePaise, 0);
      expect(pending.excessPaise, 0);
      expect(pending.commissionPaiseAmount, isNull);
    });
  });

  group('Small, bulk and tracking IDs', () {
    test('a bulk bill counts every document as a booking', () {
      final bulk = bill(
        actual: 50000,
        paid: 0,
        kind: BillKind.bulk,
        quantity: 12,
      );
      expect(bulk.isBulk, isTrue);
      expect(bulk.isSmall, isFalse);
      expect(bulk.bookingCount, 12);
      expect(bulk.routeSummary, 'NAMAKKAL · 12 documents');
      expect(bill(actual: 5000, paid: 0).bookingCount, 1);
    });

    test('a single-document bulk bill reads in the singular', () {
      final bulk = bill(
        actual: 5000,
        paid: 0,
        kind: BillKind.bulk,
        quantity: 1,
      );
      expect(bulk.routeSummary, 'NAMAKKAL · 1 document');
    });

    test('tracking ID can be set and cleared independently of the AWB', () {
      final value = bill(
        actual: 5000,
        paid: 0,
        trackingId: 'NKL637001',
      ).copyWith(awb: 'AWB9');
      expect(value.trackingId, 'NKL637001');
      expect(value.awb, 'AWB9');
      expect(value.copyWith(clearTrackingId: true).trackingId, isNull);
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

  group('BillsController.register amount-pending rules (ADR-018)', () {
    Future<ProviderContainer> container() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      return ProviderContainer(
        overrides: [
          appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
        ],
      );
    }

    Bill registerWith(
      ProviderContainer c, {
      required BillKind kind,
      required String account,
      required bool actualKnown,
    }) {
      return c
          .read(billsProvider.notifier)
          .register(
            fromName: 'Credit Customer',
            fromCity: 'Namakkal',
            fromPhone: '9842011223',
            toName: kind == BillKind.bulk ? '' : 'Receiver',
            toCity: kind == BillKind.bulk ? '' : 'Chennai',
            toPhone: '',
            actualPaise: actualKnown ? 10000 : 0,
            paidPaise: 0,
            source: 'Branch',
            account: account,
            paymentMethod: 'Wallet',
            kind: kind,
            quantity: kind == BillKind.bulk ? 5 : 1,
            actualKnown: actualKnown,
          );
    }

    test('CREDIT small bill may be saved amount-pending', () async {
      final c = await container();
      addTearDown(c.dispose);
      final saved = registerWith(
        c,
        kind: BillKind.small,
        account: 'CREDIT',
        actualKnown: false,
      );
      expect(saved.actualKnown, isFalse);
      expect(saved.paymentStatus, PaymentStatus.amountPending);
    });

    test('CREDIT bulk bill may be saved amount-pending', () async {
      final c = await container();
      addTearDown(c.dispose);
      final saved = registerWith(
        c,
        kind: BillKind.bulk,
        account: 'CREDIT',
        actualKnown: false,
      );
      expect(saved.actualKnown, isFalse);
      expect(saved.bookingCount, 5);
    });

    test('CASH bills are never amount-pending', () async {
      final c = await container();
      addTearDown(c.dispose);
      final saved = registerWith(
        c,
        kind: BillKind.small,
        account: 'CASH',
        actualKnown: false,
      );
      expect(saved.actualKnown, isTrue);
    });
  });
}
