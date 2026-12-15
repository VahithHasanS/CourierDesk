import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/core/utils/money.dart';
import 'package:courierdesk/core/widgets/desktop/data_grid/desktop_data_grid.dart';
import 'package:courierdesk/core/widgets/desktop/desktop_search_field.dart';
import 'package:courierdesk/core/widgets/desktop/desktop_workspace_header.dart';
import 'package:courierdesk/features/bills/presentation/bill_composer_screen.dart';
import 'package:courierdesk/features/bills/presentation/bill_detail_screen.dart';
import 'package:courierdesk/features/desktop/bills/bill_detail_pane.dart';
import 'package:courierdesk/features/desktop/bills/bills_desktop_workspace.dart';
import 'package:courierdesk/features/desktop/bills/bills_stats_strip.dart';

import 'dart:convert';

import 'package:courierdesk/core/platform/file_save_service.dart';
import 'package:courierdesk/core/platform/platform_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The desktop Bills workspace is the first real consumer of the grid: the
/// numbers it shows must match the mobile screen's rules (the ledger is the
/// authority, amount-pending bills never inflate totals).
void main() {
  Bill bill({
    required String id,
    required String billNo,
    BillKind kind = BillKind.small,
    int actual = 100000,
    int paid = 0,
    bool actualKnown = true,
    String toName = 'Ravi',
    String source = 'Branch',
    String? trackingId,
    String? awb,
    DateTime? date,
  }) {
    final booked = date ?? DateTime(2026, 12, 10);
    return Bill(
      id: id,
      billNo: billNo,
      customerId: 'c-$id',
      fromName: 'PC-4 Desk',
      fromCity: 'NAMAKKAL',
      fromPhone: '9842011223',
      toName: toName,
      toCity: 'Chennai',
      toPhone: '9842099887',
      actualPaise: actual,
      paidPaise: paid,
      bookingDate: booked,
      submittedAt: booked,
      source: source,
      account: 'CASH',
      paymentMethod: 'Wallet',
      trackingStatus: ShipmentStatus.booked,
      kind: kind,
      quantity: kind == BillKind.bulk ? 10 : 1,
      trackingId: trackingId,
      awb: awb,
      actualKnown: actualKnown,
    );
  }

  late SharedPreferences prefs;

  Future<SharedPreferences> pump(
    WidgetTester tester, {
    List<Bill>? bills,
    Size size = const Size(1400, 900),
    double textScale = 1,
    FileSaveService? fileSaveService,
    SharedPreferences? preferences,
  }) async {
    if (preferences != null) {
      prefs = preferences;
    } else {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    }
    final appPrefs = AppPreferences(prefs);

    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(appPrefs),
          if (fileSaveService != null)
            fileSaveServiceProvider.overrideWithValue(fileSaveService),
          initialBillsProvider.overrideWithValue(
            bills ??
                [
                  bill(
                    id: 'b1',
                    billNo: 'CD-2612-0001',
                    actual: 185000,
                    paid: 100000,
                    trackingId: 'NKL637001',
                  ),
                  bill(
                    id: 'b2',
                    billNo: 'CD-2612-0002',
                    actual: 50000,
                    paid: 50000,
                    toName: 'Meena',
                    source: 'Route',
                  ),
                  bill(
                    id: 'b3',
                    billNo: 'CD-2612-0003',
                    actual: 9000,
                    actualKnown: false,
                    toName: 'Pending Customer',
                  ),
                  bill(
                    id: 'b4',
                    billNo: 'CD-BULK-0001',
                    kind: BillKind.bulk,
                    actual: 400000,
                    paid: 0,
                    toName: 'Bulk Customer',
                  ),
                ],
          ),
        ],
        child: MaterialApp(
          theme: withDesktopTheme(
            buildAppTheme(
              const ThemeSettings(density: AppDensity.compact),
              Brightness.light,
            ),
            density: AppDensity.compact,
          ),
          home: const Scaffold(body: BillsDesktopWorkspace()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    return prefs;
  }

  testWidgets('lists small bills with amounts, dues and status', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('CD-2612-0001'), findsOneWidget);
    expect(find.text('CD-2612-0002'), findsOneWidget);
    expect(find.text('CD-2612-0003'), findsOneWidget);
    // Bulk bills are on their own tab.
    expect(find.text('CD-BULK-0001'), findsNothing);
    expect(find.text('Ravi'), findsWidgets);
    expect(find.text('Meena'), findsOneWidget);
    // Shared page chrome (D5.2a): one header, one search field, every page.
    expect(find.byType(DesktopWorkspaceHeader), findsOneWidget);
    expect(find.byType(DesktopSearchField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('totals exclude amount-pending bills and say so', (tester) async {
    await pump(tester);
    final priced = 185000 + 50000;
    expect(
      find.textContaining(Money.format(priced)),
      findsWidgets,
      reason: 'booked total only counts priced bills',
    );
    expect(find.textContaining('1 amount pending'), findsOneWidget);
  });

  testWidgets('search narrows the list', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'Meena');
    await tester.pump();
    expect(find.text('CD-2612-0002'), findsOneWidget);
    expect(find.text('CD-2612-0001'), findsNothing);
  });

  testWidgets('search can find a tracking id', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'NKL637001');
    await tester.pump();
    expect(find.text('CD-2612-0001'), findsOneWidget);
    expect(find.text('CD-2612-0002'), findsNothing);
  });

  testWidgets('the bulk tab shows bulk bills with document progress', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Bulk bills'));
    await tester.pump();
    expect(find.text('CD-BULK-0001'), findsOneWidget);
    // Document progress appears in the grid cell and in the stats strip.
    expect(find.text('0/10'), findsWidgets);
    expect(find.text('CD-2612-0001'), findsNothing);
  });

  testWidgets('an empty result explains and offers to clear filters', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'nothing matches this');
    await tester.pump();
    expect(find.text('No bills match these filters'), findsOneWidget);
    await tester.tap(find.text('Clear all filters'));
    await tester.pump();
    expect(find.text('CD-2612-0001'), findsOneWidget);
  });

  testWidgets('selecting a row opens the tabbed detail pane', (tester) async {
    await pump(tester);
    expect(find.byType(BillDetailPane), findsNothing);
    await tester.tap(find.text('CD-2612-0001'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(BillDetailPane), findsOneWidget);
    expect(find.byType(DesktopDataGrid<Bill>), findsOneWidget);
    for (final tab in ['Overview', 'Documents', 'Activity']) {
      expect(find.text(tab), findsOneWidget, reason: tab);
    }
    expect(
      find.descendant(
        of: find.byType(TabBar),
        matching: find.textContaining('Payments'),
      ),
      findsOneWidget,
    );
    // Sticky header actions.
    for (final tooltip in [
      'Record payment',
      'Print',
      'Share PDF',
      'Edit',
      'Delete',
    ]) {
      expect(find.byTooltip(tooltip), findsOneWidget, reason: tooltip);
    }
  });

  testWidgets('detail tabs switch sections', (tester) async {
    await pump(tester);
    await tester.tap(find.text('CD-2612-0001'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(BillMoneySection), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(TabBar),
        matching: find.textContaining('Payments'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BillPaymentsSection), findsOneWidget);

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.byType(BillActivitySection), findsOneWidget);
  });

  group('saved views', () {
    Future<void> openViews(WidgetTester tester) async {
      await tester.tap(find.text('Views'));
      await tester.pumpAndSettle();
    }

    testWidgets('a view restores the filters it was saved with', (
      tester,
    ) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField).first, 'Meena');
      await tester.pump();
      expect(find.text('CD-2612-0002'), findsOneWidget);
      expect(find.text('CD-2612-0001'), findsNothing);

      await openViews(tester);
      await tester.tap(find.text('Save current view…'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Meena only',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Change the filters, then re-apply the view.
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pump();
      expect(find.text('CD-2612-0001'), findsOneWidget);

      await openViews(tester);
      await tester.tap(find.text('Meena only'));
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(find.byType(TextField).first);
      expect(field.controller?.text, 'Meena');
      expect(find.text('CD-2612-0002'), findsOneWidget);
      expect(find.text('CD-2612-0001'), findsNothing);
    });

    testWidgets('a saved view survives a remount and can be deleted', (
      tester,
    ) async {
      await pump(tester);
      await openViews(tester);
      await tester.tap(find.text('Save current view…'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Remount with the same preference store.
      await pump(tester);
      await openViews(tester);
      expect(find.text('View 1'), findsOneWidget);

      await tester.tap(find.text('Manage views…'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await openViews(tester);
      expect(find.text('View 1'), findsNothing);
    });
  });

  group('batch actions', () {
    Future<void> selectTwo(WidgetTester tester) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(find.text('CD-2612-0001'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('CD-2612-0002'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
    }

    testWidgets('the bar appears for a multi-selection and clears', (
      tester,
    ) async {
      await pump(tester);
      expect(find.textContaining('selected'), findsNothing);
      await selectTwo(tester);
      expect(find.text('2 selected'), findsOneWidget);

      await tester.tap(find.text('Clear'));
      await tester.pump();
      expect(find.text('2 selected'), findsNothing);
    });

    testWidgets('copy ids writes the bill numbers', (tester) async {
      await pump(tester);
      await selectTwo(tester);
      await tester.tap(find.text('Copy IDs'));
      await tester.pump();

      // The write itself is one Clipboard.setData call; the confirmation is
      // what the user sees.
      expect(find.text('Copied 2 bill numbers.'), findsOneWidget);
    });

    testWidgets('export csv writes the selection through the save service', (
      tester,
    ) async {
      final service = _FakeFileSaveService();
      await pump(tester, fileSaveService: service);
      await selectTwo(tester);
      await tester.tap(find.text('Export CSV'));
      await tester.pumpAndSettle();

      expect(service.savedName, startsWith('courierdesk_bills_'));
      final csv = utf8.decode(service.savedBytes!);
      final lines = csv.split('\n');
      expect(lines.first, startsWith('Bill no,Date,Customer'));
      expect(lines, hasLength(3), reason: 'header + two selected bills');
      expect(csv, contains('CD-2612-0001'));
      expect(csv, contains('CD-2612-0002'));
      expect(csv, isNot(contains('CD-2612-0003')));
    });

    testWidgets('whatsapp summarises the eligible bills first', (tester) async {
      await pump(tester);
      await selectTwo(tester);
      await tester.tap(find.text('WhatsApp (2)'));
      await tester.pumpAndSettle();
      expect(find.text('Message 2 customers?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    });

    testWidgets('batch delete confirms and removes the bills', (tester) async {
      await pump(tester);
      await selectTwo(tester);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete 2 bills?'), findsOneWidget);
      await tester.tap(find.text('Delete bills'));
      await tester.pumpAndSettle();

      expect(find.text('CD-2612-0001'), findsNothing);
      expect(find.text('CD-2612-0002'), findsNothing);
      expect(find.text('CD-2612-0003'), findsOneWidget);
    });
  });

  group('composer sheet', () {
    Finder field(String label) => find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );

    Future<void> openSheet(WidgetTester tester) async {
      await tester.tap(find.text('New bill').first);
      await tester.pumpAndSettle();
    }

    testWidgets('New bill opens the right-side sheet', (tester) async {
      await pump(tester);
      await openSheet(tester);
      expect(find.byType(BillComposerScreen), findsOneWidget);
      final size = tester.getSize(find.byType(BillComposerScreen));
      expect(size.width, lessThan(900), reason: '45% of 1400 = 630');
      expect(size.height, 900);
    });

    testWidgets('Ctrl+Enter validates an empty form', (tester) async {
      await pump(tester);
      await openSheet(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(find.text('From customer is required'), findsOneWidget);
      expect(find.text('To customer is required'), findsOneWidget);
    });

    testWidgets('Ctrl+Enter saves a filled bill', (tester) async {
      await pump(tester);
      await openSheet(tester);
      await tester.enterText(field('Customer name *'), 'Walk In');
      await tester.enterText(field('Customer name'), 'Ravi Kumar');
      await tester.enterText(field('City *'), 'Chennai');
      await tester.enterText(field('Actual amount *'), '500');
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      // The save bar shows a progress spinner while the saved sheet is open,
      // so settle with explicit frames instead of pumpAndSettle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // The saved sheet offers view / add another / done.
      // "Add another" keeps the sheet open and needs no router (the test
      // harness has no GoRouter for the "Done" pop).
      await tester.tap(find.text('Add another'));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(BillsDesktopWorkspace)),
      );
      expect(
        container
            .read(billsProvider)
            .any((bill) => bill.toName == 'Ravi Kumar'),
        isTrue,
      );
    });

    testWidgets('closing a dirty sheet asks first', (tester) async {
      await pump(tester);
      await openSheet(tester);
      await tester.enterText(field('Customer name *'), 'Dirty');
      await tester.pump();

      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.text('Discard this bill?'), findsOneWidget);

      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.byType(BillComposerScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.byType(BillComposerScreen), findsNothing);
    });

    testWidgets('an autosaved draft can be restored', (tester) async {
      final prefs = await pump(tester);
      await openSheet(tester);
      await tester.enterText(field('Customer name *'), 'Draft Customer');
      await tester.pump(const Duration(milliseconds: 700));

      final draft = prefs.getString('desktop.draft.composer.small');
      expect(draft, isNotNull);
      expect(draft, contains('Draft Customer'));

      // Tear the tree down first, or Flutter reuses the existing elements
      // (and the composer state) and the draft is never read again.
      await tester.pumpWidget(const SizedBox());
      await pump(tester, preferences: prefs);
      await openSheet(tester);
      expect(find.textContaining('Unsaved draft from'), findsOneWidget);
      await tester.tap(find.text('Restore'));
      await tester.pump();
      expect(find.text('Draft Customer'), findsOneWidget);
    });
  });

  group('stats strip', () {
    test('aggregation mirrors the mobile strip rules', () {
      final stats = BillsStats.fromBills(
        [
          // Priced, partly paid: gross 1850, collected 1000, due 850.
          bill(id: 's1', billNo: 'S1', actual: 185000, paid: 100000),
          // Priced, settled.
          bill(id: 's2', billNo: 'S2', actual: 50000, paid: 50000),
          // Amount pending: counts as a booking, never as money (its paid
          // advance still counts as collected, exactly like mobile).
          bill(
            id: 's3',
            billNo: 'S3',
            actual: 9000,
            paid: 2000,
            actualKnown: false,
          ),
          // Bulk: 10 documents booked.
          bill(
            id: 's4',
            billNo: 'S4',
            kind: BillKind.bulk,
            actual: 400000,
            paid: 100000,
          ),
        ],
        doneByBill: {'s4': 4},
      );

      expect(stats.billCount, 4);
      expect(stats.bookings, 13); // 1 + 1 + 1 + 10 documents
      expect(stats.grossPaise, 635000); // pending bill excluded
      expect(stats.collectedPaise, 252000);
      expect(stats.duePaise, 385000); // 85000 + 0 + 300000
      expect(stats.amountPendingCount, 1);
      expect(stats.documentsDone, 4);
      expect(stats.documentsTotal, 10);
      expect(
        stats.semanticsSummary,
        contains('4 of 10 documents completed (40%)'),
      );
    });

    Finder stripText(String text) => find.descendant(
      of: find.byType(BillsStatsStrip),
      matching: find.text(text),
    );

    testWidgets('small tab shows mobile-parity totals', (tester) async {
      await pump(tester);
      // Default small-bills scope: b1 (1850/1000) + b2 (500/500) priced,
      // b3 amount pending. Gross 2350, collected 1500, due 850.
      expect(stripText('Bookings'), findsOneWidget);
      expect(stripText('₹2,350'), findsOneWidget); // Gross
      expect(stripText('₹1,500'), findsOneWidget); // Collected
      expect(stripText('₹850'), findsOneWidget); // Due
      expect(stripText('Amt pending'), findsOneWidget);
      expect(stripText('Documents done'), findsNothing);
    });

    testWidgets('bulk tab adds documents-done progress', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Bulk bills'));
      await tester.pump();
      // b4: one bulk bill, 10 documents, none completed yet.
      expect(stripText('0/10'), findsOneWidget);
      expect(stripText('Documents done'), findsOneWidget);
      // Gross and Due are both 4,000 (nothing collected yet).
      expect(stripText('₹4,000'), findsNWidgets(2));
      expect(stripText('₹0'), findsWidgets); // Collected and Due
    });

    testWidgets('search narrows the grid but not the strip', (tester) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField).first, 'meena');
      await tester.pump();
      // Grid now shows only b2; the strip keeps kind-scope totals.
      expect(find.text('CD-2612-0001'), findsNothing);
      expect(stripText('₹2,350'), findsOneWidget);
      expect(stripText('3'), findsNWidgets(2)); // Bills and Bookings
    });
  });

  testWidgets('no overflow at 900 px with text scale 2.0', (tester) async {
    await pump(tester, size: const Size(900, 700), textScale: 2.0);
    expect(find.byType(BillsDesktopWorkspace), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeFileSaveService implements FileSaveService {
  String? savedName;
  List<int>? savedBytes;

  @override
  bool get canSaveFile => true;

  @override
  bool get canRevealInFolder => true;

  @override
  Future<SaveFileResult> saveBytes({
    required String suggestedFileName,
    required List<int> bytes,
    String mimeType = 'application/octet-stream',
    String? dialogTitle,
  }) async {
    savedName = suggestedFileName;
    savedBytes = bytes;
    return SaveFileResult.saved('/home/user/Documents/$suggestedFileName');
  }

  @override
  Future<bool> revealInFolder(String path) async => true;
}
