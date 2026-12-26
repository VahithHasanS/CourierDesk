import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/documents/invoice_issue.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/features/customers/presentation/customer_edit.dart';
import 'package:courierdesk/features/reports/presentation/reports_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Regression coverage for the seven client batch requests (2026-12-26):
/// customer edit/delete choices, Today/Custom invoices for every customer,
/// and the custom date range on Reports. Messaging, uppercase and phone
/// redirects are covered by test/core/whatsapp_test.dart.
void main() {
  final now = DateTime(2026, 12, 26, 11);

  Customer customer(String id, String name) => Customer(
    id: id,
    name: name,
    phone: '9842011223',
    city: 'Namakkal',
    account: 'CASH',
    outstandingPaise: 0,
    billCount: 0,
    lastBooking: now,
  );

  Bill bill(
    String id, {
    required String customerId,
    required String fromName,
    DateTime? date,
  }) {
    final at = date ?? now;
    return Bill(
      id: id,
      billNo: 'CD-$id',
      customerId: customerId,
      fromName: fromName,
      fromCity: 'Namakkal',
      fromPhone: '9842011223',
      toName: 'Shajahan',
      toCity: 'Salem',
      toPhone: '9842099887',
      actualPaise: 100000,
      paidPaise: 0,
      bookingDate: at,
      submittedAt: at,
      source: 'Branch',
      account: 'CASH',
      paymentMethod: 'Wallet',
      trackingStatus: ShipmentStatus.booked,
      commissionRateBp: 2500,
    );
  }

  Future<ProviderContainer> containerWith({
    required List<Customer> customers,
    required List<Bill> bills,
  }) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      'commission_rate_bp': 2500,
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
        initialCustomersProvider.overrideWithValue(customers),
        initialBillsProvider.overrideWithValue(bills),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<WidgetTester> pumpWith(
    WidgetTester tester,
    ProviderContainer container,
    Widget child, {
    Size size = const Size(400, 850),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(
            const ThemeSettings(density: AppDensity.comfortable),
            Brightness.light,
          ),
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    return tester;
  }

  group('customer edit and delete choices', () {
    test('delete customer only keeps every bill and its history', () async {
      final c = customer('c1', 'Zarira');
      final b1 = bill('b1', customerId: 'c1', fromName: 'Zarira');
      final b2 = bill('b2', customerId: 'c1', fromName: 'Zarira');
      final other = bill('b3', customerId: 'c2', fromName: 'Meena');
      final container = await containerWith(
        customers: [c, customer('c2', 'Meena')],
        bills: [b1, b2, other],
      );

      await container
          .read(customersProvider.notifier)
          .delete('c1', deleteBills: false);
      expect(container.read(customersProvider).map((e) => e.id), ['c2']);
      expect(container.read(billsProvider).map((e) => e.id), [
        'b1',
        'b2',
        'b3',
      ]);
    });

    test(
      'delete customer with bills removes linked bills by id or name',
      () async {
        final c = customer('c1', 'Zarira');
        final byId = bill('b1', customerId: 'c1', fromName: 'PC-4 Desk');
        final byName = bill('b2', customerId: 'c4', fromName: '  zarira ');
        final other = bill('b3', customerId: 'c2', fromName: 'Meena');
        final container = await containerWith(
          customers: [c, customer('c2', 'Meena')],
          bills: [byId, byName, other],
        );

        await container
            .read(customersProvider.notifier)
            .delete('c1', deleteBills: true);
        expect(container.read(customersProvider).map((e) => e.id), ['c2']);
        expect(container.read(billsProvider).map((e) => e.id), ['b3']);
      },
    );

    testWidgets(
      'delete dialog offers both choices and executes the selected one',
      (tester) async {
        final c = customer('c1', 'Zarira');
        final b = bill('b1', customerId: 'c1', fromName: 'Zarira');
        final container = await containerWith(
          customers: [c, customer('c2', 'Meena')],
          bills: [b],
        );
        await pumpWith(
          tester,
          container,
          Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () async {
                final mode = await confirmDeleteCustomer(context, ref, c);
                if (mode == null) return;
                await ref
                    .read(customersProvider.notifier)
                    .delete(
                      c.id,
                      deleteBills: mode == CustomerDeleteMode.withBills,
                    );
              },
              child: const Text('Delete'),
            ),
          ),
        );

        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        expect(find.text('Delete customer?'), findsOneWidget);
        expect(find.text('Delete customer only'), findsOneWidget);
        expect(find.text('Delete customer + 1 bill'), findsOneWidget);

        await tester.tap(find.text('Delete customer only'));
        await tester.pumpAndSettle();
        expect(container.read(customersProvider).map((e) => e.id), ['c2']);
        expect(container.read(billsProvider), hasLength(1));
      },
    );

    testWidgets(
      'edit sheet saves uppercase name without changing unrelated rows',
      (tester) async {
        final c = customer('c1', 'Zarira');
        final container = await containerWith(
          customers: [c, customer('c2', 'Meena')],
          bills: const [],
        );
        await pumpWith(
          tester,
          container,
          Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => showEditCustomerSheet(context, ref, c),
              child: const Text('Edit'),
            ),
          ),
        );

        await tester.tap(find.text('Edit'));
        await tester.pumpAndSettle();
        expect(find.text('Edit customer'), findsOneWidget);
        await tester.enterText(
          find.byType(TextFormField).first,
          'zarira travels',
        );
        await tester.tap(find.text('Save changes'));
        await tester.pumpAndSettle();

        expect(
          container
              .read(customersProvider)
              .firstWhere((e) => e.id == 'c1')
              .name,
          'ZARIRA TRAVELS',
        );
        expect(container.read(customersProvider).last.name, 'Meena');
      },
    );
  });

  group('daily and custom invoices for all customers', () {
    test('picker lists every customer, including those with no bills', () {
      final all = [
        customer('c1', 'Zarira'),
        customer('c2', 'Meena'),
        customer('c3', 'No Bills Yet'),
      ];
      expect(invoiceCustomers(all).map((e) => e.name), [
        'Meena',
        'No Bills Yet',
        'Zarira',
      ]);
    });

    test('Today and custom ranges are inclusive', () {
      final today = invoiceRange(InvoicePeriod.today, null, now);
      expect(today.from, DateTime(2026, 12, 26));
      expect(today.to, DateTime(2026, 12, 26));

      final range = invoiceRange(
        InvoicePeriod.custom,
        DateTimeRange(
          start: DateTime(2026, 12, 20),
          end: DateTime(2026, 12, 24),
        ),
        now,
      );
      expect(range.from, DateTime(2026, 12, 20));
      expect(range.to, DateTime(2026, 12, 24));
    });

    test(
      'invoice matches bills by customer id or case-insensitive sender name',
      () {
        final c = customer('c1', 'Zarira');
        final bills = [
          bill('b1', customerId: 'c1', fromName: 'PC-4 Desk'),
          bill('b2', customerId: 'c9', fromName: '  zarira '),
          bill('b3', customerId: 'c2', fromName: 'Meena'),
        ];
        final draft = buildInvoiceDraft(
          c,
          bills,
          const [],
          period: InvoicePeriod.today,
          id: 'inv-preview',
          now: now,
        );
        expect(draft, isNotNull);
        expect(draft!.lines.map((l) => l.billId), ['b1', 'b2']);
        expect(draft.subtotalPaise, 200000);
      },
    );

    test('custom invoice range excludes bills outside the chosen dates', () {
      final c = customer('c1', 'Zarira');
      final bills = [
        bill(
          'b1',
          customerId: 'c1',
          fromName: 'Zarira',
          date: DateTime(2026, 12, 20),
        ),
        bill(
          'b2',
          customerId: 'c1',
          fromName: 'Zarira',
          date: DateTime(2026, 12, 24),
        ),
        bill(
          'b3',
          customerId: 'c1',
          fromName: 'Zarira',
          date: DateTime(2026, 12, 25),
        ),
      ];
      final draft = buildInvoiceDraft(
        c,
        bills,
        const [],
        period: InvoicePeriod.custom,
        customRange: DateTimeRange(
          start: DateTime(2026, 12, 20),
          end: DateTime(2026, 12, 24),
        ),
        id: 'inv-preview',
        now: now,
      );
      expect(draft!.lines.map((l) => l.billId), ['b1', 'b2']);
    });
  });

  group('reports custom date range', () {
    testWidgets('choosing a custom range updates the report period label', (
      tester,
    ) async {
      final container = await containerWith(
        customers: [customer('c1', 'Zarira')],
        bills: [
          bill(
            'b1',
            customerId: 'c1',
            fromName: 'Zarira',
            date: DateTime(2026, 12, 5),
          ),
          bill(
            'b2',
            customerId: 'c1',
            fromName: 'Zarira',
            date: DateTime(2026, 12, 26),
          ),
          bill(
            'b0',
            customerId: 'c1',
            fromName: 'Zarira',
            date: DateTime(2026, 11, 30),
          ),
        ],
      );
      await pumpWith(
        tester,
        container,
        const ReportsScreen(),
        size: const Size(900, 1400),
      );

      await tester.ensureVisible(find.text('Custom'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Custom'));
      await tester.pumpAndSettle();
      expect(find.text('Choose report dates'), findsOneWidget);
      // First tap picks the range start, second picks the range end.
      await tester.tap(find.text('5').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('26').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('05 Dec 2026 – 26 Dec 2026'), findsWidgets);
      expect(
        find.text(
          'Gross bookings ₹2,000 · 2 bookings (2 bills) · 0% collected',
        ),
        findsOneWidget,
      );
    });
  });
}
