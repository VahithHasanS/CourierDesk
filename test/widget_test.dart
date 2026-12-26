import 'package:courierdesk/app/app.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpCourierDesk(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  Size size = const Size(390, 844),
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final preferences = await SharedPreferences.getInstance();

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(AppPreferences(preferences)),
      ],
      child: const CourierDeskApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('fresh install lands on onboarding', (tester) async {
    await pumpCourierDesk(tester);

    expect(find.text('Run the branch without the paperwork.'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.textContaining('Step 1 of 3'), findsOneWidget);
  });

  testWidgets('completed onboarding lands on home', (tester) async {
    await pumpCourierDesk(
      tester,
      prefs: {
        'onboarding_completed': true,
        'business_name': 'PC-4 Courier Desk',
      },
    );

    expect(
      find.text(AppPreferences.defaultBusinessName.toUpperCase()),
      findsOneWidget,
    );
    expect(find.text('This month'), findsOneWidget);
    expect(find.text('Needs attention'), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tablet uses the navigation rail instead of a bottom bar', (
    tester,
  ) async {
    await pumpCourierDesk(
      tester,
      prefs: {'onboarding_completed': true},
      size: const Size(1024, 1366),
    );

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone uses bottom navigation plus the New bill action', (
    tester,
  ) async {
    await pumpCourierDesk(
      tester,
      prefs: {'onboarding_completed': true},
      size: const Size(390, 844),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('New bill'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('choosing a palette changes the app without a restart', (
    tester,
  ) async {
    await pumpCourierDesk(tester, prefs: {'onboarding_completed': true});

    final before = Theme.of(tester.element(find.byType(Scaffold).first));
    await tester.tap(find.text('More').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Appearance'), findsOneWidget);
    await tester.tap(find.text('Appearance'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Palette'), findsOneWidget);
    await tester.tap(find.text('Emerald'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final after = Theme.of(tester.element(find.byType(Scaffold).last));
    expect(after.colorScheme.primary, isNot(before.colorScheme.primary));
    expect(tester.takeException(), isNull);
  });

  testWidgets('bills screen switches between small and bulk tabs', (
    tester,
  ) async {
    await pumpCourierDesk(tester, prefs: {'onboarding_completed': true});

    await tester.tap(find.text('Bills').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Small bills'), findsOneWidget);
    expect(find.text('Bulk bills'), findsOneWidget);
    expect(find.text('Bookings'), findsWidgets);

    await tester.tap(find.text('Bulk bills'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('In progress'), findsOneWidget);
    expect(
      find.textContaining('Bulk bills cover many documents'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
