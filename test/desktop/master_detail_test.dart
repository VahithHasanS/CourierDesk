import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/preferences/ui_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/widgets/desktop/master_detail_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The splitter is the difference between a fixed tablet layout and a real
/// desktop workspace: it must resize by mouse and keyboard, persist per screen
/// and never collapse a pane below a usable width.
void main() {
  const masterKey = Key('master');
  const detailKey = Key('detail');
  const asideKey = Key('aside');
  const placeholderKey = Key('placeholder');

  Future<SharedPreferences> pump(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
    Widget? detail,
    Widget? aside,
    Map<String, Object> stored = const {},
    VoidCallback? onDetailClosed,
  }) async {
    SharedPreferences.setMockInitialValues(stored);
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: MasterDetailScaffold(
              storageKey: 'test',
              master: const ColoredBox(
                key: masterKey,
                color: Colors.blue,
                child: SizedBox.expand(),
              ),
              detail: detail,
              aside: aside,
              detailPlaceholder: const ColoredBox(
                key: placeholderKey,
                color: Colors.grey,
                child: SizedBox.expand(),
              ),
              onDetailClosed: onDetailClosed,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return prefs;
  }

  double widthOf(WidgetTester tester, Key key) =>
      tester.getSize(find.byKey(key)).width;

  Finder splitter() => find.bySemanticsLabel('Resize list pane');

  Future<void> dragSplitter(WidgetTester tester, double dx) async {
    final gesture = await tester.startGesture(tester.getCenter(splitter()));
    // Several moves: the first one starts the drag, the rest are updates.
    for (var i = 0; i < 4; i++) {
      await gesture.moveBy(Offset(dx / 4, 0));
      await tester.pump();
    }
    await gesture.up();
    await tester.pump();
  }

  group('responsive modes', () {
    testWidgets('wide shows list and detail side by side', (tester) async {
      await pump(
        tester,
        detail: const ColoredBox(
          key: detailKey,
          color: Colors.green,
          child: SizedBox.expand(),
        ),
      );
      expect(find.byKey(masterKey), findsOneWidget);
      expect(find.byKey(detailKey), findsOneWidget);
      expect(widthOf(tester, masterKey), 440);
    });

    testWidgets('compact shows only the master', (tester) async {
      await pump(
        tester,
        size: const Size(900, 700),
        detail: const ColoredBox(
          key: detailKey,
          color: Colors.green,
          child: SizedBox.expand(),
        ),
      );
      expect(find.byKey(masterKey), findsOneWidget);
      expect(find.byKey(detailKey), findsNothing);
      expect(splitter(), findsNothing);
    });

    testWidgets('no detail shows the placeholder', (tester) async {
      await pump(tester);
      expect(find.byKey(placeholderKey), findsOneWidget);
    });

    testWidgets('the aside appears only at ultra width', (tester) async {
      const aside = ColoredBox(
        key: asideKey,
        color: Colors.orange,
        child: SizedBox.expand(),
      );
      await pump(tester, size: const Size(1600, 900), aside: aside);
      expect(find.byKey(asideKey), findsNothing);

      await pump(tester, size: const Size(1900, 1000), aside: aside);
      expect(find.byKey(asideKey), findsOneWidget);
      expect(widthOf(tester, asideKey), 320);
    });
  });

  group('splitter', () {
    testWidgets('dragging resizes and persists the master pane', (
      tester,
    ) async {
      final prefs = await pump(tester);
      await dragSplitter(tester, 60);
      await tester.pumpAndSettle();

      expect(
        widthOf(tester, masterKey),
        greaterThan(440),
        reason: 'dragging right widens the list pane',
      );
      expect(
        UiPreferences(prefs).splitterWidth('test'),
        widthOf(tester, masterKey),
        reason: 'the persisted width is what the user sees',
      );
    });

    testWidgets('dragging is clamped to a usable detail width', (tester) async {
      await pump(tester, size: const Size(1000, 700));
      await dragSplitter(tester, 2000);
      await tester.pumpAndSettle();
      // 1000 - detailMin(420) = 580, above masterMax, so masterMax wins.
      expect(widthOf(tester, masterKey), 560);

      await dragSplitter(tester, -2000);
      await tester.pumpAndSettle();
      expect(widthOf(tester, masterKey), 360);
    });

    testWidgets('a remembered width is restored', (tester) async {
      await pump(tester, stored: {'desktop.split.test': 520.0});
      expect(widthOf(tester, masterKey), 520);
    });

    testWidgets('arrow keys resize and persist', (tester) async {
      final prefs = await pump(tester);
      await tester.tap(splitter());
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(widthOf(tester, masterKey), 456);
      expect(UiPreferences(prefs).splitterWidth('test'), 456);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(widthOf(tester, masterKey), 408);
    });

    testWidgets('Home and End jump to the limits', (tester) async {
      await pump(tester);
      await tester.tap(splitter());
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(widthOf(tester, masterKey), 560);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(widthOf(tester, masterKey), 360);
    });

    testWidgets('double-click restores the default width', (tester) async {
      final prefs = await pump(tester, stored: {'desktop.split.test': 520.0});
      expect(widthOf(tester, masterKey), 520);

      await tester.tap(splitter());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(splitter());
      await tester.pumpAndSettle();

      expect(widthOf(tester, masterKey), 440);
      expect(UiPreferences(prefs).splitterWidth('test'), 440);
    });
  });

  testWidgets('closing the detail returns focus to the list', (tester) async {
    final open = ValueNotifier<bool>(true);
    addTearDown(open.dispose);

    SharedPreferences.setMockInitialValues({});
    final prefs = AppPreferences(await SharedPreferences.getInstance());
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: () => open.value = false,
                  child: const Text('toggle'),
                ),
                Expanded(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: open,
                    builder: (context, isOpen, _) => MasterDetailScaffold(
                      storageKey: 'focus',
                      master: const SizedBox.expand(),
                      detail: isOpen
                          ? const ColoredBox(
                              key: detailKey,
                              color: Colors.green,
                              child: SizedBox.expand(),
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(detailKey), findsOneWidget);

    final masterFocus = tester
        .widgetList<Focus>(find.byType(Focus))
        .firstWhere(
          (widget) => widget.focusNode?.debugLabel == 'master-detail-master',
        );
    masterFocus.focusNode!.requestFocus();
    await tester.pump();

    await tester.tap(find.text('toggle'));
    await tester.pump();

    expect(find.byKey(detailKey), findsNothing);
    expect(FocusManager.instance.primaryFocus, masterFocus.focusNode);
  });
}
