import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/utils/whatsapp.dart';
import 'package:flutter_test/flutter_test.dart';

Bill smallBill({
  String toPhone = '98420 11223',
  ShipmentStatus status = ShipmentStatus.inTransit,
  bool actualKnown = true,
}) {
  final now = DateTime(2026, 12, 13, 10);
  return Bill(
    id: 'b-1',
    billNo: 'CD-2612-0001',
    customerId: 'c-1',
    fromName: 'Zarira',
    fromCity: 'Namakkal',
    fromPhone: '9842011223',
    toName: 'Shajahan',
    toCity: 'Salem',
    toPhone: toPhone,
    actualPaise: actualKnown ? 10000 : 0,
    paidPaise: 4000,
    bookingDate: now,
    submittedAt: now,
    source: 'Branch',
    account: actualKnown ? 'CASH' : 'CREDIT',
    paymentMethod: 'UPI',
    trackingStatus: status,
    trackingId: 'NKL637001',
    actualKnown: actualKnown,
  );
}

void main() {
  group('normalizeWhatsAppNumber', () {
    test('10-digit Indian mobile gains 91', () {
      expect(normalizeWhatsAppNumber('9842011223'), '919842011223');
      expect(normalizeWhatsAppNumber('98420 11223'), '919842011223');
      expect(normalizeWhatsAppNumber('+91 98420-11223'), '919842011223');
    });

    test('leading zero is dropped', () {
      expect(normalizeWhatsAppNumber('09842011223'), '919842011223');
    });

    test('international numbers pass through', () {
      expect(normalizeWhatsAppNumber('+1 415 555 0132'), '14155550132');
    });

    test('missing or unusable numbers return null', () {
      expect(normalizeWhatsAppNumber(null), isNull);
      expect(normalizeWhatsAppNumber(''), isNull);
      expect(normalizeWhatsAppNumber('12345'), isNull);
      expect(normalizeWhatsAppNumber('abcdefghij'), isNull);
    });
  });

  group('whatsappMessageForBill', () {
    test('in-transit message carries status, refs and balance', () {
      final message = whatsappMessageForBill(
        smallBill(),
        businessName: 'PC-4 Courier Desk',
      );
      expect(message, contains('Hello Shajahan'));
      expect(message, contains('CD-2612-0001'));
      expect(message, contains('Status: In transit'));
      expect(message, contains('Tracking ID: NKL637001'));
      expect(message, contains('due'));
      expect(message, isNot(contains('has been delivered')));
    });

    test('delivered message is the delivery acknowledgment', () {
      final message = whatsappMessageForBill(
        smallBill(status: ShipmentStatus.delivered),
        businessName: 'PC-4 Courier Desk',
      );
      expect(message, contains('has been delivered'));
      expect(message, contains('Thank you for booking'));
    });

    test('amount-pending bills say so instead of ₹0', () {
      final message = whatsappMessageForBill(
        smallBill(actualKnown: false),
        businessName: 'PC-4 Courier Desk',
      );
      expect(message, contains('to be confirmed'));
      expect(message, isNot(contains('₹0')));
    });
  });

  group('whatsappMessageForDocument (bulk)', () {
    test('uses the document consignee, tracking and own status', () {
      final bill = smallBill();
      final doc = BulkDocument(
        id: 'd-1',
        billId: bill.id,
        toName: 'Meena',
        toCity: 'Erode',
        toPhone: '9000011111',
        status: ShipmentStatus.outForDelivery,
        createdAt: DateTime(2026, 12, 13, 11),
        updatedAt: DateTime(2026, 12, 13, 11),
        trackingId: 'NKL82X',
      );
      final message = whatsappMessageForDocument(
        bill,
        doc,
        businessName: 'PC-4 Courier Desk',
      );
      expect(message, contains('Hello Meena'));
      expect(message, contains('Erode'));
      expect(message, contains('Out for delivery'));
      expect(message, contains('NKL82X'));
      expect(normalizeWhatsAppNumber(doc.toPhone), '919000011111');
    });
  });

  test('wa.me uri encodes the message', () {
    final uri = whatsappUri('919842011223', 'Hello there\nBill 1');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/919842011223');
    expect(uri.queryParameters['text'], 'Hello there\nBill 1');
  });
}
