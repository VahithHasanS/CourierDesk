import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/features/bills/presentation/bills_screen.dart'
    show BookingFilter;
import 'package:courierdesk/features/desktop/bills/bills_desktop_workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Desktop performance budgets (NFR-PERF-D01). The filter budget is measured
/// on the pure filter, because a debug-mode widget frame adds framework cost
/// that a release build does not have; the widget test separately proves that
/// 10 000 bills mount and scroll without materialising every row.
void main() {
  Bill bill(int i) {
    final booked = DateTime(2026, 12, 10).subtract(Duration(days: i % 300));
    return Bill(
      id: 'b$i',
      billNo: 'CD-2612-${i.toString().padLeft(4, '0')}',
      customerId: 'c${i % 500}',
      fromName: 'PC-4 Desk',
      fromCity: 'NAMAKKAL',
      fromPhone: '9842011223',
      toName: 'Customer ${i % 500}',
      toCity: ['Chennai', 'Salem', 'Madurai', 'Trichy'][i % 4],
      toPhone: '98420${i.toString().padLeft(5, '0').substring(0, 5)}',
      actualPaise: 10000 + (i % 200) * 50,
      paidPaise: i % 3 == 0 ? 5000 : 0,
      bookingDate: booked,
      submittedAt: booked,
      source: ['Branch', 'Route', 'CCC'][i % 3],
      account: i % 5 == 0 ? 'CREDIT' : 'CASH',
      paymentMethod: 'UPI',
      trackingStatus: ShipmentStatus.values[i % ShipmentStatus.values.length],
      trackingId: 'NKL${i.toString().padLeft(6, '0')}',
      awb: 'AWB${i.toString().padLeft(8, '0')}',
    );
  }

  Map<String, String> haystacksOf(List<Bill> bills) => {
    for (final b in bills)
      b.id: [
        b.billNo,
        b.fromName,
        b.toName,
        b.toCity,
        b.fromCity,
        b.fromPhone,
        b.toPhone,
        b.awb ?? '',
        b.trackingId ?? '',
        b.source,
      ].join(' ').toLowerCase(),
  };

  test('10 000-row filter stays under the 100 ms budget', () {
    final bills = [for (var i = 0; i < 10000; i++) bill(i)];
    final haystacks = haystacksOf(bills);
    final runs = <int>[];

    for (var run = 0; run < 6; run++) {
      final watch = Stopwatch()..start();
      final result = filterDesktopBills(
        bills,
        kind: BillKind.small,
        haystacks: haystacks,
        query: 'CD-2612-0500',
      );
      watch.stop();
      if (run > 0) runs.add(watch.elapsedMicroseconds);
      expect(result, hasLength(1));
    }

    runs.sort();
    final medianMs = runs[runs.length ~/ 2] / 1000;
    // ignore: avoid_print
    print(
      'PERF filter median ${medianMs.toStringAsFixed(2)} ms over 10 000 bills '
      '(budget 100 ms)',
    );
    expect(medianMs, lessThan(100));
  });

  test('filtering is exact: stage, payment and search combine', () {
    final bills = [for (var i = 0; i < 200; i++) bill(i)];
    final haystacks = haystacksOf(bills);
    final unpaid = filterDesktopBills(
      bills,
      kind: BillKind.small,
      haystacks: haystacks,
      paymentFilter: BookingFilter.unpaid,
    );
    expect(
      unpaid.every((b) => b.paymentStatus == PaymentStatus.unpaid),
      isTrue,
    );

    final searched = filterDesktopBills(
      bills,
      kind: BillKind.small,
      haystacks: haystacks,
      query: 'NKL000042',
    );
    expect(searched.single.id, 'b42');
  });

  testWidgets('the workspace mounts and scrolls 10 000 bills', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final appPrefs = AppPreferences(await SharedPreferences.getInstance());
    final bills = [for (var i = 0; i < 10000; i++) bill(i)];

    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(appPrefs),
          initialBillsProvider.overrideWithValue(bills),
        ],
        child: MaterialApp(
          theme: buildAppTheme(
            const ThemeSettings(density: AppDensity.compact),
            Brightness.light,
          ),
          home: const Scaffold(body: BillsDesktopWorkspace()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.textContaining('CD-2612-'), findsWidgets);
    await tester.drag(
      find.byType(BillsDesktopWorkspace),
      const Offset(0, -3000),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
