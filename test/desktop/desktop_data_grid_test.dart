import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/preferences/ui_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/core/widgets/desktop/data_grid/desktop_data_grid.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The grid is the foundation of every desktop workspace, so its behaviour is
/// pinned here: sorting, column preferences (persisted), selection, keyboard
/// navigation, states and virtualisation of 10 000 rows.
class _Record {
  const _Record(this.id, this.name, this.city, this.amountPaise, this.day);

  final String id;
  final String name;
  final String city;
  final int amountPaise;
  final int day;
}

void main() {
  List<_Record> records(int count) => [
    for (var i = 0; i < count; i++)
      _Record(
        'r$i',
        'Customer ${i.toString().padLeft(5, '0')}',
        ['Namakkal', 'Salem', 'Chennai', 'Madurai'][i % 4],
        (i * 137) % 100000,
        i % 28,
      ),
  ];

  late int cellBuilds;

  List<DesktopGridColumn<_Record>> columns() => [
    DesktopGridColumn(
      id: 'name',
      label: 'Customer',
      width: 180,
      cell: (context, row) {
        cellBuilds++;
        return Text(row.name);
      },
      sortKey: (row) => row.name,
    ),
    DesktopGridColumn(
      id: 'city',
      label: 'City',
      width: 120,
      cell: (context, row) => Text(row.city),
      sortKey: (row) => row.city,
    ),
    DesktopGridColumn(
      id: 'amount',
      label: 'Amount',
      width: 120,
      numeric: true,
      cell: (context, row) => Text('₹${row.amountPaise / 100}'),
      sortKey: (row) => row.amountPaise,
    ),
    DesktopGridColumn(
      id: 'day',
      label: 'Day',
      width: 80,
      hideable: false,
      cell: (context, row) => Text('${row.day}'),
      sortKey: (row) => row.day,
    ),
  ];

  Future<SharedPreferences> pump(
    WidgetTester tester, {
    List<_Record>? rows,
    Size size = const Size(1280, 800),
    double textScale = 1,
    bool loading = false,
    String? error,
    VoidCallback? onRetry,
    List<DesktopGridAction<_Record>> actions = const [],
    ValueNotifier<Set<String>>? selection,
    ValueChanged<_Record>? onActivate,
    Map<String, Object> stored = const {},
    String storageKey = 'test-grid',
    double? gridWidth,
  }) async {
    SharedPreferences.setMockInitialValues(stored);
    final prefs = await SharedPreferences.getInstance();
    final appPrefs = AppPreferences(prefs);
    cellBuilds = 0;

    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final settings = ThemeSettings(density: AppDensity.compact);
    final data = rows ?? records(30);
    final selected = selection ?? ValueNotifier<Set<String>>(<String>{});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appPreferencesProvider.overrideWithValue(appPrefs)],
        child: MaterialApp(
          theme: withDesktopTheme(
            buildAppTheme(settings, Brightness.light),
            density: AppDensity.compact,
          ),
          home: Scaffold(
            body: ValueListenableBuilder<Set<String>>(
              valueListenable: selected,
              builder: (context, selectedKeys, _) {
                final grid = DesktopDataGrid<_Record>(
                  storageKey: storageKey,
                  columns: columns(),
                  rows: data,
                  rowKey: (row) => row.id,
                  selectedKeys: selectedKeys,
                  onSelectionChanged: (next) => selected.value = next,
                  onRowActivate: onActivate,
                  actions: actions,
                  loading: loading,
                  errorMessage: error,
                  onRetry: onRetry,
                  emptyTitle: 'No bills here yet',
                  emptyMessage:
                      'Book the first parcel and it will appear here.',
                );
                return gridWidth == null
                    ? grid
                    : SizedBox(width: gridWidth, child: grid);
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return prefs;
  }

  DesktopGridLayout? layoutOf(SharedPreferences prefs) =>
      DesktopGridLayout.fromJson(UiPreferences(prefs).gridLayout('test-grid'));

  Finder grid() => find.byType(DesktopDataGrid<_Record>);

  /// Taps and lets the tap recognizer resolve (it waits out the double-tap
  /// window before firing).
  Future<void> tapRow(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump(const Duration(milliseconds: 200));
  }

  group('rendering', () {
    testWidgets('shows the header and the rows', (tester) async {
      await pump(tester, rows: records(3));
      expect(find.text('Customer'), findsOneWidget);
      expect(find.text('City'), findsOneWidget);
      expect(find.text('Amount'), findsOneWidget);
      expect(find.textContaining('Customer 00000'), findsOneWidget);
      expect(find.textContaining('Customer 00002'), findsOneWidget);
    });

    testWidgets('only builds visible cells for 10 000 rows', (tester) async {
      await pump(tester, rows: records(10000));
      expect(find.textContaining('Customer 00000'), findsOneWidget);
      final builtOnFirstFrame = cellBuilds;
      // 10 000 rows × 4 columns would be 40 000 cells. Measured on a
      // 1600×900 window: 186 cells on the first frame and 420 after an
      // 8 000 px scroll, so the bounds below leave room for font/layout
      // differences while still failing if the grid ever materialises rows.
      expect(builtOnFirstFrame, lessThan(400));

      await tester.drag(grid(), const Offset(0, -4000));
      await tester.pump();
      expect(cellBuilds, lessThan(2000));
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at 900 px with text scale 2.0', (tester) async {
      await pump(
        tester,
        size: const Size(900, 600),
        textScale: 2.0,
        rows: records(20),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('sorting', () {
    testWidgets('tap cycles ascending, descending, off', (tester) async {
      await pump(tester, rows: records(3));

      await tester.tap(find.text('Customer'));
      await tester.pump();
      // Ascending: 00000, 00001, 00002
      var first = tester.getTopLeft(find.textContaining('Customer 00000')).dy;
      var last = tester.getTopLeft(find.textContaining('Customer 00002')).dy;
      expect(first, lessThan(last));

      await tester.tap(find.text('Customer'));
      await tester.pump();
      first = tester.getTopLeft(find.textContaining('Customer 00000')).dy;
      last = tester.getTopLeft(find.textContaining('Customer 00002')).dy;
      expect(first, greaterThan(last));

      await tester.tap(find.text('Customer'));
      await tester.pump();
      final persisted = layoutOf(await SharedPreferences.getInstance());
      expect(persisted?.sort, isNull);
    });

    testWidgets('sorts numerically by the sort key', (tester) async {
      await pump(tester, rows: records(30));
      await tester.tap(find.text('Amount'));
      await tester.pump();
      // The smallest generated amount ((0*137)%100000 = 0) comes first.
      final firstRow = tester.getTopLeft(find.text('₹0.0')).dy;
      final secondRow = tester.getTopLeft(find.text('₹1.37')).dy;
      expect(firstRow, lessThan(secondRow));
    });
  });

  group('column preferences', () {
    testWidgets('hiding a column persists', (tester) async {
      final prefs = await pump(tester);
      await tester.tap(find.byTooltip('Column options').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hide column'));
      await tester.pumpAndSettle();

      expect(find.text('Customer'), findsNothing);
      expect(find.text('City'), findsOneWidget);
      expect(layoutOf(prefs)?.hidden, {'name'});
    });

    testWidgets('moving a column reorders and persists', (tester) async {
      final prefs = await pump(tester);
      await tester.tap(find.byTooltip('Column options').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Move right'));
      await tester.pumpAndSettle();

      final order = layoutOf(prefs)!.order;
      expect(order.indexOf('city'), lessThan(order.indexOf('name')));
    });

    testWidgets('a non-hideable column has the action disabled', (
      tester,
    ) async {
      await pump(tester);
      // Day is the last visible column and is not hideable.
      await tester.tap(find.byTooltip('Column options').last);
      await tester.pumpAndSettle();
      final item = tester.widget<PopupMenuItem<String>>(
        find.ancestor(
          of: find.text('Hide column'),
          matching: find.byType(PopupMenuItem<String>),
        ),
      );
      expect(item.enabled, isFalse);
    });

    testWidgets('dragging the handle resizes and persists', (tester) async {
      final prefs = await pump(tester);
      final handle = find.byType(GestureDetector).last;
      // Find the resize handle by its cursor region instead.
      final resize = find.byWidgetPredicate(
        (widget) =>
            widget is MouseRegion &&
            widget.cursor == SystemMouseCursors.resizeColumn,
      );
      expect(resize, findsWidgets);
      final widthBefore = tester.getSize(find.text('Customer').first).width;
      await tester.drag(resize.first, const Offset(40, 0));
      await tester.pumpAndSettle();
      final widthAfter = tester.getSize(find.text('Customer').first).width;
      expect(widthAfter, greaterThan(widthBefore));
      expect(layoutOf(prefs)?.widths['name'], greaterThan(180));
      expect(handle, findsWidgets);
    });

    testWidgets('a stored layout is restored on mount', (tester) async {
      await pump(
        tester,
        stored: {
          'desktop.grid.test-grid': '{"widths":{"name":220.0},"order":["city","name","amount","day"],"hidden":["day"]}',
        },
      );
      // Hidden day column.
      expect(find.text('Day'), findsNothing);
      // City moved before Customer.
      final city = tester.getTopLeft(find.text('City')).dx;
      final customer = tester.getTopLeft(find.text('Customer')).dx;
      expect(city, lessThan(customer));
    });

    testWidgets('a corrupt stored layout falls back to defaults', (
      tester,
    ) async {
      await pump(tester, stored: {'desktop.grid.test-grid': 'not json'});
      expect(find.text('Customer'), findsOneWidget);
      expect(find.text('Day'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('selection and activation', () {
    testWidgets('tap selects a single row', (tester) async {
      final selection = ValueNotifier<Set<String>>({});
      await pump(tester, rows: records(3), selection: selection);
      await tapRow(tester, find.textContaining('Customer 00001'));
      expect(selection.value, {'r1'});
    });

    testWidgets('ctrl+click toggles a row', (tester) async {
      final selection = ValueNotifier<Set<String>>({'r0'});
      await pump(tester, rows: records(3), selection: selection);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tapRow(tester, find.textContaining('Customer 00001'));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(selection.value, {'r0', 'r1'});

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tapRow(tester, find.textContaining('Customer 00000'));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(selection.value, {'r1'});
    });

    testWidgets('double click activates', (tester) async {
      _Record? activated;
      await pump(
        tester,
        rows: records(3),
        onActivate: (row) => activated = row,
      );
      await tester.tap(find.textContaining('Customer 00001'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.textContaining('Customer 00001'));
      await tester.pumpAndSettle();
      expect(activated?.id, 'r1');
    });

    testWidgets('arrow keys move the focus and Enter activates it', (
      tester,
    ) async {
      _Record? activated;
      await pump(
        tester,
        rows: records(3),
        onActivate: (row) => activated = row,
      );
      await tapRow(tester, find.textContaining('Customer 00000'));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(activated?.id, 'r1');
    });

    testWidgets('hover shows row actions and they run', (tester) async {
      _Record? printed;
      await pump(
        tester,
        rows: records(3),
        actions: [
          DesktopGridAction(
            id: 'print',
            label: 'Print',
            icon: Icons.print_rounded,
            onRun: (context, row) => printed = row,
          ),
        ],
      );
      // The focused row shows its actions; other rows only on hover.
      expect(find.byTooltip('Print'), findsOneWidget);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      await mouse.moveTo(
        tester.getCenter(find.textContaining('Customer 00002')),
      );
      await tester.pump();
      expect(find.byTooltip('Print'), findsNWidgets(2));
      await tester.tap(find.byTooltip('Print').last);
      await tester.pump();
      expect(printed?.id, 'r2');
    });
  });

  group('states', () {
    testWidgets('empty shows the title, message and action', (tester) async {
      await pump(tester, rows: const []);
      expect(find.text('No bills here yet'), findsOneWidget);
      expect(
        find.text('Book the first parcel and it will appear here.'),
        findsOneWidget,
      );
      // Header still visible so columns can be configured.
      expect(find.text('Customer'), findsOneWidget);
    });

    testWidgets('error shows the message and retries', (tester) async {
      var retried = 0;
      await pump(
        tester,
        rows: const [],
        error: 'The database is busy.',
        onRetry: () => retried++,
      );
      expect(find.text('Could not load this list'), findsOneWidget);
      expect(find.text('The database is busy.'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      expect(retried, 1);
    });

    testWidgets('loading shows skeleton rows, not data', (tester) async {
      await pump(tester, rows: records(3), loading: true);
      expect(find.textContaining('Customer 00000'), findsNothing);
      expect(find.text('Customer'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('layout model', () {
    test('round-trips and tolerates partial values', () {
      const layout = DesktopGridLayout(
        widths: {'name': 200},
        order: ['city', 'name'],
        hidden: {'day'},
        sort: DesktopGridSort('name', ascending: false),
      );
      final restored = DesktopGridLayout.fromJson(layout.toJson())!;
      expect(restored.widths, {'name': 200});
      expect(restored.order, ['city', 'name']);
      expect(restored.hidden, {'day'});
      expect(restored.sort, layout.sort);

      expect(DesktopGridLayout.fromJson(null), isNull);
      final partial = DesktopGridLayout.fromJson({
        'widths': {'bad': 'x', 'zero': 0, 'ok': 120},
        'order': ['a', 3],
        'hidden': ['h', null],
        'sort': {'column': ''},
      })!;
      expect(partial.widths, {'ok': 120});
      expect(partial.order, ['a']);
      expect(partial.hidden, {'h'});
      expect(partial.sort, isNull);
    });
  });
  group('column fitting', () {
    testWidgets(
      'columns grow to fill a wide pane instead of leaving dead space',
      (tester) async {
        await pump(tester, gridWidth: 900, storageKey: 'grow-grid');
        final gridRect = tester.getRect(grid());
        // The last column reaches the right edge: no unused half of the table.
        final day = tester.getRect(find.text('Day'));
        expect(day.right, greaterThan(gridRect.right - 120));
        expect(day.right, lessThanOrEqualTo(gridRect.right + 1));
      },
    );

    testWidgets('columns shrink to the pane so no header is cut off', (
      tester,
    ) async {
      // Base widths total 500 px; a 420 px pane must fit them (headers stay
      // whole) rather than slicing the last column at the edge.
      await pump(tester, gridWidth: 420, storageKey: 'shrink-grid');
      final gridRect = tester.getRect(grid());
      for (final label in ['Customer', 'City', 'Amount', 'Day']) {
        final rect = tester.getRect(find.text(label));
        expect(
          rect.right,
          lessThanOrEqualTo(gridRect.right + 1),
          reason: '$label is clipped by the pane',
        );
        expect(
          rect.left,
          greaterThanOrEqualTo(gridRect.left - 1),
          reason: '$label starts outside the pane',
        );
      }
    });

    testWidgets(
      'a pane narrower than the minimums scrolls instead of ellipsising',
      (tester) async {
        await pump(tester, gridWidth: 200, storageKey: 'scroll-grid');
        // The fit refuses to starve a header, so the table keeps its widths and
        // the pane scrolls: the first header stays whole and inside.
        final gridRect = tester.getRect(grid());
        final name = tester.getRect(find.text('Customer'));
        expect(name.left, greaterThanOrEqualTo(gridRect.left - 1));
        expect(
          tester.getRect(find.text('Day')).right,
          greaterThan(gridRect.right),
        );
      },
    );
  });
}
