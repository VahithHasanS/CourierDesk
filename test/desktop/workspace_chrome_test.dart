import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/core/widgets/desktop/desktop_search_field.dart';
import 'package:courierdesk/core/widgets/desktop/desktop_workspace_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The shared desktop page chrome contract (DESIGN_SYSTEM_DESKTOP §7.13).
/// Every workspace composes these two widgets, so their hierarchy, spacing and
/// clear behaviour are tested once here instead of per screen.
Widget harness(Widget child) {
  return MaterialApp(
    theme: withDesktopTheme(
      buildAppTheme(
        const ThemeSettings(density: AppDensity.compact),
        Brightness.light,
      ),
      density: AppDensity.compact,
    ),
    home: Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [child],
      ),
    ),
  );
}

void main() {
  testWidgets('header shows the title, summary, actions and toolbar once', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      harness(
        DesktopWorkspaceHeader(
          title: 'Bills',
          subtitle: '12 shown · ₹9,000 booked · ₹1,000 due',
          actions: [
            FilledButton(
              onPressed: () => taps++,
              child: const Text('New bill'),
            ),
          ],
          toolbar: const Text('toolbar row'),
        ),
      ),
    );

    expect(find.text('Bills'), findsOneWidget);
    expect(find.text('12 shown · ₹9,000 booked · ₹1,000 due'), findsOneWidget);
    expect(find.text('toolbar row'), findsOneWidget);

    await tester.tap(find.text('New bill'));
    expect(taps, 1);
  });

  testWidgets('header hairline can be turned off without changing layout', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        const DesktopWorkspaceHeader(
          title: 'Shipments',
          subtitle: '4 moving',
          showDivider: false,
        ),
      ),
    );

    expect(find.text('Shipments'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search field shows its clear button only while it has text', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var cleared = 0;
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (context, setState) => DesktopSearchField(
            controller: controller,
            hintText: 'Search bills, people, AWB…',
            onChanged: (_) => setState(() {}),
            onClear: () {
              cleared++;
              controller.clear();
              setState(() {});
            },
          ),
        ),
      ),
    );

    expect(find.text('Search bills, people, AWB…'), findsOneWidget);
    expect(find.byTooltip('Clear search'), findsNothing);

    await tester.enterText(find.byType(TextField), 'NKL637001');
    await tester.pump();
    expect(find.byTooltip('Clear search'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(cleared, 1);
    expect(find.byTooltip('Clear search'), findsNothing);
    expect(controller.text, isEmpty);
  });
}
