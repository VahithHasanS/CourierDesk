import 'dart:convert';

import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/platform/file_save_service.dart';
import 'package:courierdesk/core/platform/platform_providers.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/core/utils/money.dart';
import 'package:courierdesk/features/desktop/reports/reports_desktop_workspace.dart';
import 'package:courierdesk/core/widgets/desktop/desktop_breakdown_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reports must agree with Insights (it *is* Insights) and the drill-down
/// must narrow the exported rows, not just the chart.
void main() {
  Bill bill({
    required String id,
    required String billNo,
    required DateTime date,
    int actual = 100000,
    String source = 'Branch',
    String account = 'CASH',
    String method = 'UPI',
  }) => Bill(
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
    paidPaise: 0,
    bookingDate: date,
    submittedAt: date,
    source: source,
    account: account,
    paymentMethod: method,
    trackingStatus: ShipmentStatus.booked,
    commissionRateBp: 2500,
  );

  Future<void> pump(
    WidgetTester tester, {
    FileSaveService? fileSaveService,
    Size size = const Size(1500, 950),
    double textScale = 1,
    List<Customer>? customers,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final appPrefs = AppPreferences(await SharedPreferences.getInstance());
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month, 5, 10);
    final lastYear = DateTime(now.year - 1, 6, 10);

    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(appPrefs),
          if (fileSaveService != null)
            fileSaveServiceProvider.overrideWithValue(fileSaveService),
          if (customers != null)
            initialCustomersProvider.overrideWithValue(customers),
          initialBillsProvider.overrideWithValue([
            bill(
              id: 'b1',
              billNo: 'CD-1',
              date: thisMonth,
              actual: 100000,
              source: 'Branch',
            ),
            bill(
              id: 'b2',
              billNo: 'CD-2',
              date: thisMonth,
              actual: 50000,
              source: 'Route',
              account: 'CREDIT',
            ),
            bill(
              id: 'b3',
              billNo: 'CD-3',
              date: lastYear,
              actual: 900000,
              source: 'Branch',
            ),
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
          home: const Scaffold(body: ReportsDesktopWorkspace()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('the month period scopes the totals and the table', (
    tester,
  ) async {
    await pump(tester);
    // Two bills this month: 1000 + 500.
    expect(find.textContaining(Money.format(150000)), findsWidgets);
    expect(find.text('CD-1'), findsOneWidget);
    expect(find.text('CD-2'), findsOneWidget);
    expect(find.text('CD-3'), findsNothing);
  });

  testWidgets('a wider period includes older bills', (tester) async {
    await pump(tester);
    await tester.tap(find.text('This year'));
    await tester.pump();
    // Last year's bill is still outside "this year".
    expect(find.text('CD-3'), findsNothing);

    await tester.tap(find.text('Custom…'));
    await tester.pumpAndSettle();
    // The date range picker opened; dismiss it.
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    Navigator.of(tester.element(find.byType(DateRangePickerDialog))).pop();
    await tester.pumpAndSettle();
    expect(find.text('CD-1'), findsOneWidget);
  });

  testWidgets('tapping a breakdown slice drills the table down', (
    tester,
  ) async {
    await pump(tester);
    await tester.ensureVisible(
      find.byKey(const ValueKey('breakdown-Booked by-Branch')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('breakdown-Booked by-Branch')));
    await tester.pump();

    expect(
      find.textContaining('Drill-down · Booked by: Branch'),
      findsOneWidget,
    );
    expect(find.text('CD-1'), findsOneWidget);
    expect(find.text('CD-2'), findsNothing);

    await tester.tap(find.text('Clear drill-down'));
    await tester.pump();
    expect(find.text('CD-2'), findsOneWidget);
  });

  testWidgets('export writes the drilled rows as CSV', (tester) async {
    final service = _FakeFileSaveService();
    await pump(tester, fileSaveService: service);
    await tester.ensureVisible(
      find.byKey(const ValueKey('breakdown-Booked by-Branch')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('breakdown-Booked by-Branch')));
    await tester.pump();
    await tester.tap(find.text('Export CSV'));
    await tester.pumpAndSettle();

    expect(service.savedName, startsWith('courierdesk_report_'));
    final lines = utf8.decode(service.savedBytes!).split('\n');
    expect(lines.first, startsWith('Bill no,Date,Customer'));
    expect(lines, hasLength(2), reason: 'header + the one Branch bill');
    expect(lines.last, contains('CD-1'));
  });

  testWidgets('visuals: trend, dues aging, shares and top owing', (
    tester,
  ) async {
    await pump(
      tester,
      customers: [
        Customer(
          id: 'c9',
          name: 'Owing One',
          phone: '9000000009',
          city: 'Salem',
          account: 'CREDIT',
          outstandingPaise: 42000,
          billCount: 2,
          lastBooking: DateTime.now(),
        ),
        Customer(
          id: 'c8',
          name: 'Settled Sai',
          phone: '9000000008',
          city: 'Salem',
          account: 'CASH',
          outstandingPaise: 0,
          billCount: 1,
          lastBooking: DateTime.now(),
        ),
      ],
    );

    // Daily trend panel (mobile parity chart).
    expect(find.text('Daily bookings'), findsOneWidget);

    // Dues aging as of the period end: b1+b2 booked on the 5th are 27 days
    // old on the 1st of next month (16–30 bucket, ₹1,500); b3 is 60+.
    final aging = find.byType(DesktopBreakdownPanel);
    expect(
      find.descendant(of: aging, matching: find.text('Dues aging')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: aging, matching: find.text('16–30 days')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: aging, matching: find.text(Money.format(150000))),
      findsWidgets,
    );
    expect(
      find.descendant(of: aging, matching: find.text('60+ days')),
      findsOneWidget,
    );

    // Breakdown captions carry count + share (Branch and CASH are both
    // ₹1,000 of ₹1,500 this month).
    expect(find.text('1 booking · 67%'), findsNWidgets(2));
    // Route (source) and CREDIT (account) are the other ₹500 slices.
    expect(find.text('1 booking · 33%'), findsNWidgets(2));

    // Top owing customers: only customers with dues, highest first.
    expect(find.text('Top owing customers'), findsOneWidget);
    expect(find.text('Owing One'), findsOneWidget);
    expect(find.text('Settled Sai'), findsNothing);
    expect(find.text(Money.format(42000)), findsOneWidget);
  });

  testWidgets('no overflow at 900 px with text scale 2.0', (tester) async {
    await pump(tester, size: const Size(900, 700), textScale: 2.0);
    expect(find.byType(ReportsDesktopWorkspace), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeFileSaveService implements FileSaveService {
  String? savedName;
  List<int>? savedBytes;

  @override
  bool get canSaveFile => true;

  @override
  bool get canRevealInFolder => true;

  @override
  Future<SaveFileResult> saveBytes({
    required String suggestedFileName,
    required List<int> bytes,
    String mimeType = 'application/octet-stream',
    String? dialogTitle,
  }) async {
    savedName = suggestedFileName;
    savedBytes = bytes;
    return SaveFileResult.saved('/home/user/Documents/$suggestedFileName');
  }

  @override
  Future<bool> revealInFolder(String path) async => true;
}
