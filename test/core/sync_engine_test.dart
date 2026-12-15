import 'dart:convert';

import 'package:courierdesk/core/database/app_database.dart';
import 'package:courierdesk/core/demo/demo_providers.dart';
import 'package:courierdesk/core/demo/models.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/documents/backup_codec.dart';
import 'package:courierdesk/core/sync/outbox.dart';
import 'package:courierdesk/core/sync/sync_api.dart';
import 'package:courierdesk/core/sync/sync_engine.dart';
import 'package:courierdesk/core/sync/token_store.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory stand-in for the cloud backend: accepts pushes, assigns
/// sequence numbers, serves pulls. Enough to exercise the coordinator's
/// outbox/pull/conflict logic without a network.
class FakeSyncApi implements SyncApi {
  var seq = 0;
  final changes = <PullChange>[];
  final entities = <String, Map<String, dynamic>>{};
  final seenMutations = <String, int>{};
  String? conflictOnMutationId;
  String? rejectOnMutationId;
  String rejectError =
      'id: Required; periodStart: Required; periodEnd: Required';
  bool forceEpochMismatch = false;

  /// Thrown by [push] when set — stands in for a hosting-provider reply.
  Object? pushError;
  var pushCalls = 0;

  /// Role handed back by login/refresh (Phase 4).
  String sessionRole = 'owner';
  final users = <ServerUser>[
    const ServerUser(id: 'user-1', email: 'owner@pc4.test', role: 'owner'),
  ];
  final resetRequests = <ResetRequestInfo>[];
  final resetPasswords = <String, String>{};

  @override
  Future<AuthSession> login({
    required String baseUrl,
    required String email,
    required String password,
    required String deviceName,
  }) async {
    return AuthSession(
      accessToken: 'access-1',
      refreshToken: 'refresh-1',
      deviceId: 'dev-1',
      userId: 'user-1',
      accountId: 'acc-1',
      email: email,
      role: sessionRole,
    );
  }

  @override
  Future<AuthSession> refresh({
    required String baseUrl,
    required String deviceId,
    required String refreshToken,
  }) async {
    return AuthSession(
      accessToken: 'access-2',
      refreshToken: 'refresh-2',
      deviceId: deviceId,
      userId: '',
      accountId: '',
      email: '',
      role: sessionRole,
    );
  }

  @override
  Future<void> logout({
    required String baseUrl,
    required String accessToken,
  }) async {}

  @override
  Future<List<ServerUser>> listUsers({
    required String baseUrl,
    required String accessToken,
  }) async => users;

  @override
  Future<ServerUser> createUser({
    required String baseUrl,
    required String accessToken,
    required String email,
    required String password,
    required String role,
  }) async {
    final user = ServerUser(
      id: 'user-${users.length + 1}',
      email: email,
      role: role,
    );
    users.add(user);
    return user;
  }

  @override
  Future<void> setUserDisabled({
    required String baseUrl,
    required String accessToken,
    required String userId,
    required bool disabled,
  }) async {
    final i = users.indexWhere((u) => u.id == userId);
    if (i >= 0) {
      final u = users[i];
      users[i] = ServerUser(
        id: u.id,
        email: u.email,
        role: u.role,
        disabled: disabled,
      );
    }
  }

  @override
  Future<void> adminResetPassword({
    required String baseUrl,
    required String accessToken,
    required String userId,
    required String newPassword,
  }) async {
    resetPasswords[userId] = newPassword;
  }

  @override
  Future<List<ResetRequestInfo>> listResetRequests({
    required String baseUrl,
    required String accessToken,
  }) async => resetRequests;

  @override
  Future<String> approveResetRequest({
    required String baseUrl,
    required String accessToken,
    required String requestId,
  }) async => '123456';

  @override
  Future<void> requestPasswordReset({
    required String baseUrl,
    required String email,
  }) async {}

  @override
  Future<void> resetPasswordWithCode({
    required String baseUrl,
    required String email,
    required String code,
    required String newPassword,
  }) async {
    resetPasswords[email] = newPassword;
  }

  @override
  Future<ServerUser> me({
    required String baseUrl,
    required String accessToken,
  }) async =>
      ServerUser(id: 'user-1', email: 'owner@pc4.test', role: sessionRole);

  @override
  Future<void> changePassword({
    required String baseUrl,
    required String accessToken,
    required String currentPassword,
    required String newPassword,
  }) async {}

  @override
  Future<List<OpResult>> push({
    required String baseUrl,
    required String accessToken,
    required List<Map<String, dynamic>> ops,
  }) async {
    pushCalls++;
    final error = pushError;
    if (error != null) throw error;
    final results = <OpResult>[];
    for (final op in ops) {
      final mutationId = op['mutationId'] as String;
      final seen = seenMutations[mutationId];
      if (seen != null) {
        results.add(
          OpResult(mutationId: mutationId, status: 'accepted', serverSeq: seen),
        );
        continue;
      }
      if (mutationId == rejectOnMutationId) {
        results.add(
          OpResult(
            mutationId: mutationId,
            status: 'rejected',
            error: rejectError,
          ),
        );
        continue;
      }
      if (mutationId == conflictOnMutationId) {
        final key = '${op['entity']}:${op['entityId']}';
        results.add(
          OpResult(
            mutationId: mutationId,
            status: 'conflict',
            serverVersion: 99,
            serverPayload: entities[key],
          ),
        );
        seenMutations[mutationId] = 99;
        continue;
      }
      seq++;
      seenMutations[mutationId] = seq;
      final key = '${op['entity']}:${op['entityId']}';
      if (op['op'] == 'delete') {
        entities.remove(key);
        changes.add(
          PullChange(
            seq: seq,
            entity: op['entity'] as String,
            entityId: op['entityId'] as String,
            op: 'delete',
          ),
        );
      } else {
        final payload = (op['payload'] as Map).cast<String, dynamic>();
        entities[key] = payload;
        changes.add(
          PullChange(
            seq: seq,
            entity: op['entity'] as String,
            entityId: op['entityId'] as String,
            op: 'upsert',
            payload: payload,
          ),
        );
      }
      results.add(
        OpResult(mutationId: mutationId, status: 'accepted', serverSeq: seq),
      );
    }
    return results;
  }

  @override
  Future<PullPage> pull({
    required String baseUrl,
    required String accessToken,
    required int since,
    required int limit,
    required int epoch,
  }) async {
    if (forceEpochMismatch) {
      return PullPage(
        epoch: 99,
        epochMismatch: true,
        resyncRequired: false,
        changes: const [],
        cursor: since,
        hasMore: false,
        latestSeq: seq,
      );
    }
    final page = changes.where((c) => c.seq > since).take(limit).toList();
    return PullPage(
      epoch: epoch,
      epochMismatch: false,
      resyncRequired: false,
      changes: page,
      cursor: page.isEmpty ? since : page.last.seq,
      hasMore: changes.any(
        (c) => c.seq > (page.isEmpty ? since : page.last.seq),
      ),
      latestSeq: seq,
    );
  }

  /// Simulates another device changing an entity on the server.
  void remoteUpsert(
    String entity,
    String entityId,
    Map<String, dynamic> payload,
  ) {
    seq++;
    entities['$entity:$entityId'] = payload;
    changes.add(
      PullChange(
        seq: seq,
        entity: entity,
        entityId: entityId,
        op: 'upsert',
        payload: payload,
      ),
    );
  }
}

Bill testBill({
  int actualPaise = 10000,
  int syncVersion = 0,
  String id = 'b-1',
  String billNo = 'CD-2612-0001',
}) {
  final now = DateTime(2026, 12, 13, 10);
  return Bill(
    id: id,
    billNo: billNo,
    customerId: 'c-1',
    fromName: 'Zarira',
    fromCity: 'Namakkal',
    fromPhone: '9842011223',
    toName: 'Kumar',
    toCity: 'Salem',
    toPhone: '90000',
    actualPaise: actualPaise,
    paidPaise: 0,
    bookingDate: now,
    submittedAt: now,
    source: 'Branch',
    account: 'CASH',
    paymentMethod: 'Wallet',
    trackingStatus: ShipmentStatus.booked,
    syncVersion: syncVersion,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeSyncApi api;
  late SyncCoordinator coordinator;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    api = FakeSyncApi();
    coordinator = SyncCoordinator(
      db: db,
      api: api,
      storage: MemoryTokenStore(),
      reloadAll: () async {},
      onState: (_) {},
      listenConnectivity: false,
    );
    await coordinator.login(
      email: 'owner@pc4.test',
      password: 'password-123',
      serverUrl: 'http://fake.local',
      deviceName: 'test-device',
    );
  });

  tearDown(() async {
    coordinator.dispose();
    await db.close();
  });

  test('login persists the server role; staff is not admin', () async {
    api.sessionRole = 'staff';
    await coordinator.login(
      email: 'staff@pc4.test',
      password: 'password-123',
      serverUrl: 'http://fake.local',
      deviceName: 'test-device',
    );
    expect(coordinator.current.role, 'staff');
    expect(coordinator.current.isAdmin, isFalse);
    expect(await coordinator.storage.read('cd.role'), 'staff');

    // Admin pass-throughs reach the fake as-is.
    final users = await coordinator.fetchUsers();
    expect(users.single.email, 'owner@pc4.test');
    final created = await coordinator.createUser(
      email: 'new@pc4.test',
      password: 'password-123',
      role: 'staff',
    );
    expect(created.role, 'staff');
    await coordinator.setUserDisabled(created.id, disabled: true);
    expect((await coordinator.fetchUsers()).length, 2);
    final code = await coordinator.approveResetRequest('req-1');
    expect(code, '123456');
  });

  test('local write drains outbox and stamps the server version', () async {
    final bill = testBill();
    await persistWithOutbox(db, (d) => d.upsertBill(bill), [
      billDraft(bill, baseSeq: 0),
    ]);
    expect(await db.countOutbox(), 1);

    await coordinator.syncNow();

    expect(await db.countOutbox(), 0);
    final saved = (await db.loadBills()).single;
    expect(saved.syncVersion, 1);
    expect(api.entities['bills:b-1']?['billNo'], 'CD-2612-0001');
  });

  test('remote change pulls down and overwrites the local row', () async {
    final bill = testBill();
    await persistWithOutbox(db, (d) => d.upsertBill(bill), [
      billDraft(bill, baseSeq: 0),
    ]);
    await coordinator.syncNow();

    // Another device edits the amount on the server.
    api.remoteUpsert('bills', 'b-1', {
      ...awaitedBillPayload(),
      'actualPaise': 25000,
    });
    await coordinator.syncNow();

    final saved = (await db.loadBills()).single;
    expect(saved.actualPaise, 25000);
    expect(saved.syncVersion, 2);
  });

  test('conflict auto-resolves and re-pushes this device version', () async {
    final bill = testBill();
    await persistWithOutbox(db, (d) => d.upsertBill(bill), [
      billDraft(bill, baseSeq: 0),
    ]);
    await coordinator.syncNow();

    final edited = testBill(actualPaise: 30000, syncVersion: 1);
    await persistWithOutbox(db, (d) => d.upsertBill(edited), [
      billDraft(edited, baseSeq: 1),
    ]);
    // Find the queued mutation id and force the fake to conflict it.
    final queued = await db.loadOutbox();
    api.conflictOnMutationId = queued.single.mutationId;
    api.entities['bills:b-1'] = {...awaitedBillPayload(), 'actualPaise': 11111};

    await coordinator.syncNow();

    // Decided automatically: nothing lands in the manual inbox, the local
    // edit is kept and re-queued against the server version.
    expect(await db.loadConflicts(), isEmpty);
    expect(await db.countOutbox(), 1);
    expect((await db.loadBills()).single.actualPaise, 30000);

    api.conflictOnMutationId = null;
    await coordinator.syncNow();
    expect(await db.countOutbox(), 0);
    expect(api.entities['bills:b-1']?['actualPaise'], 30000);
  });

  test(
    'a rejected op is repaired from local data instead of blocking',
    () async {
      final bill = testBill();
      // A stale snapshot (the real cause: an old remittance payload missing
      // fields) that the server refuses.
      await persistWithOutbox(db, (d) => d.upsertBill(bill), [
        const OutboxDraft(
          entity: 'bills',
          entityId: 'b-1',
          op: 'upsert',
          baseSeq: 0,
          payload: {'id': 'b-1'},
        ),
      ]);
      final queued = await db.loadOutbox();
      api.rejectOnMutationId = queued.single.mutationId;

      // No throw: the queue continues and the bad snapshot is replaced by a
      // fresh draft built from the current row.
      await coordinator.syncNow();
      final repaired = await db.loadOutbox();
      expect(repaired, hasLength(1));
      expect(repaired.single.mutationId, isNot(queued.single.mutationId));

      await coordinator.syncNow();
      expect(await db.countOutbox(), 0);
      expect(api.entities['bills:b-1']?['billNo'], 'CD-2612-0001');
    },
  );

  test(
    'an identical rejected payload is dropped, not retried forever',
    () async {
      final bill = testBill();
      await persistWithOutbox(db, (d) => d.upsertBill(bill), [
        billDraft(bill, baseSeq: 0),
      ]);
      final queued = await db.loadOutbox();
      api.rejectOnMutationId = queued.single.mutationId;

      await coordinator.syncNow();

      expect(await db.countOutbox(), 0);
    },
  );

  test(
    'first sign-in sweeps pre-existing offline rows to the server',
    () async {
      // Row written before sync existed: in the DB, but no outbox op.
      await db.upsertBill(testBill());
      expect(await db.countOutbox(), 0);

      await coordinator.login(
        email: 'owner@pc4.test',
        password: 'password-123',
        serverUrl: 'http://fake.local',
        deviceName: 'test-device',
      );

      expect(api.entities['bills:b-1']?['billNo'], 'CD-2612-0001');
      expect(await db.countOutbox(), 0);
      final saved = (await db.loadBills()).single;
      expect(saved.syncVersion, greaterThan(0));
    },
  );

  test('sweep queues only never-synced rows on later starts', () async {
    final bill = testBill();
    await persistWithOutbox(db, (d) => d.upsertBill(bill), [
      billDraft(bill, baseSeq: 0),
    ]);
    await coordinator.syncNow();
    expect(api.entities['bills:b-1'], isNotNull);

    // A second bill created offline before sync existed (direct DB row,
    // version 0, no outbox op), plus its payment.
    final second = testBill(
      id: 'b-2',
      billNo: 'CD-2612-0002',
      actualPaise: 457000,
    );
    await db.upsertBill(second);
    await db.upsertPayment(
      BillPayment(
        id: 'p-2',
        billId: 'b-2',
        amountPaise: 1000,
        method: 'Wallet',
        paidAt: DateTime(2026, 12, 13, 11),
      ),
    );

    // Simulate relaunch: fresh login path sweeps version-0 rows only.
    await coordinator.login(
      email: 'owner@pc4.test',
      password: 'password-123',
      serverUrl: 'http://fake.local',
      deviceName: 'test-device',
    );

    expect(api.entities['bills:b-2']?['billNo'], 'CD-2612-0002');
    expect(api.entities['bill_payments:p-2']?['amountPaise'], 1000);
    expect(await db.countOutbox(), 0);
  });

  test('epoch mismatch never wipes never-synced local rows', () async {
    // A bill that only exists locally (never synced, nothing queued).
    await db.upsertBill(testBill());
    api.forceEpochMismatch = true;

    final state = await coordinator.syncNow();

    expect(state.phase, SyncPhase.failed);
    final bills = await db.loadBills();
    expect(bills, hasLength(1));
    expect(bills.single.billNo, 'CD-2612-0001');
  });

  test('sync outcomes are recorded in the activity history', () async {
    final bill = testBill();
    await persistWithOutbox(db, (d) => d.upsertBill(bill), [
      billDraft(bill, baseSeq: 0),
    ]);
    await coordinator.syncNow();

    final events = await coordinator.loadEvents();
    expect(events, isNotEmpty);
    final success = events.firstWhere((e) => e.kind == 'sync_success');
    expect(success.ok, isTrue);
    expect(success.pushed, greaterThanOrEqualTo(1));
    // History is newest-first.
    expect(
      events.first.at.isAfter(events.last.at) ||
          events.first.id > events.last.id,
      isTrue,
    );
  });

  test('a hosting cooldown is named, waited out and never hammered', () async {
    final bill = testBill();
    await persistWithOutbox(db, (d) => d.upsertBill(bill), [
      billDraft(bill, baseSeq: 0),
    ]);
    api.pushError = DioException(
      requestOptions: RequestOptions(path: '/v1/sync/push'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/v1/sync/push'),
        statusCode: 409,
        data: {
          'error': {'code': 'machine_cooldown', 'retryAfterSeconds': 4510},
        },
      ),
    );

    await coordinator.syncNow();

    final events = await coordinator.loadEvents();
    final cooldown = events.firstWhere((e) => e.kind == 'sync_cooldown');
    expect(cooldown.ok, isFalse);
    expect(cooldown.summary, contains('paused by its provider'));
    expect(coordinator.current.message, contains('paused by its provider'));

    // Automatic retries during the window do not call the server at all.
    final callsAfterFirst = api.pushCalls;
    await coordinator.syncNow();
    expect(api.pushCalls, callsAfterFirst);

    // A person pressing "Sync now" still goes through and sees the reason.
    await coordinator.syncNow(manual: true);
    expect(api.pushCalls, callsAfterFirst + 1);
  });

  test('complaints persist through the outbox and sync', () async {
    final complaint = Complaint(
      id: 'cmp-1',
      customerName: 'Zarira',
      category: 'Delivery delay',
      description: 'Sync test complaint',
      priority: ComplaintPriority.medium,
      status: ComplaintStatus.open,
      createdAt: DateTime(2026, 12, 13, 12),
    );
    await persistWithOutbox(db, (d) => d.upsertComplaint(complaint), [
      complaintDraft(complaint, baseSeq: 0),
    ]);

    await coordinator.syncNow();

    expect(await db.countOutbox(), 0);
    expect(api.entities['complaints:cmp-1']?['customerName'], 'Zarira');
    final saved = (await db.loadComplaints()).single;
    expect(saved.syncVersion, greaterThan(0));
  });

  test('bill activity syncs like payments', () async {
    final bill = testBill();
    await persistWithOutbox(db, (d) => d.upsertBill(bill), [
      billDraft(bill, baseSeq: 0),
    ]);
    final activity = BillActivity(
      id: 'a-1',
      billId: bill.id,
      kind: 'created',
      summary: 'Bill created',
      createdAt: DateTime(2026, 12, 13, 10),
    );
    await persistWithOutbox(db, (d) => d.upsertBillActivity(activity), [
      billActivityDraft(activity),
    ]);

    await coordinator.syncNow();

    expect(api.entities['bill_activity:a-1']?['summary'], 'Bill created');
    final loaded = await db.loadBillActivity(bill.id);
    expect(loaded, hasLength(1));
  });

  test('deleteBill removes locally and queues a tombstone op', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
      ],
    );
    addTearDown(container.dispose);

    final bill = container
        .read(billsProvider.notifier)
        .register(
          fromName: 'Zarira',
          fromCity: 'Namakkal',
          fromPhone: '9842011223',
          toName: 'Shajahan',
          toCity: 'Salem',
          toPhone: '9000011111',
          actualPaise: 5000,
          paidPaise: 0,
          source: 'Branch',
          account: 'CASH',
          paymentMethod: 'Wallet',
        );
    // register persists asynchronously; let the writes land.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(container.read(billsProvider), hasLength(1));
    final created = container.read(billsProvider).single;
    expect(created.id, bill.id);

    container.read(billsProvider.notifier).deleteBill(bill.id);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(container.read(billsProvider), isEmpty);
    expect(await db.loadBills(), isEmpty);
    final ops = await db.loadOutbox();
    expect(ops.any((o) => o.entity == 'bills' && o.op == 'delete'), isTrue);
    // Activity history survives deletion for audit.
    final history = await db.loadBillActivity(bill.id);
    expect(history.map((a) => a.kind), contains('deleted'));
  });

  test('legacy conflict rows can still be resolved by hand', () async {
    final bill = testBill();
    await persistWithOutbox(db, (d) => d.upsertBill(bill), [
      billDraft(bill, baseSeq: 0),
    ]);
    await coordinator.syncNow();

    // An inbox row from an older app version (new syncs auto-resolve).
    await db.insertConflict(
      mutationId: 'legacy-op',
      entity: 'bills',
      entityId: 'b-1',
      localPayloadJson: jsonEncode(
        BackupCodec.billToJson(testBill(actualPaise: 30000)),
      ),
      serverPayloadJson: jsonEncode(awaitedBillPayload()),
      serverVersion: 1,
    );
    final conflict = (await db.loadConflicts()).single;
    await coordinator.resolveConflict(conflict.id, keepMine: true);

    expect(await db.loadConflicts(), isEmpty);
    expect(await db.countOutbox(), 0);
    expect(api.entities['bills:b-1']?['actualPaise'], 30000);
    expect(jsonEncode(api.entities['bills:b-1']), contains('30000'));
  });
}

Map<String, dynamic> awaitedBillPayload() => BackupCodec.billToJson(testBill());
