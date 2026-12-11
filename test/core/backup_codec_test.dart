import 'package:courierdesk/core/documents/backup_codec.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BackupCodec (plain local backup v2)', () {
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
        followUpAt: DateTime(2026, 12, 5),
      );
      final cm = BackupCodec.complaintFromJson(
        BackupCodec.complaintToJson(complaint),
      );
      expect(cm.priority, ComplaintPriority.high);
      expect(cm.billNo, 'CD-2612-0001');
      expect(cm.followUpAt, complaint.followUpAt);
    });
  });
}
