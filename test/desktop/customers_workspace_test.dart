import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/features/customers/presentation/customer_detail_screen.dart';
import 'package:courierdesk/features/desktop/customers/customers_desktop_workspace.dart';
import 'package:courierdesk/features/desktop/customers/customers_stats_strip.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The customers workspace is the desktop face of the customer book: filters
/// must be exact and the detail must match the mobile analytics view.
void main() {
  Customer customer({
    required String id,
    required String name,
    String phone = '9842099887',
    String city = 'Namakkal',
    String account = 'CASH',
    int due = 0,
    int bills = 0,
  }) => Customer(
    id: id,
    name: name,
    phone: phone,
    city: city,
    account: account,
    outstandingPaise: due,
    billCount: bills,
    lastBooking: DateTime(2026, 12, 9),
  );

  Bill bill({
    required String id,
    required String customerId,
    required DateTime date,
  }) => Bill(
    id: id,
    billNo: 'CD-$id',
    customerId: customerId,
    fromName: 'PC-4 Desk',
    fromCity: 'NAMAKKAL',
    fromPhone: '9842011223',
    toName: 'Customer',
    toCity: 'Chennai',
    toPhone: '9842099887',
    actualPaise: 100000,
    paidPaise: 0,
    bookingDate: date,
    submittedAt: date,
    source: 'Branch',
    account: 'CASH',
    paymentMethod: 'Wallet',
    trackingStatus: ShipmentStatus.booked,
  );

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(1400, 900),
    double textScale = 1,
    bool routed = false,
    List<Bill>? bills,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final appPrefs = AppPreferences(await SharedPreferences.getInstance());

    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(appPrefs),
          if (bills != null) initialBillsProvider.overrideWithValue(bills),
          initialCustomersProvider.overrideWithValue([
            customer(
              id: 'c1',
              name: 'Ravi Kumar',
              due: 185000,
              bills: 3,
              account: 'CREDIT',
            ),
            customer(
              id: 'c2',
              name: 'Meena S',
              phone: '9000000002',
              city: 'Salem',
              bills: 1,
            ),
            customer(
              id: 'c3',
              name: 'Karthik R',
              phone: '9000000003',
              city: 'Chennai',
              account: 'CREDIT',
              bills: 2,
            ),
          ]),
        ],
        child: routed
            ? MaterialApp.router(
                theme: withDesktopTheme(
                  buildAppTheme(
                    const ThemeSettings(density: AppDensity.compact),
                    Brightness.light,
                  ),
                  density: AppDensity.compact,
                ),
                routerConfig: GoRouter(
                  routes: [
                    GoRoute(
                      path: '/',
                      builder: (context, state) =>
                          const Scaffold(body: CustomersDesktopWorkspace()),
                    ),
                    GoRoute(
                      path: '/customers/:id',
                      builder: (context, state) => CustomerDetailScreen(
                        customerId: state.pathParameters['id'] ?? '',
                      ),
                    ),
                  ],
                ),
              )
            : MaterialApp(
                theme: withDesktopTheme(
                  buildAppTheme(
                    const ThemeSettings(density: AppDensity.compact),
                    Brightness.light,
                  ),
                  density: AppDensity.compact,
                ),
                home: const Scaffold(body: CustomersDesktopWorkspace()),
              ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('lists customers with their dues', (tester) async {
    await pump(tester);
    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('Meena S'), findsOneWidget);
    expect(find.text('Karthik R'), findsOneWidget);
    expect(find.textContaining('3 customers'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search matches name, phone and city', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'salem');
    await tester.pump();
    expect(find.text('Meena S'), findsOneWidget);
    expect(find.text('Ravi Kumar'), findsNothing);

    await tester.enterText(find.byType(TextField), '9000000003');
    await tester.pump();
    expect(find.text('Karthik R'), findsOneWidget);
    expect(find.text('Meena S'), findsNothing);
  });

  testWidgets('account and dues filters combine', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Credit'));
    await tester.pump();
    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('Karthik R'), findsOneWidget);
    expect(find.text('Meena S'), findsNothing);

    await tester.tap(find.text('Only dues'));
    await tester.pump();
    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('Karthik R'), findsNothing);

    await tester.tap(find.text('All accounts'));
    await tester.tap(find.text('Only dues'));
    await tester.pump();
    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('Meena S'), findsOneWidget);
  });

  testWidgets('selecting a customer opens the detail', (tester) async {
    await pump(tester);
    expect(find.byType(CustomerDetailView), findsNothing);
    await tester.tap(find.text('Ravi Kumar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(CustomerDetailView), findsOneWidget);
  });

  testWidgets('compact width opens the detail page on selection', (
    tester,
  ) async {
    await pump(tester, size: const Size(900, 700), routed: true);
    await tester.tap(find.text('Ravi Kumar'));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerDetailScreen), findsOneWidget);
  });

  group('stats strip and booked-in range', () {
    Finder stripText(String text) => find.descendant(
      of: find.byType(CustomersStatsStrip),
      matching: find.text(text),
    );

    test('aggregation counts dues, credit accounts and average due', () {
      final stats = CustomersStats.fromCustomers([
        customer(id: 'c1', name: 'A', due: 185000, bills: 3, account: 'CREDIT'),
        customer(id: 'c2', name: 'B', due: 0, bills: 1),
        customer(id: 'c3', name: 'C', due: 55000, bills: 2, account: 'CREDIT'),
      ]);
      expect(stats.customerCount, 3);
      expect(stats.withDuesCount, 2);
      expect(stats.creditCount, 2);
      expect(stats.bookings, 6);
      expect(stats.outstandingPaise, 240000);
      expect(stats.averageDuePaise, 120000); // 240000 over 2 owing customers
      expect(stats.semanticsSummary, contains('₹2,400 outstanding'));
    });

    testWidgets('strip shows the unfiltered book by default', (tester) async {
      await pump(tester, bills: const []);
      // c1 CREDIT 1850/3, c2 CASH 0/1, c3 CREDIT 0/2.
      expect(stripText('Customers'), findsOneWidget);
      expect(stripText('With dues'), findsOneWidget);
      expect(stripText('1'), findsWidgets); // With dues count
      expect(stripText('Credit a/c'), findsOneWidget);
      expect(stripText('2'), findsWidgets); // Credit accounts count
      expect(stripText('Bookings'), findsOneWidget);
      expect(stripText('6'), findsOneWidget);
      expect(stripText('₹1,850'), findsNWidgets(2)); // Outstanding + Avg due
    });

    testWidgets('This month keeps only customers booked this month', (
      tester,
    ) async {
      final now = DateTime.now();
      await pump(
        tester,
        bills: [
          bill(id: 'b1', customerId: 'c1', date: now),
          // Previous month: outside the This month window.
          bill(
            id: 'b2',
            customerId: 'c2',
            date: DateTime(now.year, now.month - 1, 15),
          ),
        ],
      );
      await tester.tap(find.text('All dates'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('This month').last);
      await tester.pumpAndSettle();
      expect(find.text('This month'), findsWidgets); // button + menu closed
      expect(find.text('Ravi Kumar'), findsOneWidget);
      expect(find.text('Meena S'), findsNothing);
      expect(find.text('Karthik R'), findsNothing);
      // The header summary stays whole-book; the strip follows the filter.
      expect(find.textContaining('3 customers'), findsOneWidget);
      expect(stripText('1'), findsWidgets); // 1 customer, 1 with dues
    });

    testWidgets('search narrows the grid but not the strip', (tester) async {
      await pump(tester, bills: const []);
      await tester.enterText(find.byType(TextField).first, 'meena');
      await tester.pump();
      expect(find.text('Ravi Kumar'), findsNothing);
      expect(stripText('Customers'), findsOneWidget);
      expect(stripText('3'), findsOneWidget);
    });
  });

  testWidgets('no overflow at 900 px with text scale 2.0', (tester) async {
    await pump(tester, size: const Size(900, 700), textScale: 2.0);
    expect(find.byType(CustomersDesktopWorkspace), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
