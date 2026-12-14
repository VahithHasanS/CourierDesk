import 'dart:io';

import 'package:courierdesk/core/backup/auto_backup.dart';
import 'package:courierdesk/core/backup/backup_service.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Automatic backups must be predictable: due after the interval, pruned to
/// the retention count, never deleting a manual export, and never breaking
/// the app when the disk fails.
void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('courierdesk_backup_');
  });

  tearDown(() => dir.delete(recursive: true));

  Future<AppPreferences> prefs([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    return AppPreferences(await SharedPreferences.getInstance());
  }

  Bill bill(String id) => Bill(
    id: id,
    billNo: 'CD-$id',
    customerId: 'c$id',
    fromName: 'PC-4 Desk',
    fromCity: 'NAMAKKAL',
    fromPhone: '9842011223',
    toName: 'Ravi',
    toCity: 'Chennai',
    toPhone: '9842099887',
    actualPaise: 100000,
    paidPaise: 0,
    bookingDate: DateTime(2026, 12, 10),
    submittedAt: DateTime(2026, 12, 10),
    source: 'Branch',
    account: 'CASH',
    paymentMethod: 'UPI',
    trackingStatus: ShipmentStatus.booked,
  );

  test('due after the interval, or when never run', () {
    final now = DateTime(2026, 12, 14, 12);
    expect(isAutoBackupDue(null, now), isTrue);
    expect(
      isAutoBackupDue(now.subtract(const Duration(hours: 1)), now),
      isFalse,
    );
    expect(
      isAutoBackupDue(now.subtract(const Duration(hours: 24)), now),
      isTrue,
    );
    expect(
      isAutoBackupDue(
        now.subtract(const Duration(hours: 2)),
        now,
        interval: const Duration(hours: 1),
      ),
      isTrue,
    );
  });

  test('a due backup is written, pruned and recorded', () async {
    // 12 old automatic backups plus one manual export.
    for (var i = 0; i < 12; i++) {
      File('${dir.path}/courierdesk_backup_auto_2026120${i ~/ 10}0$i.json')
          .writeAsStringSync('{}');
    }
    File('${dir.path}/courierdesk_backup_20261201_manual.json')
        .writeAsStringSync('{}');

    final store = await prefs({'auto_backup_retention': 10});
    final now = DateTime(2026, 12, 14, 12);
    final file = await autoBackupOnce(
      prefs: store,
      payload: () async => backupPayload(
        bills: [bill('1')],
        payments: const [],
        bulkDocuments: const [],
        activities: const [],
        customers: const [],
        expenses: const [],
        complaints: const [],
        exportedAt: now,
      ),
      now: now,
      directory: dir,
    );

    expect(file, isNotNull);
    expect(file!.path, contains('_auto_'));
    final files = listBackupFilesIn(dir);
    expect(files.where((info) => info.automatic).length, 10);
    expect(files.where((info) => !info.automatic).length, 1);
    expect(store.autoBackupLastAt, now);
  });

  test('nothing happens when disabled or not due', () async {
    final now = DateTime(2026, 12, 14, 12);
    final disabled = await prefs({'auto_backup_enabled': false});
    expect(
      await autoBackupOnce(
        prefs: disabled,
        payload: () async => const {},
        now: now,
        directory: dir,
      ),
      isNull,
    );

    final recent = await prefs({
      'auto_backup_last_at': now
          .subtract(const Duration(minutes: 5))
          .toIso8601String(),
    });
    expect(
      await autoBackupOnce(
        prefs: recent,
        payload: () async => const {},
        now: now,
        directory: dir,
      ),
      isNull,
    );
    expect(listBackupFilesIn(dir), isEmpty);
  });

  test('a failing payload never throws and is not recorded', () async {
    final store = await prefs();
    final file = await autoBackupOnce(
      prefs: store,
      payload: () async => throw StateError('disk gone'),
      now: DateTime(2026, 12, 14, 12),
      directory: dir,
    );
    expect(file, isNull);
    expect(store.autoBackupLastAt, isNull);
  });
}
