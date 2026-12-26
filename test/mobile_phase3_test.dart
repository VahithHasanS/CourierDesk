import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/core/utils/money.dart';
import 'package:courierdesk/features/bills/presentation/invoices_view.dart';
import 'package:courierdesk/features/complaints/presentation/complaints_screen.dart';
import 'package:courierdesk/features/money/presentation/remittance_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mobile Phase 3: Money → Remittance, Bills → Invoices, and the complaint
/// sheet's customer autocomplete + raise-from-bill prefill.
void main() {
  Bill bill({
    required String id,
    required String customerId,
    int actual = 100000,
    int paid = 0,
    bool actualKnown = true,
    DateTime? date,
    String? awb,
    String? trackingId,
  }) {
    final booked = date ?? DateTime.now();
    return Bill(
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
      bookingDate: booked,
      submittedAt: booked,
      source: 'Branch',
      account: 'CREDIT',
      paymentMethod: 'UPI',
      trackingStatus: ShipmentStatus.booked,
      actualKnown: actualKnown,
      awb: awb,
      trackingId: trackingId,
      commissionRateBp: 2500,
    );
  }

  Customer customer(String id, String name) => Customer(
    id: id,
    name: name,
    phone: '9842099887',
    city: 'Chennai',
    account: 'CREDIT',
    outstandingPaise: 0,
    billCount: 0,
    lastBooking: DateTime.now(),
  );

  Future<ProviderContainer> pumpView(
    WidgetTester tester,
    Widget view, {
    Size size = const Size(400, 850),
    double textScale = 1,
  }) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      'commission_rate_bp': 2500,
    });
    final preferences = await SharedPreferences.getInstance();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(AppPreferences(preferences)),
        initialCustomersProvider.overrideWithValue([
          customer('c1', 'Ravi Kumar'),
          customer('c2', 'Meena S'),
        ]),
        initialBillsProvider.overrideWithValue([
          bill(
            id: 'b1',
            customerId: 'c1',
            actual: 185000,
            paid: 100000,
            awb: 'AWB123',
            trackingId: 'NKL637001',
          ),
          bill(id: 'b2', customerId: 'c1', actual: 50000, paid: 50000),
          bill(id: 'b3', customerId: 'c1', actualKnown: false),
          bill(id: 'b4', customerId: 'c2', actual: 70000),
        ]),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(
            const ThemeSettings(density: AppDensity.comfortable),
            Brightness.light,
          ),
          home: Scaffold(body: view),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    return container;
  }

  group('mobile remittance', () {
    testWidgets('preview creates a frozen statement', (tester) async {
      final container = await pumpView(
        tester,
        const SingleChildScrollView(child: RemittanceView()),
      );
      expect(find.textContaining('Preview ·'), findsOneWidget);
      await tester.tap(find.text('Create statement'));
      await tester.pump();
      final saved = container.read(remittancesProvider);
      expect(saved, hasLength(1));
      // Week window includes today's bills: priced 1850+500+700=3050 gross,
      // 25% commission 762.50 → 763 (per-bill rounding), payable 2287.
      expect(saved.single.grossPaise, 305000);
      expect(saved.single.billCount, 3);
      expect(saved.single.excludedPendingCount, 1);
    });

    testWidgets('no overflow at 320 px / 2.0', (tester) async {
      await pumpView(
        tester,
        const SingleChildScrollView(child: RemittanceView()),
        size: const Size(320, 568),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('mobile invoices', () {
    testWidgets('pick customer, preview, issue with INV number', (
      tester,
    ) async {
      final container = await pumpView(tester, const InvoicesMobileView());
      await tester.tap(find.text('Select customer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('RAVI KUMAR').last);
      await tester.pumpAndSettle();
      expect(find.text('Priced bills'), findsOneWidget);
      expect(find.text(Money.format(235000)), findsWidgets);

      await tester.tap(find.text('Create invoice'));
      await tester.pump();
      final issued = container.read(invoicesProvider);
      expect(issued, hasLength(1));
      expect(issued.single.number, matches(RegExp(r'INV-\d{4}-0001')));
      expect(issued.single.subtotalPaise, 235000);
      expect(issued.single.lines, hasLength(2));
    });

    testWidgets('no overflow at 320 px / 2.0', (tester) async {
      await pumpView(
        tester,
        const InvoicesMobileView(),
        size: const Size(320, 568),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('complaint sheet upgrades', () {
    testWidgets('raise-from-bill prefills and autocomplete picks', (
      tester,
    ) async {
      final container = await pumpView(
        tester,
        Builder(
          builder: (context) => Consumer(
            builder: (context, ref, _) => Center(
              child: FilledButton(
                onPressed: () => showComplaintSheetForBill(
                  context,
                  ref,
                  bill(
                    id: 'b1',
                    customerId: 'c1',
                    actual: 185000,
                    awb: 'AWB123',
                    trackingId: 'NKL637001',
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Prefilled from the bill: customer (consignee), bill no, facts seed.
      expect(find.text('CONSIGNEE B1'), findsOneWidget);
      final fields = find.byType(TextFormField);
      expect(fields, findsNWidgets(4));
      // Tracking field (3rd) prefilled from the bill.
      expect(
        tester.widget<TextFormField>(fields.at(2)).controller!.text,
        'NKL637001',
      );
      // AWB is hidden from the UI by request: only the tracking id seeds
      // the complaint description.
      expect(find.textContaining('AWB123'), findsNothing);
      expect(find.textContaining('NKL637001'), findsWidgets);

      // Autocomplete: clear and type Meena's name fragment.
      await tester.enterText(fields.first, 'mee');
      await tester.pumpAndSettle();
      expect(find.text('MEENA S'), findsWidgets);
      await tester.tap(find.text('MEENA S').last);
      await tester.pumpAndSettle();

      // Manual override of the tracking id is saved as typed.
      await tester.enterText(fields.at(2), 'NKL000111');
      await tester.pump();
      await tester.enterText(fields.last, 'Parcel arrived late');
      await tester.pump();
      await tester.tap(find.text('Save complaint'));
      await tester.pumpAndSettle();

      final saved = container.read(complaintsProvider);
      expect(saved, hasLength(1));
      expect(
        saved.single.customerName,
        'MEENA S',
      ); // new entries are saved in capitals
      expect(saved.single.billNo, 'CD-b1');
      expect(saved.single.trackingId, 'NKL000111');
    });
  });
}
