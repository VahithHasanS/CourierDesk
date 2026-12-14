import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/core/utils/money.dart';
import 'package:courierdesk/features/desktop/remittance/remittances_desktop_workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The remittance workspace previews a period live, then freezes it:
/// the saved statement must not move when bills change afterwards.
void main() {
  Bill bill({
    required String id,
    int actual = 100000,
    int paid = 0,
    bool actualKnown = true,
    DateTime? date,
  }) {
    final booked = date ?? DateTime.now();
    return Bill(
      id: id,
      billNo: 'CD-$id',
      customerId: 'c$id',
      fromName: 'PC-4 Desk',
      fromCity: 'NAMAKKAL',
      fromPhone: '9842011223',
      toName: 'Customer $id',
      toCity: 'Chennai',
      toPhone: '9842099887',
      actualPaise: actual,
      paidPaise: paid,
      bookingDate: booked,
      submittedAt: booked,
      source: 'Branch',
      account: 'CASH',
      paymentMethod: 'UPI',
      trackingStatus: ShipmentStatus.booked,
      actualKnown: actualKnown,
      commissionRateBp: 2500,
    );
  }

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    List<Bill>? bills,
    Size size = const Size(1500, 950),
    double textScale = 1,
  }) async {
    SharedPreferences.setMockInitialValues({'commission_rate_bp': 2500});
    final appPrefs = AppPreferences(await SharedPreferences.getInstance());
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(appPrefs),
        initialBillsProvider.overrideWithValue(
          bills ??
              [
                bill(id: 'b1', actual: 100000, paid: 40000),
                bill(id: 'b2', actual: 50000, paid: 50000),
                bill(id: 'b3', actual: 9000, actualKnown: false),
              ],
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: withDesktopTheme(
            buildAppTheme(
              const ThemeSettings(density: AppDensity.compact),
              Brightness.light,
            ),
            density: AppDensity.compact,
          ),
          home: const Scaffold(body: RemittancesDesktopWorkspace()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    return container;
  }

  testWidgets('preview shows the week payable with pending excluded', (
    tester,
  ) async {
    await pump(tester);
    // Week preview: gross 1500, commission 375 (25%), payable 1125, 1 excl.
    // (Widget-date dependent week window includes today's bills.)
    expect(find.text('Booked value'), findsOneWidget);
    expect(find.text(Money.format(150000)), findsWidgets);
    expect(find.text('Amt pending'), findsOneWidget);
    expect(find.text('Create statement'), findsOneWidget);
  });

  testWidgets('creating freezes a statement that survives bill changes', (
    tester,
  ) async {
    final container = await pump(tester);
    await tester.tap(find.text('Create statement'));
    await tester.pump();

    final saved = container.read(remittancesProvider);
    expect(saved, hasLength(1));
    expect(saved.single.grossPaise, 150000);
    expect(saved.single.commissionPaise, 37500);
    expect(saved.single.payablePaise, 112500);
    expect(saved.single.excludedPendingCount, 1);
    expect(find.text(Money.format(112500)), findsWidgets);

    // Replacing the bills afterwards does not rewrite the statement.
    container.read(billsProvider.notifier).replaceAll(const []);
    await tester.pump();
    expect(container.read(remittancesProvider).single.payablePaise, 112500);
  });

  testWidgets('no priced bills blocks creation with a message', (tester) async {
    final container = await pump(
      tester,
      bills: [bill(id: 'p1', actualKnown: false)],
    );
    await tester.tap(find.text('Create statement'));
    await tester.pump();
    expect(
      find.text('No priced bills in this period to remit yet.'),
      findsOneWidget,
    );
    expect(container.read(remittancesProvider), isEmpty);
  });

  testWidgets('selecting shows detail; delete asks then removes', (
    tester,
  ) async {
    final container = await pump(tester);
    await tester.tap(find.text('Create statement'));
    await tester.pump();

    await tester.tap(find.text('Print statement'));
    await tester.pump();
    expect(find.text('Payable to courier'), findsOneWidget);

    await tester.tap(find.text('Delete').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot be undone'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(container.read(remittancesProvider), isEmpty);
  });

  testWidgets('no overflow at 900 px with text scale 2.0', (tester) async {
    await pump(tester, size: const Size(900, 700), textScale: 2.0);
    expect(find.byType(RemittancesDesktopWorkspace), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
