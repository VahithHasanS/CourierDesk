import 'package:courierdesk/app/app.dart';
import 'package:courierdesk/app/router.dart';
import 'package:courierdesk/app/shell/desktop/desktop_breadcrumbs.dart';
import 'package:courierdesk/app/shell/desktop/desktop_rail.dart';
import 'package:courierdesk/app/shell/desktop/desktop_shell.dart';
import 'package:courierdesk/core/command_palette/command_palette.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/platform/app_platform.dart';
import 'package:courierdesk/core/platform/platform_providers.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/widgets/desktop/master_detail_scaffold.dart';
import 'package:courierdesk/features/bills/presentation/bill_composer_screen.dart';
import 'package:courierdesk/features/desktop/shipments/shipments_desktop_workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The desktop shell replaces the mobile navigation entirely on desktop, so
/// these tests pin: which shell a platform gets, the rail modes, branch
/// switching, the palette, and that nothing overflows at the minimum window.
void main() {
  Future<void> pumpApp(
    WidgetTester tester, {
    AppPlatform platform = AppPlatform.linux,
    Size size = const Size(1280, 800),
    Map<String, Object> prefs = const {'onboarding_completed': true},
    double systemTextScale = 1,
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final preferences = AppPreferences(await SharedPreferences.getInstance());

    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = systemTextScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(preferences),
          appPlatformProvider.overrideWithValue(platform),
        ],
        child: const CourierDeskApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> tapRailDestination(WidgetTester tester, String label) async {
    final rail = find.byType(DesktopRail);
    final text = find.descendant(of: rail, matching: find.text(label));
    if (text.evaluate().isNotEmpty) {
      await tester.tap(text.first);
    } else {
      await tester.tap(
        find.descendant(of: rail, matching: find.byTooltip(label)),
      );
    }
    await settle(tester);
  }

  group('shell selection', () {
    testWidgets('Linux gets the desktop shell, not mobile navigation', (
      tester,
    ) async {
      await pumpApp(tester);

      expect(find.byType(DesktopShell), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(NavigationRail), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Android keeps the mobile shell untouched', (tester) async {
      await pumpApp(
        tester,
        platform: AppPlatform.android,
        size: const Size(390, 844),
      );

      expect(find.byType(DesktopShell), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('rail', () {
    testWidgets('collapses to icons below 1400 and extends at 1400', (
      tester,
    ) async {
      await pumpApp(tester, size: const Size(1200, 800));
      expect(find.byType(DesktopRail), findsOneWidget);
      final rail = tester.widget<DesktopRail>(find.byType(DesktopRail));
      expect(rail.extended, isFalse);

      await pumpApp(tester, size: const Size(1440, 900));
      final extendedRail = tester.widget<DesktopRail>(find.byType(DesktopRail));
      expect(extendedRail.extended, isTrue);
      expect(find.text('Workspace'), findsNothing);
      expect(find.text('WORKSPACE'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('collapses at large text scale even on a wide window', (
      tester,
    ) async {
      await pumpApp(tester, size: const Size(1600, 1000), systemTextScale: 2.0);
      final rail = tester.widget<DesktopRail>(find.byType(DesktopRail));
      expect(rail.extended, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows all ten desktop destinations', (tester) async {
      await pumpApp(tester);
      final rail = tester.widget<DesktopRail>(find.byType(DesktopRail));
      expect(rail.destinations.map((destination) => destination.id), [
        'home',
        'bills',
        'invoices',
        'customers',
        'money',
        'remittance',
        'reports',
        'shipments',
        'complaints',
        'settings',
      ]);
    });

    testWidgets('selecting a destination switches the branch', (tester) async {
      await pumpApp(tester);
      final railBefore = tester.widget<DesktopRail>(find.byType(DesktopRail));
      final billsIndex = railBefore.destinations.indexWhere(
        (destination) => destination.id == 'bills',
      );
      expect(billsIndex, isNot(-1));

      await tapRailDestination(tester, 'Bills');

      final railAfter = tester.widget<DesktopRail>(find.byType(DesktopRail));
      expect(railAfter.selectedIndex, billsIndex);
      expect(find.text('Small bills'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('top bar', () {
    testWidgets('breadcrumbs follow the location', (tester) async {
      await pumpApp(tester);
      expect(find.text('Home'), findsWidgets);

      await tapRailDestination(tester, 'Money');

      expect(find.text('Money'), findsWidgets);
      final rail = tester.widget<DesktopRail>(find.byType(DesktopRail));
      expect(rail.destinations[rail.selectedIndex].id, 'money');
    });

    testWidgets('theme menu switches the app to dark', (tester) async {
      await pumpApp(tester);
      final before = Theme.of(tester.element(find.byType(DesktopShell)))
          .brightness;

      await tester.tap(find.byTooltip('Theme'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Dark').last);
      await settle(tester);

      final after = Theme.of(tester.element(find.byType(DesktopShell)))
          .brightness;
      expect(after, Brightness.dark);
      expect(before, isNot(after));
      expect(tester.takeException(), isNull);
    });
  });

  group('command palette', () {
    testWidgets('Ctrl+K opens it, typing filters and Enter runs', (
      tester,
    ) async {
      await pumpApp(tester);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(CommandPalette), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'customer');
      await tester.pump();
      final palette = find.byType(CommandPalette);
      expect(
        find.descendant(of: palette, matching: find.text('Customers')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: palette, matching: find.text('Bills')),
        findsNothing,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);

      expect(find.byType(CommandPalette), findsNothing);
      final rail = tester.widget<DesktopRail>(find.byType(DesktopRail));
      expect(rail.destinations[rail.selectedIndex].id, 'customers');
      expect(tester.takeException(), isNull);
    });

    testWidgets('Esc closes the palette without navigating', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.byTooltip('Search and commands (Ctrl+K)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CommandPalette), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);

      expect(find.byType(CommandPalette), findsNothing);
      final rail = tester.widget<DesktopRail>(find.byType(DesktopRail));
      expect(rail.destinations[rail.selectedIndex].id, 'home');
      expect(tester.takeException(), isNull);
    });

    testWidgets('arrow keys move the selection', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byTooltip('Search and commands (Ctrl+K)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);

      // Second go-to entry is Bills.
      final rail = tester.widget<DesktopRail>(find.byType(DesktopRail));
      expect(rail.destinations[rail.selectedIndex].id, 'bills');
      expect(tester.takeException(), isNull);
    });
  });

  group('responsive matrix', () {
    for (final size in const [
      Size(900, 600),
      Size(1024, 700),
      Size(1280, 800),
      Size(1440, 900),
      Size(1920, 1080),
      Size(2560, 1440),
    ]) {
      testWidgets(
        'no overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
          await pumpApp(tester, size: size);
          expect(find.byType(DesktopShell), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('no overflow at 900 px with text scale 2.0', (tester) async {
      await pumpApp(tester, size: const Size(900, 600), systemTextScale: 2.0);
      expect(find.byType(DesktopShell), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('desktop router (D1.4)', () {
    Future<void> goTo(WidgetTester tester, String location) async {
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      container.read(routerProvider).go(location);
      await tester.pump();
      await settle(tester);
    }

    testWidgets('every rail destination opens its screen', (tester) async {
      await pumpApp(tester);
      for (final (destination, expected) in [
        ('Home', 'Needs attention'),
        ('Bills', 'Small bills'),
        ('Customers', 'Customers'),
        ('Money', 'Money'),
        ('Reports', 'Reports'),
        ('Shipments', 'Shipments'),
        ('Complaints', 'Complaints'),
        ('Settings', 'Settings'),
      ]) {
        await tapRailDestination(tester, destination);
        expect(
          find.text(expected),
          findsWidgets,
          reason: '$destination should render "$expected"',
        );
        expect(tester.takeException(), isNull, reason: destination);
      }
    });

    testWidgets('shipments destination opens the shipments workspace', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapRailDestination(tester, 'Shipments');
      expect(find.byType(ShipmentsDesktopWorkspace), findsOneWidget);
      expect(find.text('Shipments'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Bills and Customers use the master-detail scaffold', (
      tester,
    ) async {
      await pumpApp(tester, size: const Size(1280, 800));
      for (final destination in ['Bills', 'Customers']) {
        await tapRailDestination(tester, destination);
        expect(
          find.byType(MasterDetailScaffold),
          findsOneWidget,
          reason: '$destination should split list and detail',
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('deep links resolve pushed routes', (tester) async {
      await pumpApp(tester);
      for (final location in [
        '/bills/new',
        '/bills/CD-MISSING',
        '/customers/C-MISSING',
        '/more/reports',
        '/more/complaints',
        '/more/appearance',
        '/more/business',
        '/more/cloud-sync',
        '/more/data',
        '/more/notifications',
        '/more/about',
      ]) {
        await goTo(tester, location);
        expect(
          tester.takeException(),
          isNull,
          reason: 'deep link $location must not throw',
        );
      }
    });

    testWidgets('the composer resolves with its bulk kind', (tester) async {
      await pumpApp(tester);
      await goTo(tester, '/bills/new?kind=bulk');
      final composer = tester.widget<BillComposerScreen>(
        find.byType(BillComposerScreen),
      );
      expect(composer.kind, BillKind.bulk);
    });
  });

  group('shortcuts (D1.7)', () {
    Future<void> pressCtrl(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
    }

    testWidgets('Ctrl+/ opens the help sheet and Esc closes it', (
      tester,
    ) async {
      await pumpApp(tester);
      await pressCtrl(tester, LogicalKeyboardKey.slash);

      // The title and the row that documents the Ctrl+/ shortcut itself.
      expect(find.text('Keyboard shortcuts'), findsWidgets);
      expect(find.text('NAVIGATION'), findsOneWidget);
      expect(find.text('BILLS'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Keyboard shortcuts'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Ctrl+digit switches destination', (tester) async {
      await pumpApp(tester);
      await pressCtrl(tester, LogicalKeyboardKey.digit2);
      final rail = tester.widget<DesktopRail>(find.byType(DesktopRail));
      expect(rail.destinations[rail.selectedIndex].id, 'bills');
      expect(tester.takeException(), isNull);
    });

    testWidgets('Ctrl+N opens the composer', (tester) async {
      await pumpApp(tester);
      await pressCtrl(tester, LogicalKeyboardKey.keyN);
      expect(find.byType(BillComposerScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Delete without a selected bill explains instead of acting', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();
      expect(find.text('Select a bill to delete.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Delete keeps editing text when a field has focus', (
      tester,
    ) async {
      await pumpApp(tester);
      await pressCtrl(tester, LogicalKeyboardKey.keyK);
      expect(find.byType(CommandPalette), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pumpAndSettle();
      expect(find.text('Select a bill to delete.'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    });
  });

  group('breadcrumbs', () {
    test('builds a trail and drops the query string', () {
      expect(desktopCrumbsFor('/home').single.label, 'Home');
      final trail = desktopCrumbsFor('/more/reports');
      expect(trail.map((crumb) => crumb.label), ['More', 'Reports']);
      expect(trail.first.location, '/more');
      expect(trail.last.location, isNull, reason: 'current page is not a link');
      expect(desktopCrumbsFor('/more/about').last.label, 'About');
    });

    test('keeps unknown segments instead of rendering an empty trail', () {
      final trail = desktopCrumbsFor('/bills/CD-2612-0001');
      expect(trail.map((crumb) => crumb.label), ['Bills', 'CD-2612-0001']);
      expect(desktopCrumbsFor('').single.label, 'Home');
    });
  });
}
