import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/notifications/reminder_planner.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

Bill _bill({
  required String id,
  required DateTime booked,
  int actual = 100000,
  int paid = 0,
}) => Bill(
  id: id,
  billNo: 'CD-2612-$id',
  customerId: 'c1',
  fromName: 'Sender $id',
  fromCity: 'Namakkal',
  fromPhone: '9842011223',
  toName: 'Receiver',
  toCity: 'Chennai',
  toPhone: '9842099887',
  actualPaise: actual,
  paidPaise: paid,
  bookingDate: booked,
  submittedAt: booked,
  source: 'Branch',
  account: 'CASH',
  paymentMethod: 'UPI',
  trackingStatus: ShipmentStatus.booked,
);

Complaint _complaint({
  required String id,
  ComplaintStatus status = ComplaintStatus.open,
  DateTime? followUp,
}) => Complaint(
  id: id,
  customerName: 'Customer $id',
  category: 'Delay',
  description: 'Parcel late',
  priority: ComplaintPriority.medium,
  status: status,
  createdAt: DateTime(2026, 12, 1),
  followUpAt: followUp,
);

void main() {
  group('ReminderPlanner', () {
    final now = DateTime(2026, 12, 11, 15, 0); // Friday

    test('due reminder lands 7 days after booking at 09:00', () {
      final planned = ReminderPlanner.plan(
        bills: [_bill(id: 'b1', booked: DateTime(2026, 12, 8))],
        complaints: const [],
        prefs: const ReminderPreferences(weeklySummary: false),
        now: now,
      );
      expect(planned, hasLength(1));
      expect(planned.single.payload, 'due:b1');
      expect(planned.single.scheduledAt, DateTime(2026, 12, 15, 9));
      expect(planned.single.title, contains('CD-2612-b1'));
    });

    test('long-overdue bill schedules tomorrow 09:00, paid bills skipped', () {
      final planned = ReminderPlanner.plan(
        bills: [
          _bill(id: 'old', booked: DateTime(2026, 11, 1)),
          _bill(id: 'paid', booked: DateTime(2026, 11, 1), paid: 100000),
        ],
        complaints: const [],
        prefs: const ReminderPreferences(weeklySummary: false),
        now: now,
      );
      expect(planned, hasLength(1));
      expect(planned.single.payload, 'due:old');
      expect(planned.single.scheduledAt, DateTime(2026, 12, 12, 9));
    });

    test('follow-up only for open complaints with a date', () {
      final planned = ReminderPlanner.plan(
        bills: const [],
        complaints: [
          _complaint(id: 'c1', followUp: DateTime(2026, 12, 20)),
          _complaint(
            id: 'c2',
            status: ComplaintStatus.resolved,
            followUp: DateTime(2026, 12, 20),
          ),
          _complaint(id: 'c3'),
        ],
        prefs: const ReminderPreferences(
          dueReminders: false,
          weeklySummary: false,
        ),
        now: now,
      );
      expect(planned, hasLength(1));
      expect(planned.single.payload, 'complaint:c1');
      expect(planned.single.scheduledAt, DateTime(2026, 12, 20, 9));
    });

    test('weekly summary targets next Monday 09:00', () {
      final planned = ReminderPlanner.plan(
        bills: [_bill(id: 'b1', booked: DateTime(2026, 12, 10))],
        complaints: const [],
        prefs: const ReminderPreferences(dueReminders: false),
        now: now, // Friday 2026-12-11
      );
      final weekly = planned.where((p) => p.payload == 'weekly-summary');
      expect(weekly, hasLength(1));
      expect(weekly.single.scheduledAt, DateTime(2026, 12, 14, 9));
      expect(weekly.single.scheduledAt.weekday, DateTime.monday);
    });

    test('backup nudge targets next Sunday 10:00', () {
      final planned = ReminderPlanner.plan(
        bills: const [],
        complaints: const [],
        prefs: const ReminderPreferences(
          dueReminders: false,
          followUps: false,
          weeklySummary: false,
          backupNudge: true,
        ),
        now: now,
      );
      expect(planned.single.payload, 'backup-nudge');
      expect(planned.single.scheduledAt, DateTime(2026, 12, 13, 10));
    });

    test('disabled preferences produce no notifications', () {
      final planned = ReminderPlanner.plan(
        bills: [_bill(id: 'b1', booked: DateTime(2026, 12, 1))],
        complaints: [_complaint(id: 'c1', followUp: DateTime(2026, 12, 20))],
        prefs: const ReminderPreferences(
          dueReminders: false,
          followUps: false,
          weeklySummary: false,
          backupNudge: false,
        ),
        now: now,
      );
      expect(planned, isEmpty);
    });

    test('quiet hours shift evening and early-morning times', () {
      expect(
        ReminderPlanner.applyQuietHours(DateTime(2026, 12, 11, 22, 30)),
        DateTime(2026, 12, 12, 8),
      );
      expect(
        ReminderPlanner.applyQuietHours(DateTime(2026, 12, 11, 3, 15)),
        DateTime(2026, 12, 11, 8),
      );
      expect(
        ReminderPlanner.applyQuietHours(DateTime(2026, 12, 11, 9)),
        DateTime(2026, 12, 11, 9),
      );
    });

    test('ids are stable across replans for the same bill', () {
      List<PlannedNotification> run() => ReminderPlanner.plan(
        bills: [_bill(id: 'stable-1', booked: DateTime(2026, 12, 8))],
        complaints: const [],
        prefs: const ReminderPreferences(weeklySummary: false),
        now: now,
      );
      expect(run().single.id, run().single.id);
    });
  });
}
