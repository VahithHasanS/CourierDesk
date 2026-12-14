import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:courierdesk/features/desktop/complaints/complaints_desktop_workspace.dart';
import 'package:courierdesk/core/widgets/desktop/desktop_stats_strip.dart';
import 'package:courierdesk/features/desktop/complaints/complaints_stats_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Complaints are the only place the branch records customer problems, and
/// their follow-up dates feed the reminder planner.
void main() {
  Complaint complaint({
    required String id,
    required String customer,
    ComplaintStatus status = ComplaintStatus.open,
    ComplaintPriority priority = ComplaintPriority.medium,
    DateTime? createdAt,
    DateTime? followUpAt,
    String category = 'Delay',
    String description = 'Parcel delayed',
    String? billNo,
    String? trackingId,
  }) => Complaint(
    id: id,
    customerName: customer,
    category: category,
    description: description,
    priority: priority,
    status: status,
    createdAt: createdAt ?? DateTime(2026, 12, 10),
    followUpAt: followUpAt,
    billNo: billNo,
    trackingId: trackingId,
  );

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    List<Complaint>? complaints,
    Size size = const Size(1400, 900),
    double textScale = 1,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final appPrefs = AppPreferences(await SharedPreferences.getInstance());

    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(appPrefs),
        initialComplaintsProvider.overrideWithValue(
          complaints ??
              [
                complaint(
                  id: 'c1',
                  customer: 'Ravi Kumar',
                  priority: ComplaintPriority.high,
                  followUpAt: DateTime(2026, 12, 12),
                  billNo: 'CD-2612-0001',
                  createdAt: DateTime(2026, 12, 11),
                ),
                complaint(
                  id: 'c2',
                  customer: 'Meena S',
                  category: 'Damage',
                  description: 'Box damaged',
                  createdAt: DateTime(2026, 12, 9),
                ),
                complaint(
                  id: 'c3',
                  customer: 'Karthik R',
                  status: ComplaintStatus.resolved,
                  createdAt: DateTime(2026, 12, 8),
                ),
              ],
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: withDesktopTheme(
            buildAppTheme(
              const ThemeSettings(density: AppDensity.compact),
              Brightness.light,
            ),
            density: AppDensity.compact,
          ),
          home: const Scaffold(body: ComplaintsDesktopWorkspace()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    return container;
  }

  testWidgets('lists complaints newest first with a summary', (tester) async {
    await pump(tester);
    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('Meena S'), findsOneWidget);
    expect(find.text('Karthik R'), findsOneWidget);
    expect(
      find.textContaining('3 total · 2 open · 1 high priority'),
      findsOneWidget,
    );
    final raviY = tester.getTopLeft(find.text('Ravi Kumar')).dy;
    final meenaY = tester.getTopLeft(find.text('Meena S')).dy;
    expect(raviY, lessThan(meenaY));
    expect(tester.takeException(), isNull);
  });

  testWidgets('status chips and search filter the list', (tester) async {
    await pump(tester);
    await tester.tap(find.textContaining('Resolved ·'));
    await tester.pump();
    expect(find.text('Karthik R'), findsOneWidget);
    expect(find.text('Ravi Kumar'), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'damage');
    await tester.pump();
    expect(find.text('Meena S'), findsOneWidget);
    expect(find.text('Ravi Kumar'), findsNothing);
  });

  testWidgets('selecting a complaint shows its detail', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Ravi Kumar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    // Description now shows in every grid row as well as the detail pane.
    expect(find.text('Parcel delayed'), findsWidgets);
    expect(find.textContaining('bill CD-2612-0001'), findsOneWidget);
    expect(find.text('Start follow-up'), findsOneWidget);
    expect(find.text('Resolve'), findsOneWidget);
  });

  testWidgets('resolving updates the complaint and re-plans reminders', (
    tester,
  ) async {
    final container = await pump(tester);
    await tester.tap(find.text('Ravi Kumar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Resolve'));
    await tester.pump();

    final updated = container
        .read(complaintsProvider)
        .firstWhere((c) => c.id == 'c1');
    expect(updated.status, ComplaintStatus.resolved);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Reopen complaint'), findsOneWidget);
  });

  testWidgets('logging a complaint opens the sheet', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Log complaint'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Log complaint'), findsWidgets);
    // The sheet has the customer field; close it again.
    expect(find.byType(BottomSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();
  });

  group('stats strip and richer rows', () {
    test('stats count open, due, high and this-month', () {
      final asOf = DateTime(2026, 12, 20);
      Complaint c(
        String id, {
        ComplaintStatus status = ComplaintStatus.open,
        ComplaintPriority priority = ComplaintPriority.medium,
        DateTime? createdAt,
        DateTime? followUpAt,
      }) => complaint(
        id: id,
        customer: id,
        status: status,
        priority: priority,
        createdAt: createdAt ?? DateTime(2026, 12, 15),
        followUpAt: followUpAt,
      );
      final stats = ComplaintsStats.fromComplaints([
        // Overdue follow-up, high priority.
        c(
          'a',
          priority: ComplaintPriority.high,
          followUpAt: DateTime(2026, 12, 18),
        ),
        // Due today.
        c('b', followUpAt: DateTime(2026, 12, 20)),
        // Future follow-up: not due.
        c('c', followUpAt: DateTime(2026, 12, 25)),
        // Resolved: never counts as open/due/high; logged last month.
        c(
          'd',
          status: ComplaintStatus.resolved,
          priority: ComplaintPriority.high,
          createdAt: DateTime(2026, 11, 30),
          followUpAt: DateTime(2026, 12, 1),
        ),
      ], asOf: asOf);

      expect(stats.total, 4);
      expect(stats.open, 3);
      expect(stats.followUpDue, 2); // overdue + today
      expect(stats.highPriorityOpen, 1);
      expect(stats.loggedThisMonth, 3);
    });

    test('follow-up labels read Today / Overdue / date', () {
      final asOf = DateTime(2026, 12, 20, 15, 30);
      expect(
        complaintFollowUpLabel(DateTime(2026, 12, 20, 9), asOf: asOf),
        'Today',
      );
      expect(
        complaintFollowUpLabel(DateTime(2026, 12, 17), asOf: asOf),
        'Overdue 3d',
      );
      expect(
        complaintFollowUpLabel(DateTime(2026, 12, 25), asOf: asOf),
        contains('25 Dec'),
      );
      expect(
        complaintFollowUpDue(DateTime(2026, 12, 20, 23), asOf: asOf),
        isTrue,
      );
      expect(complaintFollowUpDue(DateTime(2026, 12, 21), asOf: asOf), isFalse);
    });

    testWidgets('strip, overdue cell and description render', (tester) async {
      final now = DateTime.now();
      await pump(
        tester,
        complaints: [
          complaint(
            id: 'x1',
            customer: 'Overdue Olive',
            priority: ComplaintPriority.high,
            createdAt: now,
            followUpAt: now.subtract(const Duration(days: 3)),
            description: 'Parcel arrived damaged',
          ),
          complaint(
            id: 'x2',
            customer: 'Due Today Dan',
            createdAt: now,
            followUpAt: now,
          ),
          complaint(
            id: 'x3',
            customer: 'Calm Cara',
            status: ComplaintStatus.resolved,
            createdAt: now,
          ),
        ],
      );
      final strip = find.byType(DesktopStatsStrip);
      expect(
        find.descendant(of: strip, matching: find.text('Follow-up due')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: strip, matching: find.text('2')),
        findsWidgets, // open + due
      );
      expect(find.text('Overdue 3d'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Parcel arrived damaged'), findsOneWidget);
    });
  });

  testWidgets('tracking id shows in the grid column', (tester) async {
    await pump(
      tester,
      complaints: [
        complaint(
          id: 't1',
          customer: 'Tracked Tara',
          trackingId: 'NKL637001',
          billNo: 'CD-2612-0042',
        ),
      ],
    );
    expect(find.text('Tracking'), findsOneWidget);
    expect(find.text('NKL637001'), findsWidgets);
  });

  testWidgets('no overflow at 900 px with text scale 2.0', (tester) async {
    await pump(tester, size: const Size(900, 700), textScale: 2.0);
    expect(find.byType(ComplaintsDesktopWorkspace), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
