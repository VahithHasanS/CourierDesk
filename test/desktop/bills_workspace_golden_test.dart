import 'dart:io';

import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/features/desktop/bills/bills_desktop_workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Golden of the Bills workspace at 1440×900.
///
/// Regenerate deliberately with:
///   flutter test --update-goldens test/desktop/bills_workspace_golden_test.dart
/// and inspect the image before committing it (Linux only: font rasterisation
/// is platform sensitive).
void main() {
  setUpAll(() async {
    for (final (family, path) in [
      ('Inter', 'assets/fonts/Inter.ttf'),
      ('PlusJakartaSans', 'assets/fonts/PlusJakartaSans.ttf'),
    ]) {
      final bytes = File(path).readAsBytesSync();
      final loader = FontLoader(family)
        ..addFont(Future.value(ByteData.sublistView(bytes)));
      await loader.load();
    }
  });

  Bill bill(
    String id,
    String no,
    String to,
    int actual,
    int paid, {
    ShipmentStatus status = ShipmentStatus.booked,
  }) {
    final booked = DateTime(2026, 12, 10);
    return Bill(
      id: id,
      billNo: no,
      customerId: 'c-$id',
      fromName: 'PC-4 Desk',
      fromCity: 'NAMAKKAL',
      fromPhone: '9842011223',
      toName: to,
      toCity: 'Chennai',
      toPhone: '9842099887',
      actualPaise: actual,
      paidPaise: paid,
      bookingDate: booked,
      submittedAt: booked,
      source: 'Branch',
      account: 'CASH',
      paymentMethod: 'UPI',
      trackingStatus: status,
      trackingId: 'NKL63700$id',
      awb: 'AWB2612000$id',
    );
  }

  testWidgets('bills workspace 1440x900', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final appPrefs = AppPreferences(await SharedPreferences.getInstance());

    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(appPrefs),
          initialBillsProvider.overrideWithValue([
            bill('1', 'CD-2612-0001', 'Ravi Kumar', 185000, 100000),
            bill(
              '2',
              'CD-2612-0002',
              'Meena S',
              50000,
              50000,
              status: ShipmentStatus.delivered,
            ),
            bill(
              '3',
              'CD-2612-0003',
              'Karthik R',
              120000,
              20000,
              status: ShipmentStatus.inTransit,
            ),
            bill('4', 'CD-2612-0004', 'Lakshmi P', 90000, 0),
          ]),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: withDesktopTheme(
            buildAppTheme(
              const ThemeSettings(density: AppDensity.compact),
              Brightness.light,
            ),
            density: AppDensity.compact,
          ),
          home: const Scaffold(body: BillsDesktopWorkspace()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/bills_workspace_1440x900.png'),
    );
  });
}
