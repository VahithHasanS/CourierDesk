import 'package:courierdesk/core/documents/bill_pdf.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:flutter_test/flutter_test.dart';

Bill _bill({int paid = 100000}) => Bill(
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
  paidPaise: paid,
  bookingDate: DateTime(2026, 12, 1),
  submittedAt: DateTime(2026, 12, 1, 10, 30),
  source: 'Branch',
  account: 'CREDIT',
  paymentMethod: 'UPI',
  trackingStatus: ShipmentStatus.booked,
  awb: 'AWB123',
  weightGrams: 2500,
  commissionRateBp: 2500,
);

void main() {
  group('BillPdf (A5 portrait, ADR-015)', () {
    test('generates a valid one-page bill PDF', () async {
      final bytes = await BillPdf.buildBill(
        bill: _bill(),
        businessName: 'PC-4 Courier Desk',
        payments: [
          BillPayment(
            id: 'p1',
            billId: 'b1',
            amountPaise: 100000,
            method: 'UPI',
            paidAt: DateTime(2026, 12, 1, 10, 30),
          ),
        ],
      );
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
      expect(bytes.length, greaterThan(2000));
    });

    test('generates unpaid and statement PDFs', () async {
      final billBytes = await BillPdf.buildBill(
        bill: _bill(paid: 0),
        businessName: 'PC-4 Courier Desk',
      );
      expect(String.fromCharCodes(billBytes.take(4)), '%PDF');

      final statementBytes = await BillPdf.buildStatement(
        title: 'Customer Dues Statement',
        periodLabel: '07 Dec 2026',
        businessName: 'PC-4 Courier Desk',
        headers: const ['Bill No', 'Customer', 'Balance due'],
        rows: const [
          ['CD-2612-0001', 'Senthil Kumar', 'Rs. 850'],
        ],
        totalLabel: 'Total due',
        totalText: 'Rs. 850',
      );
      expect(String.fromCharCodes(statementBytes.take(4)), '%PDF');
      expect(statementBytes.length, greaterThan(1500));
    });

    test('remittance statement and invoice PDFs generate', () async {
      final remittanceBytes = await BillPdf.buildRemittanceStatement(
        businessName: 'PC-4 Courier Desk',
        remittance: Remittance(
          id: 'r1',
          periodStart: DateTime(2026, 12, 1),
          periodEnd: DateTime(2026, 12, 7),
          grossPaise: 1757400,
          commissionPaise: 439350,
          payablePaise: 1318050,
          billCount: 9,
          bookingCount: 82,
          excludedPendingCount: 1,
          createdAt: DateTime(2026, 12, 8),
        ),
      );
      expect(String.fromCharCodes(remittanceBytes.take(4)), '%PDF');
      expect(remittanceBytes.length, greaterThan(1500));

      final invoiceBytes = await BillPdf.buildInvoice(
        businessName: 'PC-4 Courier Desk',
        invoice: Invoice(
          id: 'i1',
          number: 'INV-2026-0001',
          customerId: 'c1',
          customerName: 'Ravi Kumar',
          customerPhone: '9842099887',
          fromDate: DateTime(2026, 12, 1),
          toDate: DateTime(2026, 12, 31),
          subtotalPaise: 235000,
          billCount: 2,
          excludedPendingCount: 1,
          lines: [
            InvoiceLine(
              billId: 'b1',
              billNo: 'CD-1',
              date: DateTime(2026, 12, 3),
              toName: 'Meena',
              toCity: 'Chennai',
              actualPaise: 185000,
              paidPaise: 100000,
            ),
            InvoiceLine(
              billId: 'b2',
              billNo: 'CD-2',
              date: DateTime(2026, 12, 12),
              toName: 'Karthik',
              toCity: 'Salem',
              actualPaise: 50000,
              paidPaise: 50000,
            ),
          ],
          createdAt: DateTime(2026, 12, 31),
        ),
      );
      expect(String.fromCharCodes(invoiceBytes.take(4)), '%PDF');
      expect(invoiceBytes.length, greaterThan(2000));
    });

    test('rupees formatting uses Rs. with Indian grouping', () {
      expect(BillPdf.rupees(185000), 'Rs. 1,850');
      expect(BillPdf.rupees(185050), 'Rs. 1,850.50');
      expect(BillPdf.rupees(0), 'Rs. 0');
    });

    test('a small bill with a Tracking ID still renders', () async {
      final bytes = await BillPdf.buildBill(
        bill: _bill().copyWith(trackingId: 'NKL637001'),
        businessName: 'PC-4 Courier Desk',
      );
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
      expect(bytes.length, greaterThan(2000));
    });

    test(
      'a bulk receipt with documents and a pending amount renders',
      () async {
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
          quantity: 3,
          actualKnown: false,
          commissionRateBp: 2500,
        );
        final bytes = await BillPdf.buildBulkReceipt(
          bill: bulk,
          businessName: 'PC-4 Courier Desk',
          documents: [
            BulkDocument(
              id: 'd1',
              billId: 'b-bulk',
              toName: 'Consignee One',
              toCity: 'Salem',
              trackingId: 'NKL637042',
              status: ShipmentStatus.delivered,
              createdAt: DateTime(2026, 12, 2),
              updatedAt: DateTime(2026, 12, 4),
            ),
          ],
          payments: [
            BillPayment(
              id: 'p1',
              billId: 'b-bulk',
              amountPaise: 5000,
              method: 'UPI',
              paidAt: DateTime(2026, 12, 4, 9),
            ),
          ],
        );
        expect(String.fromCharCodes(bytes.take(4)), '%PDF');
        expect(bytes.length, greaterThan(2000));
      },
    );
  });
}
