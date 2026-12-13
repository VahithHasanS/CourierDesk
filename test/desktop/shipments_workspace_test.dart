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
  }) {
    final booked = DateTime(2026, 12, 10);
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
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Out for delivery'));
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
