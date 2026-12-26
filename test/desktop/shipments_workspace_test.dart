import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/database/app_database.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/features/desktop/bills/bill_detail_pane.dart';
import 'package:courierdesk/features/desktop/shipments/shipments_desktop_workspace.dart';
import 'package:courierdesk/core/widgets/desktop/desktop_breakdown_panel.dart';
import 'package:courierdesk/core/widgets/desktop/desktop_stats_strip.dart';
import 'package:courierdesk/features/desktop/shipments/shipments_stats_strip.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The shipments workspace is the tracking console: it must list only small
/// bills, filter by stage, and a status update must land on the bill and in its
/// activity trail.
void main() {
  Bill bill({
    required String id,
    required String billNo,
    ShipmentStatus status = ShipmentStatus.booked,
    BillKind kind = BillKind.small,
    String toName = 'Ravi',
    String? trackingId,
    String? awb,
    DateTime? date,
  }) {
    final booked = date ?? DateTime(2026, 12, 10);
    return Bill(
      id: id,
      billNo: billNo,
      customerId: 'c-$id',
      fromName: 'PC-4 Desk',
      fromCity: 'NAMAKKAL',
      fromPhone: '9842011223',
      toName: toName,
      toCity: 'Chennai',
      toPhone: '9842099887',
      actualPaise: 100000,
      paidPaise: 0,
      bookingDate: booked,
      submittedAt: booked,
      source: 'Branch',
      account: 'CASH',
      paymentMethod: 'Wallet',
      trackingStatus: status,
      kind: kind,
      quantity: kind == BillKind.bulk ? 10 : 1,
      trackingId: trackingId,
      awb: awb,
    );
  }

  late List<Bill> seed;
  late AppDatabase database;

  setUp(() async {
    // Activity rows are written to the database, so the widget runs on a real
    // in-memory Drift database instead of the null-database test default.
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => database.close());

  Future<void> pump(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final appPrefs = AppPreferences(await SharedPreferences.getInstance());
    seed = [
      bill(
        id: 'b1',
        billNo: 'CD-2612-0001',
        status: ShipmentStatus.booked,
        trackingId: 'NKL637001',
        awb: 'AWB0001',
      ),
      bill(
        id: 'b2',
        billNo: 'CD-2612-0002',
        status: ShipmentStatus.inTransit,
        toName: 'Meena',
      ),
      bill(
        id: 'b3',
        billNo: 'CD-2612-0003',
        status: ShipmentStatus.delivered,
        toName: 'Karthik',
      ),
      bill(
        id: 'b4',
        billNo: 'CD-BULK-0001',
        kind: BillKind.bulk,
        toName: 'Bulk Customer',
      ),
    ];

    for (final bill in seed) {
      await database.upsertBill(bill);
    }

    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(appPrefs),
          appDatabaseProvider.overrideWithValue(database),
          initialBillsProvider.overrideWithValue(seed),
        ],
        child: MaterialApp(
          theme: withDesktopTheme(
            buildAppTheme(
              const ThemeSettings(density: AppDensity.compact),
              Brightness.light,
            ),
            density: AppDensity.compact,
          ),
          home: const Scaffold(body: ShipmentsDesktopWorkspace()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('lists small bills only', (tester) async {
    await pump(tester);
    expect(find.text('CD-2612-0001'), findsOneWidget);
    expect(find.text('CD-2612-0002'), findsOneWidget);
    expect(find.text('CD-BULK-0001'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stage chips filter the list', (tester) async {
    await pump(tester);
    await tester.tap(find.textContaining('Delivered ·'));
    await tester.pump();
    expect(find.text('CD-2612-0003'), findsOneWidget);
    expect(find.text('CD-2612-0001'), findsNothing);

    await tester.tap(find.textContaining('All ·'));
    await tester.pump();
    expect(find.text('CD-2612-0001'), findsOneWidget);
  });

  testWidgets('search matches AWB, tracking and customer', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'NKL637001');
    await tester.pump();
    expect(find.text('CD-2612-0001'), findsOneWidget);
    expect(find.text('CD-2612-0002'), findsNothing);

    await tester.enterText(find.byType(TextField), 'meena');
    await tester.pump();
    expect(find.text('CD-2612-0002'), findsOneWidget);
    expect(find.text('CD-2612-0001'), findsNothing);
  });

  testWidgets('selecting a shipment opens the detail pane', (tester) async {
    await pump(tester);
    expect(find.byType(BillDetailPane), findsNothing);
    await tester.tap(find.text('CD-2612-0001'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(BillDetailPane), findsOneWidget);
  });

  testWidgets('a status update lands on the bill and its activity', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('CD-2612-0001'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Overview → tracking → Change opens the tracking sheet.
    await tester.ensureVisible(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    // Scope to the sheet's ChoiceChip: the strip cell carries the same label.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Out for delivery'));
    await tester.pump();
    await tester.tap(find.text('Save update'));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ShipmentsDesktopWorkspace)),
    );
    final updated = container
        .read(billsProvider)
        .firstWhere((bill) => bill.id == 'b1');
    expect(updated.trackingStatus, ShipmentStatus.outForDelivery);

    final activity = await container.read(billActivityProvider('b1').future);
    expect(
      activity.any((row) => row.kind.contains('tracking')),
      isTrue,
      reason: 'the update must be audited',
    );
  });

  group('funnel strip and stage panel', () {
    test('stats count moving, stuck and oldest from booking dates', () {
      final asOf = DateTime(2026, 12, 20);
      Bill dated(String id, ShipmentStatus status, int daysAgo) => bill(
        id: id,
        billNo: 'CD-$id',
        status: status,
        date: asOf.subtract(Duration(days: daysAgo)),
      );
      final stats = ShipmentsStats.fromBills([
        dated('s1', ShipmentStatus.booked, 10), // stuck, oldest
        dated('s2', ShipmentStatus.inTransit, 3),
        dated('s3', ShipmentStatus.outForDelivery, 1),
        dated('s4', ShipmentStatus.delivered, 20),
        dated('s5', ShipmentStatus.rto, 30),
        dated('s6', ShipmentStatus.cancelled, 30),
        dated('s7', ShipmentStatus.booked, 8), // stuck too
      ], asOf: asOf);

      expect(stats.moving, 4); // booked/in-transit/out, not RTO/terminal
      expect(stats.outForDelivery, 1);
      expect(stats.delivered, 1);
      expect(stats.oldestWaitingDays, 10);
      expect(stats.stuck, 2); // 10d and 8d, both over 7
      expect(stats.stageCounts[ShipmentStatus.booked], 2);
      expect(stats.stageCounts[ShipmentStatus.rto], 1);
      expect(stats.semanticsSummary, contains('oldest waiting 10 days'));
    });

    testWidgets('strip and By stage panel render seeded counts', (
      tester,
    ) async {
      await pump(tester);
      final strip = find.byType(DesktopStatsStrip);
      expect(
        find.descendant(of: strip, matching: find.text('Moving')),
        findsOneWidget,
      );
      // Two moving bills, so "2" appears in Moving and (once 7 days old) in
      // Stuck 7d+ as well; assert both the label and the count.
      expect(
        find.descendant(of: strip, matching: find.text('2')),
        findsWidgets,
      );
      expect(
        find.bySemanticsLabel(
          RegExp(r'2 moving, 0 out for delivery, 1 delivered'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: strip, matching: find.text('Stuck 7d+')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: strip, matching: find.text('Delivered')),
        findsWidgets, // strip cell + grid status pill
      );

      final panel = find.byType(DesktopBreakdownPanel);
      expect(
        find.descendant(of: panel, matching: find.text('By stage')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: panel, matching: find.text('Booked')),
        findsWidgets,
      );
      expect(
        find.descendant(of: panel, matching: find.text('In transit')),
        findsOneWidget,
      );
    });
  });

  testWidgets('no overflow at 900 px with text scale 2.0', (tester) async {
    await pump(tester);
    tester.view.physicalSize = const Size(900, 700);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(
      () => tester.platformDispatcher.clearTextScaleFactorTestValue(),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
