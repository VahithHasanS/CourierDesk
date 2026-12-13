import 'dart:io';

import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/features/desktop/customers/customers_desktop_workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Golden of the Customers workspace at 1440×900.
///
/// Regenerate deliberately with:
///   flutter test --update-goldens test/desktop/customers_workspace_golden_test.dart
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

  Customer customer(
    String id,
    String name,
    String phone,
    String city, {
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

  testWidgets('customers workspace 1440x900', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final appPrefs = AppPreferences(await SharedPreferences.getInstance());

    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(appPrefs),
          initialCustomersProvider.overrideWithValue([
            customer(
              'c1',
              'Ravi Kumar',
              '9842099887',
              'Namakkal',
              account: 'CREDIT',
              due: 185000,
              bills: 3,
            ),
            customer('c2', 'Meena S', '9000000002', 'Salem', bills: 1),
            customer(
              'c3',
              'Karthik R',
              '9000000003',
              'Chennai',
              account: 'CREDIT',
              due: 42000,
              bills: 2,
            ),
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
          home: const Scaffold(body: CustomersDesktopWorkspace()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/customers_workspace_1440x900.png'),
    );
  });
}
