import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/core/widgets/desktop/desktop_filter_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The toolbar filter chip shared by every desktop workspace.
///
/// Its contract: shrink-wrap (a `Container(alignment:)` inside a `Wrap`
/// expands to the run width, which turned filter rows into stacked bars), the
/// shared control height, and keyboard operation.
Widget harness(Widget child) {
  return MaterialApp(
    theme: withDesktopTheme(
      buildAppTheme(
        const ThemeSettings(density: AppDensity.comfortable),
        Brightness.light,
      ),
      density: AppDensity.comfortable,
    ),
    home: Scaffold(
      body: Center(
        child: SizedBox(width: 700, child: Wrap(spacing: 8, children: [child])),
      ),
    ),
  );
}

void main() {
  testWidgets('chip is as wide as its label, never the whole toolbar', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(DesktopFilterChip(label: 'Cash', selected: false, onTap: () {})),
    );

    final size = tester.getSize(find.byType(DesktopFilterChip));
    expect(size.width, lessThan(160), reason: 'chip expanded to the run width');
    expect(size.height, 36, reason: 'chip must match the toolbar height');
    expect(size.width, greaterThan(48), reason: 'chip must keep its padding');
  });

  testWidgets('selected chip is wider only by its weight, still wrapped', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(DesktopFilterChip(label: 'Cash', selected: true, onTap: () {})),
    );

    final size = tester.getSize(find.byType(DesktopFilterChip));
    expect(size.width, lessThan(160));
    expect(size.height, 36);
  });

  testWidgets('Enter and Space activate the chip from the keyboard', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      harness(
        DesktopFilterChip(
          label: 'Only dues',
          selected: false,
          onTap: () => taps++,
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(taps, 1);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(taps, 2);
  });

  testWidgets('reports its selection to semantics', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(DesktopFilterChip(label: 'Credit', selected: true, onTap: () {})),
    );

    // Address the chip's own semantics widget (the ink response merges its
    // label with the parent, which would duplicate it in an exact match).
    final chipSemantics = find.descendant(
      of: find.byType(DesktopFilterChip),
      matching: find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.label == 'Credit',
      ),
    );
    // Button + selected state: a screen reader hears both, so selection is
    // never signalled by colour alone. Tap/focus come from the ink response
    // and the focus wrapper.
    expect(
      tester.getSemantics(chipSemantics),
      matchesSemantics(
        label: 'Credit',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });
}
