import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/notifications/in_app_scheduler.dart';
import 'package:courierdesk/core/notifications/reminder_planner.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Linux has no OS notification scheduler, so the app fires reminders itself.
/// The due rules are pinned here: the window, already-fired items and the last
/// recorded firing all matter, or a reminder repeats every tick.
void main() {
  PlannedNotification item(int id, DateTime at) => PlannedNotification(
    id: id,
    title: 'Title $id',
    body: 'Body $id',
    scheduledAt: at,
    payload: 'p$id',
  );

  final now = DateTime(2026, 12, 14, 12);

  test('fires an item that just became due', () {
    final due = dueInAppReminders(
      planned: [item(1, now.subtract(const Duration(minutes: 1)))],
      now: now,
      firedIds: {},
    );
    expect(due.map((item) => item.id), [1]);
  });

  test('ignores future and stale items', () {
    final due = dueInAppReminders(
      planned: [
        item(1, now.add(const Duration(minutes: 1))),
        item(2, now.subtract(const Duration(minutes: 30))),
      ],
      now: now,
      firedIds: {},
    );
    expect(due, isEmpty);
  });

  test('never repeats an item fired this session', () {
    final due = dueInAppReminders(
      planned: [item(1, now.subtract(const Duration(minutes: 1)))],
      now: now,
      firedIds: {1},
    );
    expect(due, isEmpty);
  });

  test('skips items older than the last recorded firing', () {
    final due = dueInAppReminders(
      planned: [
        item(1, now.subtract(const Duration(minutes: 2))),
        item(2, now.subtract(const Duration(seconds: 10))),
      ],
      now: now,
      firedIds: {},
      lastFiredAt: now.subtract(const Duration(minutes: 1)),
    );
    expect(due.map((item) => item.id), [2]);
  });

  test('the planned provider follows the current bills', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = AppPreferences(await SharedPreferences.getInstance());
    final booked = DateTime.now().subtract(const Duration(days: 10));
    final bill = Bill(
      id: 'b1',
      billNo: 'CD-1',
      customerId: 'c1',
      fromName: 'PC-4 Desk',
      fromCity: 'NAMAKKAL',
      fromPhone: '9842011223',
      toName: 'Ravi',
      toCity: 'Chennai',
      toPhone: '9842099887',
      actualPaise: 100000,
      paidPaise: 0,
      bookingDate: booked,
      submittedAt: booked,
      source: 'Branch',
      account: 'CASH',
      paymentMethod: 'UPI',
      trackingStatus: ShipmentStatus.booked,
    );
    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWithValue(prefs),
        initialBillsProvider.overrideWithValue([bill]),
      ],
    );
    addTearDown(container.dispose);

    final planned = container.read(plannedRemindersProvider);
    expect(planned, isNotEmpty);
    expect(
      planned.any((item) => item.title.toLowerCase().contains('due')),
      isTrue,
    );
  });
}
