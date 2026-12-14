import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/core/utils/money.dart';
import 'package:courierdesk/features/desktop/dashboard/dashboard_desktop_workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The dashboard is the desktop Home: its figures must be Insights' figures,
/// its attention list must be real, and hiding a section must survive.
void main() {
  Bill bill({
    required String id,
    required String billNo,
    int actual = 100000,
    int paid = 0,
    bool actualKnown = true,
    DateTime? date,
  }) {
    final booked = date ?? DateTime.now();
    return Bill(
      id: id,
      billNo: billNo,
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

  late SharedPreferences prefs;

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(1400, 900),
    Map<String, Object> extraPrefs = const {},
  }) async {
    SharedPreferences.setMockInitialValues({
      'commission_rate_bp': 2500,
      ...extraPrefs,
    });
    prefs = await SharedPreferences.getInstance();
    final appPrefs = AppPreferences(prefs);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(appPrefs),
          initialBillsProvider.overrideWithValue([
            bill(id: 'b1', billNo: 'CD-1', actual: 100000, paid: 20000),
            bill(id: 'b2', billNo: 'CD-2', actual: 50000, paid: 50000),
            bill(id: 'b3', billNo: 'CD-3', actual: 9000, actualKnown: false),
          ]),
        ],
        child: MaterialApp(
          theme: withDesktopTheme(
            buildAppTheme(
              const ThemeSettings(density: AppDensity.compact),
              Brightness.light,
            ),
            density: AppDensity.compact,
          ),
          home: const Scaffold(body: DashboardDesktopWorkspace()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('the KPIs are the month totals from Insights', (tester) async {
    await pump(tester);
    // Gross 1000 + 500 (the amount-pending bill is excluded).
    expect(find.text(Money.format(150000)), findsWidgets);
    // Collected 200 + 500.
    expect(find.text(Money.format(70000)), findsWidgets);
    // Outstanding 800.
    expect(find.text(Money.format(80000)), findsWidgets);
    // Commission 25% of 1500.
    expect(find.text(Money.format(37500)), findsWidgets);
  });

  testWidgets('attention lists dues and amount-pending bills', (tester) async {
    await pump(tester);
    expect(find.text('1 bills with dues'), findsOneWidget);
    expect(find.text('1 amount-pending bills'), findsOneWidget);
    expect(
      find.textContaining('${Money.format(80000)} outstanding'),
      findsOneWidget,
    );
  });

  testWidgets('sections can be hidden and the choice persists', (tester) async {
    await pump(tester);
    expect(find.text('Booked value · last 14 days'), findsOneWidget);

    await tester.tap(find.text('Customise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Revenue trend'));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    // One frame for the dialog's future continuation, one for its setState.
    await tester.pump();
    await tester.pump();

    expect(find.text('Booked value · last 14 days'), findsNothing);
    expect(prefs.getStringList('desktop.dashboard.hidden'), ['trend']);

    // A fresh mount reads the same preference.
    await tester.pumpWidget(const SizedBox());
    await pump(
      tester,
      extraPrefs: {
        'desktop.dashboard.hidden': <String>['trend'],
      },
    );
    expect(find.text('Booked value · last 14 days'), findsNothing);
    expect(find.text('Needs attention'), findsOneWidget);
  });

  group('activity feed, banner and deltas', () {
    test('feed merges events newest-first and respects the limit', () {
      final now = DateTime(2026, 12, 20, 12);
      Bill dated(String id, int hoursAgo, {bool pending = false}) => bill(
        id: id,
        billNo: 'CD-$id',
        actual: 100000,
        actualKnown: !pending,
        date: now.subtract(Duration(hours: hoursAgo)),
      );
      final items = recentDashboardActivity(
        bills: [dated('b1', 5), dated('b2', 1, pending: true)],
        payments: [
          BillPayment(
            id: 'p1',
            billId: 'b1',
            amountPaise: 40000,
            method: 'UPI',
            paidAt: now.subtract(const Duration(hours: 2)),
          ),
        ],
        complaints: [
          Complaint(
            id: 'c1',
            customerName: 'Ravi',
            category: 'Delay',
            description: 'Late',
            priority: ComplaintPriority.medium,
            status: ComplaintStatus.open,
            createdAt: now.subtract(const Duration(hours: 3)),
          ),
        ],
        expenses: [
          Expense(
            id: 'e1',
            category: ExpenseCategory.fuel,
            amountPaise: 25000,
            spentAt: now.subtract(const Duration(hours: 4)),
            method: 'Cash',
          ),
        ],
        limit: 3,
      );

      expect(items, hasLength(3));
      expect(items[0].title, 'Bill CD-b2 booked');
      expect(items[0].detail, contains('amount pending'));
      expect(items[1].kind, ActivityKind.payment);
      expect(items[1].detail, contains('CD-b1'));
      expect(items[2].kind, ActivityKind.complaint);
    });

    testWidgets('activity rows render and deltas caption the KPIs', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('Recent activity'), findsOneWidget);
      expect(find.text('Bill CD-1 booked'), findsWidgets);
      // Previous month is empty in the harness: deltas read "New…".
      expect(
        find.textContaining('New this month · 3 bookings'),
        findsOneWidget,
      );
      expect(find.textContaining('At 25%'), findsOneWidget);
      // Rate is set in the harness: no banner.
      expect(find.text('Set your commission rate'), findsNothing);
    });

    testWidgets('no rate shows the commission banner', (tester) async {
      await pump(tester, extraPrefs: {'commission_rate_bp': 0});
      expect(find.text('Set your commission rate'), findsOneWidget);
      expect(find.text('Set up now'), findsOneWidget);
      expect(find.textContaining('Rate not set'), findsOneWidget);
    });
  });

  testWidgets('no overflow at 900 px with text scale 2.0', (tester) async {
    await pump(tester, size: const Size(900, 700));
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(
      () => tester.platformDispatcher.clearTextScaleFactorTestValue(),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
