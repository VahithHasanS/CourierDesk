import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/features/settings/presentation/data_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('app starts empty and reset clears all records', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(AppPreferences(preferences)),
      ],
    );
    addTearDown(container.dispose);

    // No seed data: a fresh install starts with zero records.
    expect(container.read(billsProvider), isEmpty);
    expect(container.read(customersProvider), isEmpty);
    expect(container.read(expensesProvider), isEmpty);
    expect(container.read(complaintsProvider), isEmpty);

    container
        .read(billsProvider.notifier)
        .register(
          fromName: 'Test Sender',
          fromCity: 'Namakkal',
          fromPhone: '9842011223',
          toName: 'Test Receiver',
          toCity: 'Chennai',
          toPhone: '9841022110',
          actualPaise: 10000,
          paidPaise: 0,
          source: 'Branch',
          account: 'CASH',
          paymentMethod: 'UPI',
        );
    expect(container.read(billsProvider), hasLength(1));

    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(const ThemeSettings(), Brightness.light),
          home: const DataScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Reset all data').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset all data').last);
    await tester.pumpAndSettle();

    // Reset stays disabled until RESET is typed.
    expect(find.text('Reset'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'RESET');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Reset'));
    await tester.pumpAndSettle();

    expect(container.read(billsProvider), isEmpty);
  });
}
