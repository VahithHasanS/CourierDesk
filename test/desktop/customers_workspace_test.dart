import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/features/customers/presentation/customer_detail_screen.dart';
import 'package:courierdesk/features/desktop/customers/customers_desktop_workspace.dart';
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

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(1400, 900),
    double textScale = 1,
    bool routed = false,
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

  testWidgets('no overflow at 900 px with text scale 2.0', (tester) async {
    await pump(tester, size: const Size(900, 700), textScale: 2.0);
    expect(find.byType(CustomersDesktopWorkspace), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
