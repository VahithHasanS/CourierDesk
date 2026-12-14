import 'dart:convert';

import 'package:courierdesk/core/documents/backup_codec.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BackupCodec (plain local backup v3)', () {
    test('bill round-trips including commission snapshot', () {
      final bill = Bill(
        id: 'b1',
        billNo: 'CD-2612-0001',
        customerId: 'c1',
        fromName: 'Senthil Kumar',
        fromCity: 'Namakkal',
        fromPhone: '9842011223',
        toName: 'Anand Traders',
        toCity: 'Chennai',
        toPhone: '9841022110',
        actualPaise: 185000,
        paidPaise: 100000,
        bookingDate: DateTime(2026, 12, 1),
        submittedAt: DateTime(2026, 12, 1, 10, 30),
        source: 'PC-4',
        account: 'CREDIT',
        paymentMethod: 'UPI',
        trackingStatus: ShipmentStatus.inTransit,
        awb: 'AWB1',
        weightGrams: 2500,
        remarks: 'Handle with care',
        commissionRateBp: 2500,
      );
      final restored = BackupCodec.billFromJson(BackupCodec.billToJson(bill));
      expect(restored.id, bill.id);
      expect(restored.billNo, bill.billNo);
      expect(restored.actualPaise, 185000);
      expect(restored.paidPaise, 100000);
      expect(restored.trackingStatus, ShipmentStatus.inTransit);
      expect(restored.awb, 'AWB1');
      expect(restored.weightGrams, 2500);
      expect(restored.commissionRateBp, 2500);
      expect(restored.bookingDate, bill.bookingDate);
    });

    test('v1 bill JSON without commission snapshot restores as null', () {
      final restored = BackupCodec.billFromJson({
        'id': 'b-old',
        'billNo': 'CD-2611-0009',
        'customerId': 'c1',
        'fromName': 'Old Sender',
        'fromCity': 'Namakkal',
        'fromPhone': '1',
        'toName': 'Receiver',
        'toCity': 'Salem',
        'toPhone': '2',
        'actualPaise': 5000,
        'paidPaise': 0,
        'bookingDate': DateTime(2026, 11, 1).toIso8601String(),
        'submittedAt': DateTime(2026, 11, 1).toIso8601String(),
        'source': 'Branch',
        'account': 'CASH',
        'paymentMethod': 'Wallet',
        'trackingStatus': 'booked',
        'awb': null,
        'weightGrams': null,
        'remarks': '',
      });
      expect(restored.commissionRateBp, isNull);
      expect(restored.paymentStatus, PaymentStatus.unpaid);
    });

    test('payment, customer, expense and complaint round-trip', () {
      final payment = BillPayment(
        id: 'p1',
        billId: 'b1',
        amountPaise: 100000,
        method: 'UPI',
        paidAt: DateTime(2026, 12, 1, 10, 30),
        note: 'GPay',
      );
      final p = BackupCodec.paymentFromJson(BackupCodec.paymentToJson(payment));
      expect(p.billId, 'b1');
      expect(p.amountPaise, 100000);
      expect(p.method, 'UPI');
      expect(p.paidAt, payment.paidAt);

      final customer = Customer(
        id: 'c1',
        name: 'Senthil Kumar',
        phone: '9842011223',
        city: 'Namakkal',
        account: 'CREDIT',
        outstandingPaise: 85000,
        billCount: 3,
        lastBooking: DateTime(2026, 12, 1),
        notes: 'Regular',
      );
      final c = BackupCodec.customerFromJson(
        BackupCodec.customerToJson(customer),
      );
      expect(c.name, customer.name);
      expect(c.outstandingPaise, 85000);
      expect(c.billCount, 3);

      final expense = Expense(
        id: 'e1',
        category: ExpenseCategory.fuel,
        amountPaise: 50000,
        spentAt: DateTime(2026, 12, 2),
        method: 'Cash',
        note: 'Diesel',
      );
      final e = BackupCodec.expenseFromJson(BackupCodec.expenseToJson(expense));
      expect(e.category, ExpenseCategory.fuel);
      expect(e.amountPaise, 50000);

      final complaint = Complaint(
        id: 'cm1',
        customerName: 'Anand Traders',
        category: 'Delay',
        description: 'Late delivery',
        priority: ComplaintPriority.high,
        status: ComplaintStatus.open,
        createdAt: DateTime(2026, 12, 3),
        billNo: 'CD-2612-0001',
        trackingId: 'NKL637001',
        followUpAt: DateTime(2026, 12, 5),
      );
      final cm = BackupCodec.complaintFromJson(
        BackupCodec.complaintToJson(complaint),
      );
      expect(cm.priority, ComplaintPriority.high);
      expect(cm.billNo, 'CD-2612-0001');
      expect(cm.trackingId, 'NKL637001');
      expect(cm.followUpAt, complaint.followUpAt);
    });

    test('v3 bulk bill with tracking ID and pending amount round-trips', () {
      final bulk = Bill(
        id: 'b-bulk',
        billNo: 'CD-2612-0042',
        customerId: 'c9',
        fromName: 'Bulk Sender',
        fromCity: 'Namakkal',
        fromPhone: '9842011223',
        toName: '',
        toCity: '',
        toPhone: '',
        actualPaise: 0,
        paidPaise: 5000,
        bookingDate: DateTime(2026, 12, 4),
        submittedAt: DateTime(2026, 12, 4, 9),
        source: 'Branch',
        account: 'CREDIT',
        paymentMethod: 'UPI',
        trackingStatus: ShipmentStatus.booked,
        kind: BillKind.bulk,
        quantity: 12,
        actualKnown: false,
        commissionRateBp: 2500,
      );
      final restored = BackupCodec.billFromJson(BackupCodec.billToJson(bulk));
      expect(restored.kind, BillKind.bulk);
      expect(restored.quantity, 12);
      expect(restored.actualKnown, isFalse);
      expect(restored.bookingCount, 12);
      expect(restored.paymentStatus, PaymentStatus.amountPending);

      final small = Bill(
        id: 'b-small',
        billNo: 'CD-2612-0043',
        customerId: 'c3',
        fromName: 'Small Sender',
        fromCity: 'Namakkal',
        fromPhone: '1',
        toName: 'Receiver',
        toCity: 'Salem',
        toPhone: '2',
        actualPaise: 9000,
        paidPaise: 0,
        bookingDate: DateTime(2026, 12, 4),
        submittedAt: DateTime(2026, 12, 4, 9),
        source: 'Route',
        account: 'CASH',
        paymentMethod: 'Wallet',
        trackingStatus: ShipmentStatus.booked,
        trackingId: 'NKL637001',
      );
      final restoredSmall = BackupCodec.billFromJson(
        BackupCodec.billToJson(small),
      );
      expect(restoredSmall.trackingId, 'NKL637001');
      expect(restoredSmall.kind, BillKind.small);
      expect(restoredSmall.quantity, 1);
      expect(restoredSmall.actualKnown, isTrue);
    });

    test(
      'a v2 bill JSON without v3 fields restores as a small priced bill',
      () {
        final restored = BackupCodec.billFromJson({
          'id': 'b-v2',
          'billNo': 'CD-2612-0007',
          'customerId': 'c1',
          'fromName': 'Legacy Sender',
          'fromCity': 'Namakkal',
          'fromPhone': '1',
          'toName': 'Receiver',
          'toCity': 'Salem',
          'toPhone': '2',
          'actualPaise': 7000,
          'paidPaise': 7000,
          'bookingDate': DateTime(2026, 12, 1).toIso8601String(),
          'submittedAt': DateTime(2026, 12, 1).toIso8601String(),
          'source': 'Branch',
          'account': 'CASH',
          'paymentMethod': 'Wallet',
          'trackingStatus': 'delivered',
          'commissionRateBp': 2500,
        });
        expect(restored.kind, BillKind.small);
        expect(restored.quantity, 1);
        expect(restored.trackingId, isNull);
        expect(restored.actualKnown, isTrue);
        expect(restored.paymentStatus, PaymentStatus.paid);
      },
    );

    test('remittance and invoice round-trip (v5)', () {
      final remittance = Remittance(
        id: 'r1',
        periodStart: DateTime(2026, 12, 1),
        periodEnd: DateTime(2026, 12, 7),
        grossPaise: 1757400,
        commissionPaise: 439350,
        payablePaise: 1318050,
        billCount: 9,
        bookingCount: 82,
        excludedPendingCount: 2,
        note: 'Week 1',
        createdAt: DateTime(2026, 12, 14, 10),
      );
      final r = BackupCodec.remittanceFromJson(
        BackupCodec.remittanceToJson(remittance),
      );
      expect(r.grossPaise, 1757400);
      expect(r.payablePaise, 1318050);
      expect(r.excludedPendingCount, 2);
      expect(r.note, 'Week 1');

      final invoice = Invoice(
        id: 'i1',
        number: 'INV-2026-0001',
        customerId: 'c1',
        customerName: 'Ravi Kumar',
        customerPhone: '9842099887',
        fromDate: DateTime(2026, 12, 1),
        toDate: DateTime(2026, 12, 31),
        subtotalPaise: 185000,
        billCount: 1,
        lines: [
          InvoiceLine(
            billId: 'b1',
            billNo: 'CD-1',
            date: DateTime(2026, 12, 10),
            toName: 'Ravi Kumar',
            toCity: 'Chennai',
            actualPaise: 185000,
            paidPaise: 100000,
          ),
        ],
        createdAt: DateTime(2026, 12, 14, 11),
      );
      final parsed = BackupCodec.invoiceFromJson(
        BackupCodec.invoiceToJson(invoice),
      );
      expect(parsed.number, 'INV-2026-0001');
      expect(parsed.lines.single.actualPaise, 185000);

      // Sync payloads carry linesJson as a string — same invoice parses.
      final syncPayload = BackupCodec.invoiceToJson(invoice);
      syncPayload['linesJson'] = jsonEncode(syncPayload.remove('lines'));
      final fromSync = BackupCodec.invoiceFromJson(syncPayload);
      expect(fromSync.lines.single.billNo, 'CD-1');
      expect(fromSync.customerPhone, '9842099887');
    });

    test('bulk document round-trips its consignee and stage', () {
      final document = BulkDocument(
        id: 'd1',
        billId: 'b-bulk',
        toName: 'Consignee',
        toCity: 'Salem',
        toPhone: '9842099887',
        toPincode: '636001',
        toAddress: '12 Bazaar Street',
        trackingId: 'NKL637042',
        status: ShipmentStatus.inTransit,
        createdAt: DateTime(2026, 12, 2),
        updatedAt: DateTime(2026, 12, 4),
      );
      final restored = BackupCodec.bulkDocumentFromJson(
        BackupCodec.bulkDocumentToJson(document),
      );
      expect(restored.billId, 'b-bulk');
      expect(restored.toCity, 'Salem');
      expect(restored.trackingId, 'NKL637042');
      expect(restored.status, ShipmentStatus.inTransit);
      expect(restored.updatedAt, document.updatedAt);
    });
  });
}
