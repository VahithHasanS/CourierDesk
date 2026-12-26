import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/utils/display_case.dart';
import 'package:courierdesk/core/utils/phone.dart';
import 'package:courierdesk/core/utils/whatsapp.dart';
import 'package:flutter/material.dart';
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
  const brand = 'The Professional Courier PC-4 Namakkal Trichy Road';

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

  group('customer message template (WhatsApp + SMS)', () {
    test('in-transit message omits bill no and amount, uses Sir/Madam and bold brand', () {
      final message = whatsappMessageForBill(smallBill(), businessName: brand);
      expect(message, contains('Hello Sir/Madam, SHAJAHAN'));
      expect(
        message,
        contains('*THE PROFESSIONAL COURIER PC-4 NAMAKKAL TRICHY ROAD*'),
      );
      expect(message, contains('From ZARIRA NAMAKKAL to SHAJAHAN SALEM'));
      expect(message, contains('Status: IN TRANSIT'));
      expect(message, contains('Tracking ID: NKL637001'));
      expect(message, contains('Thank you for booking with *'));
      expect(message, isNot(contains('CD-2612-0001')));
      expect(message, isNot(contains('₹')));
      expect(message, isNot(contains('100.00')));
      expect(message, isNot(contains('60.00')));
    });

    test('amount-pending bills keep the same status-first template', () {
      final message = whatsappMessageForBill(
        smallBill(actualKnown: false),
        businessName: brand,
      );
      expect(message, contains('Status: IN TRANSIT'));
      expect(message, isNot(contains('₹0')));
      expect(message, isNot(contains('to be confirmed')));
    });

    test('delivered message is the delivery acknowledgment', () {
      final message = whatsappMessageForBill(
        smallBill(status: ShipmentStatus.delivered),
        businessName: brand,
      );
      expect(message, contains('your parcel has been delivered'));
      expect(message, contains('Status: DELIVERED'));
      expect(message, contains('Thank you for booking'));
    });

    test('SMS uses the exact same copy without WhatsApp markdown', () {
      final wa = whatsappMessageForBill(smallBill(), businessName: brand);
      final sms = smsMessageForBill(smallBill(), businessName: brand);
      expect(sms, wa.replaceAll('*', ''));
      expect(sms, isNot(contains('*')));
      expect(sms, contains('Hello Sir/Madam, SHAJAHAN'));
      expect(smsUri('919842011223', sms).scheme, 'sms');
      expect(smsUri('919842011223', sms).queryParameters['body'], sms);
    });

    test('profile greeting carries Sir/Madam and bold brand', () {
      final wa = customerGreetingMessage('zarira', businessName: brand);
      final sms = customerGreetingMessage(
        'zarira',
        businessName: brand,
        bold: false,
      );
      expect(wa, contains('Hello Sir/Madam, ZARIRA.'));
      expect(wa, contains('*THE PROFESSIONAL COURIER'));
      expect(sms, isNot(contains('*')));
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
        businessName: brand,
      );
      expect(message, contains('Hello Sir/Madam, MEENA'));
      expect(message, contains('From ZARIRA NAMAKKAL to MEENA ERODE'));
      expect(message, contains('Status: OUT FOR DELIVERY'));
      expect(message, contains('Tracking ID: NKL82X'));
      expect(message, isNot(contains('CD-2612-0001')));
      expect(
        smsMessageForDocument(bill, doc, businessName: brand),
        message.replaceAll('*', ''),
      );
      expect(normalizeWhatsAppNumber(doc.toPhone), '919000011111');
    });
  });

  test('wa.me uri encodes the message', () {
    final uri = whatsappUri('919842011223', 'Hello there\nBill 1');
    expect(uri.host, 'wa.me');
    expect(uri.path, '/919842011223');
    expect(uri.queryParameters['text'], 'Hello there\nBill 1');
  });

  group('phone dial redirect', () {
    test('builds a tel: URI for local and international numbers', () {
      expect(phoneCallUri('98420 11223').toString(), 'tel:9842011223');
      expect(phoneCallUri('+91 98420 11223').toString(), 'tel:+919842011223');
      expect(phoneCallUri('').toString(), 'tel:');
    });
  });

  group('uppercase entry and display', () {
    test('formatter converts mixed-case typing and paste', () {
      const formatter = UpperCaseTextFormatter();
      final result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: 'zarira nAmAkKaL 637001',
          selection: TextSelection.collapsed(offset: 23),
        ),
      );
      expect(result.text, 'ZARIRA NAMAKKAL 637001');
      expect(result.selection, const TextSelection.collapsed(offset: 23));
    });

    test('displayUpper preserves null/empty and uppercases legacy rows', () {
      expect(displayUpper(null), '');
      expect(displayUpper(''), '');
      expect(displayUpper('Shajahan'), 'SHAJAHAN');
    });
  });
}
