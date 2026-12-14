import 'package:courierdesk/core/database/app_database.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Waits until [condition] holds (controller writes are fire-and-forget).
Future<void> untilTrue(Future<bool> Function() condition) async {
  final deadline = DateTime.now().add(const Duration(seconds: 5));
  while (DateTime.now().isBefore(deadline)) {
    if (await condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  fail('condition not met within timeout');
}

void main() {
  group('Drift persistence', () {
    late AppDatabase db;
    late ProviderContainer container;

    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      db = AppDatabase(NativeDatabase.memory());
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appPreferencesProvider.overrideWithValue(AppPreferences(preferences)),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test(
      'bills survive register, payment and clear via the database',
      () async {
        final bill = container
            .read(billsProvider.notifier)
            .register(
              fromName: 'Test Sender',
              fromCity: 'Namakkal',
              fromPhone: '9842011223',
              toName: 'Test Receiver',
              toCity: 'Chennai',
              toPhone: '9841022110',
              actualPaise: 185000,
              paidPaise: 100000,
              source: 'PC-4',
              account: 'CREDIT',
              paymentMethod: 'UPI',
              awb: 'AWB1',
              weightGrams: 2500,
            );

        await untilTrue(() async => (await db.loadBills()).isNotEmpty);
        final loaded = await db.loadBills();
        expect(loaded, hasLength(1));
        expect(loaded.single.billNo, bill.billNo);
        expect(loaded.single.actualPaise, 185000);
        expect(loaded.single.paidPaise, 100000);
        expect(loaded.single.trackingStatus, ShipmentStatus.booked);
        expect(loaded.single.awb, 'AWB1');
        expect(loaded.single.weightGrams, 2500);
        // Commission snapshot (ADR-014): default 25% at booking time.
        expect(loaded.single.commissionRateBp, 2500);

        // Ledger: the initial payment is an auditable row.
        await untilTrue(() async => (await db.loadPayments()).isNotEmpty);
        final opening = (await db.loadPayments()).single;
        expect(opening.billId, bill.id);
        expect(opening.amountPaise, 100000);
        expect(opening.method, 'UPI');

        container
            .read(billsProvider.notifier)
            .recordPayment(bill.id, 85000, 'UPI');
        await untilTrue(
          () async => (await db.loadBills()).single.paidPaise == 185000,
        );
        // Ledger holds opening + this payment; bill total derives from it.
        expect(await db.loadPayments(), hasLength(2));
        final ledgerTotal = (await db.loadPayments()).fold<int>(
          0,
          (sum, p) => sum + p.amountPaise,
        );
        expect(ledgerTotal, (await db.loadBills()).single.paidPaise);

        container.read(billsProvider.notifier).clearAll();
        await untilTrue(() async => (await db.loadBills()).isEmpty);
        await untilTrue(() async => (await db.loadPayments()).isEmpty);
      },
    );

    test('bulk bills and completed documents persist and cascade', () async {
      final bill = container
          .read(billsProvider.notifier)
          .register(
            fromName: 'Bulk Sender',
            fromCity: 'Namakkal',
            fromPhone: '9842011223',
            toName: '',
            toCity: '',
            toPhone: '',
            actualPaise: 0,
            paidPaise: 5000,
            source: 'Branch',
            account: 'CREDIT',
            paymentMethod: 'UPI',
            kind: BillKind.bulk,
            quantity: 8,
            actualKnown: false,
          );

      await untilTrue(() async => (await db.loadBills()).isNotEmpty);
      final loaded = (await db.loadBills()).single;
      expect(loaded.kind, BillKind.bulk);
      expect(loaded.quantity, 8);
      expect(loaded.actualKnown, isFalse);
      expect(loaded.bookingCount, 8);
      expect(loaded.paymentStatus, PaymentStatus.amountPending);

      final document = BulkDocument(
        id: 'd-test',
        billId: bill.id,
        toName: 'Consignee',
        toCity: 'Salem',
        toPhone: '9842099887',
        trackingId: 'NKL637001',
        status: ShipmentStatus.booked,
        createdAt: DateTime(2026, 12, 2),
        updatedAt: DateTime(2026, 12, 2),
      );
      container.read(bulkDocumentsProvider.notifier).add(document);
      await untilTrue(() async => (await db.loadBulkDocuments()).isNotEmpty);
      expect((await db.loadBulkDocuments()).single.trackingId, 'NKL637001');

      container
          .read(bulkDocumentsProvider.notifier)
          .update(document.copyWith(status: ShipmentStatus.delivered));
      await untilTrue(
        () async =>
            (await db.loadBulkDocuments()).single.status ==
            ShipmentStatus.delivered,
      );

      // Clearing bills removes their documents too — no orphans.
      container.read(billsProvider.notifier).clearAll();
      await untilTrue(() async => (await db.loadBills()).isEmpty);
      await untilTrue(() async => (await db.loadBulkDocuments()).isEmpty);
    });

    test('setting the amount on a pending CREDIT bill persists', () async {
      final bill = container
          .read(billsProvider.notifier)
          .register(
            fromName: 'Pending Payer',
            fromCity: 'Namakkal',
            fromPhone: '1',
            toName: '',
            toCity: '',
            toPhone: '',
            actualPaise: 0,
            paidPaise: 1000,
            source: 'Branch',
            account: 'CREDIT',
            paymentMethod: 'Wallet',
            kind: BillKind.bulk,
            quantity: 2,
            actualKnown: false,
          );
      await untilTrue(() async => (await db.loadBills()).isNotEmpty);

      container.read(billsProvider.notifier).setAmount(bill.id, 12000);
      await untilTrue(() async => (await db.loadBills()).single.actualKnown);
      final loaded = (await db.loadBills()).single;
      expect(loaded.actualPaise, 12000);
      expect(loaded.actualKnown, isTrue);
      expect(loaded.commissionRateBp, 2500);
      expect(loaded.paymentStatus, PaymentStatus.pending);
    });

    test('customers, expenses and complaints round-trip', () async {
      final customer = container
          .read(customersProvider.notifier)
          .add(name: 'Persist Me', phone: '9000000000', city: 'Erode');
      container
          .read(expensesProvider.notifier)
          .add(
            Expense(
              id: 'e-test',
              category: ExpenseCategory.fuel,
              amountPaise: 50000,
              spentAt: DateTime(2026, 12, 1),
              method: 'Cash',
              note: 'Diesel',
            ),
          );
      container
          .read(complaintsProvider.notifier)
          .add(
            Complaint(
              id: 'cm-test',
              customerName: 'Persist Me',
              category: 'Delay',
              description: 'Late parcel',
              priority: ComplaintPriority.high,
              status: ComplaintStatus.open,
              createdAt: DateTime(2026, 12, 1),
            ),
          );

      await untilTrue(() async => (await db.loadCustomers()).isNotEmpty);
      await untilTrue(() async => (await db.loadExpenses()).isNotEmpty);
      await untilTrue(() async => (await db.loadComplaints()).isNotEmpty);

      expect((await db.loadCustomers()).single.id, customer.id);
      final expense = (await db.loadExpenses()).single;
      expect(expense.category, ExpenseCategory.fuel);
      expect(expense.amountPaise, 50000);
      final complaint = (await db.loadComplaints()).single;
      expect(complaint.priority, ComplaintPriority.high);
      expect(complaint.status, ComplaintStatus.open);

      await db.deleteAllData();
      expect(await db.loadCustomers(), isEmpty);
      expect(await db.loadExpenses(), isEmpty);
      expect(await db.loadComplaints(), isEmpty);
    });

    test('remittances and invoices persist via controllers', () async {
      final remittance = Remittance(
        id: 'r1',
        periodStart: DateTime(2026, 12, 1),
        periodEnd: DateTime(2026, 12, 7),
        grossPaise: 100000,
        commissionPaise: 25000,
        payablePaise: 75000,
        billCount: 2,
        bookingCount: 2,
        createdAt: DateTime(2026, 12, 14),
      );
      final invoice = Invoice(
        id: 'i1',
        number: 'INV-2026-0001',
        customerId: 'c1',
        customerName: 'Ravi Kumar',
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
            paidPaise: 0,
          ),
        ],
        createdAt: DateTime(2026, 12, 14),
      );

      container.read(remittancesProvider.notifier).add(remittance);
      container.read(invoicesProvider.notifier).add(invoice);
      await untilTrue(() async => (await db.loadRemittances()).length == 1);
      await untilTrue(() async => (await db.loadInvoices()).length == 1);
      expect(container.read(remittancesProvider).single.id, 'r1');
      expect((await db.loadInvoices()).single.lines.single.billNo, 'CD-1');

      container.read(invoicesProvider.notifier).remove('i1');
      await untilTrue(() async => (await db.loadInvoices()).isEmpty);
      expect(container.read(invoicesProvider), isEmpty);

      container.read(remittancesProvider.notifier).replaceAll(const []);
      await untilTrue(() async => (await db.loadRemittances()).isEmpty);
    });

    test('replaceAllBills swaps the whole table (restore path)', () async {
      final bill = container
          .read(billsProvider.notifier)
          .register(
            fromName: 'A',
            fromCity: 'Namakkal',
            fromPhone: '1',
            toName: 'B',
            toCity: 'Salem',
            toPhone: '2',
            actualPaise: 100,
            paidPaise: 0,
            source: 'Branch',
            account: 'CASH',
            paymentMethod: 'Wallet',
          );
      await untilTrue(() async => (await db.loadBills()).isNotEmpty);

      container.read(billsProvider.notifier).replaceAll(const []);
      await untilTrue(() async => (await db.loadBills()).isEmpty);

      container.read(billsProvider.notifier).replaceAll([bill]);
      await untilTrue(() async => (await db.loadBills()).isNotEmpty);
      expect((await db.loadBills()).single.id, bill.id);
    });
  });
}
