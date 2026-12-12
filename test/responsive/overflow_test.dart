import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/app_tokens.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/features/bills/presentation/bills_screen.dart';
import 'package:courierdesk/features/complaints/presentation/complaints_screen.dart';
import 'package:courierdesk/features/customers/presentation/customers_screen.dart';
import 'package:courierdesk/features/dashboard/presentation/home_screen.dart';
import 'package:courierdesk/features/money/presentation/money_screen.dart';
import 'package:courierdesk/features/reports/presentation/reports_screen.dart';
import 'package:courierdesk/features/settings/presentation/about_screen.dart';
import 'package:courierdesk/features/settings/presentation/appearance_screen.dart';
import 'package:courierdesk/features/settings/presentation/business_screen.dart';
import 'package:courierdesk/features/settings/presentation/data_screen.dart';
import 'package:courierdesk/features/settings/presentation/more_screen.dart';
import 'package:courierdesk/features/settings/presentation/notifications_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pumps a single screen inside the real theme and a controlled MediaQuery so
/// overflow at 320 px width and 200% text can be checked without a device.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  Size size = const Size(320, 568),
  double textScale = 2,
  AppDensity density = AppDensity.comfortable,
}) async {
  SharedPreferences.setMockInitialValues({
    'onboarding_completed': true,
    'commission_rate_bp': 2000,
  });
  final preferences = await SharedPreferences.getInstance();

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(AppPreferences(preferences)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(ThemeSettings(density: density), Brightness.light),
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(body: screen),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  final screens = <String, Widget>{
    'Home': const HomeScreen(),
    'Bills': const BillsScreen(),
    'Customers': const CustomersScreen(),
    'Money': const MoneyScreen(),
    'Reports': const ReportsScreen(),
    'Complaints': const ComplaintsScreen(),
    'More': const MoreScreen(),
    'Appearance': const AppearanceScreen(),
    'Business profile': const BusinessProfileScreen(),
    'Data': const DataScreen(),
    'Notifications': const NotificationsScreen(),
    'About': const AboutScreen(),
  };

  group('320 px width at 200% text', () {
    for (final entry in screens.entries) {
      testWidgets('${entry.key} does not overflow', (tester) async {
        await pumpScreen(tester, entry.value);
        expect(
          tester.takeException(),
          isNull,
          reason: '${entry.key} overflowed at 320 px and 2.0 text scale',
        );
      });
    }
  });

  group('tablet width at 130% text', () {
    for (final entry in screens.entries) {
      testWidgets('${entry.key} does not overflow', (tester) async {
        await pumpScreen(
          tester,
          entry.value,
          size: const Size(1024, 1366),
          textScale: 1.3,
        );
        expect(
          tester.takeException(),
          isNull,
          reason: '${entry.key} overflowed at 1024 px and 1.3 text scale',
        );
      });
    }
  });

  testWidgets('compact density keeps 320 px clean', (tester) async {
    await pumpScreen(tester, const HomeScreen(), density: AppDensity.compact);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the bulk bills tab stays clean at 320 px and 200% text', (
    tester,
  ) async {
    await pumpScreen(tester, const BillsScreen());
    // The segmented control scrolls horizontally at large text; bring the
    // bulk segment into view before tapping, exactly as a user would.
    await tester.ensureVisible(find.text('Bulk bills'));
    await tester.pump();
    await tester.tap(find.text('Bulk bills'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('In progress'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bills and customers grid views stay clean at 320 px / 200%', (
    tester,
  ) async {
    await pumpScreen(tester, const BillsScreen());
    await tester.ensureVisible(find.byTooltip('Grid view'));
    await tester.pump();
    await tester.tap(find.byTooltip('Grid view'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull, reason: 'bills grid overflowed');

    await pumpScreen(tester, const CustomersScreen());
    await tester.ensureVisible(find.byTooltip('Grid view'));
    await tester.pump();
    await tester.tap(find.byTooltip('Grid view'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull, reason: 'customers grid overflowed');
  });

  testWidgets('money format stays tabular in metric tiles', (tester) async {
    await pumpScreen(tester, const MoneyScreen());
    expect(find.textContaining('₹'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('theme exposes semantic colours to every screen', (tester) async {
    await pumpScreen(tester, const HomeScreen());
    final context = tester.element(find.byType(HomeScreen));
    expect(context.palette.success, isNotNull);
    expect(context.palette.dangerSurface, isNotNull);
    expect(Theme.of(context).textTheme.bodyMedium?.fontFamily, Fonts.body);
  });
}
