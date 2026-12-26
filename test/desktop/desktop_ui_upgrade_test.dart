import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/core/widgets/desktop/desktop_stats_strip.dart';
import 'package:courierdesk/core/widgets/desktop/desktop_tracking_stepper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// UI upgrade (2026-12-26): shared desktop components behind the concept
/// restyle — KPI card strips, highlighted stat cells and the tracking
/// stepper shown on the desktop bill detail.
void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(
          const ThemeSettings(palette: AppPalette.emerald),
          Brightness.light,
        ),
        home: Scaffold(
          body: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('card-style stats strip renders each figure as its own card', (
    tester,
  ) async {
    await pump(
      tester,
      const DesktopStatsStrip(
        cardStyle: true,
        semanticsLabel: 'Customers: 3 total',
        cells: [
          DesktopStatCellData(label: 'Customers', value: '3'),
          DesktopStatCellData(label: 'With dues', value: '2', highlight: true),
        ],
      ),
    );
    expect(find.text('3'), findsOneWidget);
    expect(find.text('With dues'), findsOneWidget);
    expect(find.bySemanticsLabel('Customers: 3 total'), findsOneWidget);
  });

  testWidgets('stepper marks completed, current and future stages', (
    tester,
  ) async {
    await pump(
      tester,
      const DesktopTrackingStepper(status: ShipmentStatus.inTransit),
    );
    expect(find.text('Booked'), findsOneWidget);
    expect(find.text('In transit'), findsOneWidget);
    expect(find.text('Delivered'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Tracking status: In transit'),
      findsOneWidget,
    );
  });

  testWidgets('RTO shows a terminal label instead of a forward stage', (
    tester,
  ) async {
    await pump(
      tester,
      const DesktopTrackingStepper(status: ShipmentStatus.rto),
    );
    expect(find.text('Returned to origin (RTO)'), findsOneWidget);
    expect(find.bySemanticsLabel('Tracking status: RTO'), findsOneWidget);
  });
}
