import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart' show Value;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../demo/demo_providers.dart';
import '../documents/backup_codec.dart';
import '../providers/app_providers.dart';
import 'outbox.dart';
import 'sync_api.dart';
import 'sync_errors.dart';
import 'token_store.dart';

/// Pilot backend (instabox published URL). Overridable per sign-in.
const kDefaultServerUrl =
    'https://8080-agrgw5jsxyxdhp4yni7tgzk2ku.instabox.tech';

enum SyncPhase { signedOut, idle, syncing, failed }

class SyncUiState {
  const SyncUiState({
    this.phase = SyncPhase.signedOut,
    this.email,
    this.role,
    this.accountId,
    this.deviceId,
    this.serverUrl = kDefaultServerUrl,
    this.lastSyncAt,
    this.pendingOps = 0,
    this.pendingByEntity = const {},
    this.lastPushed = 0,
    this.lastPulled = 0,
    this.lastDurationMs = 0,
    this.conflicts = 0,
    this.message,
  });

  final SyncPhase phase;
  final String? email;

  /// Server role (`owner` = admin, `staff`); null when signed out or the
  /// server has not told us yet (older servers).
  final String? role;
  final String? accountId;
  final String? deviceId;
  final String serverUrl;
  final DateTime? lastSyncAt;
  final int pendingOps;

  /// Pending uploads grouped by entity (bills, bill_payments, …).
  final Map<String, int> pendingByEntity;
  final int lastPushed;
  final int lastPulled;
  final int lastDurationMs;
  final int conflicts;
  final String? message;

  bool get isSignedIn => email != null;

  /// Admins manage users and business settings; staff use everything else.
  bool get isAdmin => role == 'owner';

  SyncUiState copyWith({
    SyncPhase? phase,
    String? email,
    bool clearEmail = false,
    String? role,
    bool clearRole = false,
    String? accountId,
    bool clearAccount = false,
    String? deviceId,
    String? serverUrl,
    DateTime? lastSyncAt,
    int? pendingOps,
    Map<String, int>? pendingByEntity,
    int? lastPushed,
    int? lastPulled,
    int? lastDurationMs,
    int? conflicts,
    String? message,
    bool clearMessage = false,
  }) {
    return SyncUiState(
      phase: phase ?? this.phase,
      email: clearEmail ? null : (email ?? this.email),
      role: clearRole ? null : (role ?? this.role),
      accountId: clearAccount ? null : (accountId ?? this.accountId),
      deviceId: deviceId ?? this.deviceId,
      serverUrl: serverUrl ?? this.serverUrl,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      pendingOps: pendingOps ?? this.pendingOps,
      pendingByEntity: pendingByEntity ?? this.pendingByEntity,
      lastPushed: lastPushed ?? this.lastPushed,
      lastPulled: lastPulled ?? this.lastPulled,
      lastDurationMs: lastDurationMs ?? this.lastDurationMs,
      conflicts: conflicts ?? this.conflicts,
      message: clearMessage ? null : (message ?? this.message),
    );
  }
}

class _RejectedException implements Exception {
  _RejectedException(this.message);
  final String message;
}

/// Pure sync logic: outbox push, delta pull, conflict handling, token
/// refresh. No Riverpod here — the [SyncEngine] notifier adapts it, and
/// tests drive it directly with a fake [SyncApi] and in-memory token store.
class SyncCoordinator {
  SyncCoordinator({
    required this.db,
    required this.api,
    required this.storage,
    required this.reloadAll,
    required this.onState,
    this.listenConnectivity = true,
  });

  final AppDatabase? db;
  final SyncApi api;
  final TokenStore storage;
  final Future<void> Function() reloadAll;
  final void Function(SyncUiState) onState;
  final bool listenConnectivity;

  SyncUiState current = const SyncUiState();

  static const _kAccess = 'cd.access';
  static const _kRefresh = 'cd.refresh';
  static const _kDevice = 'cd.deviceId';
  static const _kServerUrl = 'cd.serverUrl';
  static const _kEmail = 'cd.email';
  static const _kAccount = 'cd.accountId';
  static const _kRole = 'cd.role';

  Completer<SyncUiState>? _running;
  Timer? _debounce;
  Timer? _retry;
  Timer? _periodic;
  var _lastPushedCount = 0;
  var _lastPulledCount = 0;

  /// While set, automatic attempts wait instead of earning another 409 from a
  /// hosting provider that is cooling down (see [SyncFailureKind.cooldown]).
  DateTime? _cooldownUntil;

  Future<void> _recordEvent(
    String kind,
    String summary, {
    bool ok = true,
    int? pushed,
    int? pulled,
    int? durationMs,
  }) async {
    final db = this.db;
    if (db == null) return;
    try {
      await db.insertSyncEvent(
        kind: kind,
        summary: summary,
        pushed: pushed ?? _lastPushedCount,
        pulled: pulled ?? _lastPulledCount,
        durationMs: durationMs ?? 0,
        ok: ok,
      );
    } catch (_) {
      // History is best-effort; never break sync for it.
    }
  }

  Future<Map<String, int>> _pendingByEntity() async {
    final db = this.db;
    if (db == null) return const {};
    final ops = await db.loadOutbox(limit: 10000);
    final counts = <String, int>{};
    for (final op in ops) {
      counts[op.entity] = (counts[op.entity] ?? 0) + 1;
    }
    return counts;
  }

  Future<List<SyncEventRow>> loadEvents() async =>
      db == null ? const [] : db!.loadSyncEvents();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  var _retryAttempt = 0;
  var _started = false;
  var _disposed = false;

  Future<String?> _safeRead(String key) async {
    try {
      return await storage.read(key);
    } catch (_) {
      return null; // e.g. plugin unavailable in tests/desktop dev
    }
  }

  void _emit(SyncUiState next) {
    current = next;
    if (!_disposed) onState(next);
  }

  Future<void> start() async {
    if (_started) return;
    _started = true;
    if (db == null) return; // web: sync disabled, app stays local-only
    try {
      final meta = await db!.loadSyncMeta();
      if (_disposed) return;
      final email = await _safeRead(_kEmail);
      final role = await _safeRead(_kRole);
      final serverUrl = await _safeRead(_kServerUrl);
      final pending = await db!.countOutbox();
      final conflicts = (await db!.loadConflicts()).length;
      if (_disposed) return;
      _emit(
        current.copyWith(
          phase: email == null ? SyncPhase.signedOut : SyncPhase.idle,
          email: email,
          role: role,
          accountId: meta.accountId,
          deviceId: meta.deviceId,
          serverUrl: serverUrl ?? kDefaultServerUrl,
          pendingOps: pending,
          pendingByEntity: await _pendingByEntity(),
          conflicts: conflicts,
        ),
      );
      if (listenConnectivity) {
        try {
          _connectivitySub = Connectivity().onConnectivityChanged.listen((
            results,
          ) {
            if (results.any((r) => r != ConnectivityResult.none)) {
              unawaited(syncNow());
            }
          });
        } catch (_) {
          _connectivitySub = null;
        }
      }
      if (email != null) {
        // Legacy sessions (signed in before roles were persisted) learn
        // their role once from /v1/me instead of looking like staff.
        if (role == null) {
          try {
            final access = await _safeRead(_kAccess);
            if (access != null) {
              final me = await api.me(
                baseUrl: serverUrl ?? kDefaultServerUrl,
                accessToken: access,
              );
              if (me.role.isNotEmpty) {
                await storage.write(_kRole, me.role);
                _emit(current.copyWith(role: me.role));
              }
            }
          } catch (_) {
            // Offline or expired: the next token refresh fills it in.
          }
        }
        await _enqueueInitialUploadIfNeeded();
        unawaited(syncNow());
        // Belt and braces: while the app is open, retry every 2 minutes
        // so a missed trigger (parked op, dropped socket) still converges.
        _periodic?.cancel();
        _periodic = Timer.periodic(const Duration(minutes: 2), (_) {
          if (!_disposed && current.email != null) unawaited(syncNow());
        });
      }
    } catch (_) {
      // Database unavailable (e.g. closing during tests): stay signed out.
    }
  }

  /// Queues an upsert for every row this device has never synced
  /// (syncVersion == 0) that is not already queued. Runs at start and at
  /// sign-in, so pre-existing offline data converges to the cloud and a
  /// partially-failed first sync heals itself on the next launch.
  /// Payments ride along with their bill's first sync (the server
  /// dedupes them by id, so re-queueing is safe but wasteful).
  Future<void> _enqueueInitialUploadIfNeeded() async {
    final db = this.db;
    if (db == null) return;
    final meta = await db.loadSyncMeta();
    if (meta.accountId == null) return;
    final queued = await db.loadOutbox(limit: 10000);
    final queuedKeys = queued.map((o) => '${o.entity}:${o.entityId}').toSet();
    final bills = await db.loadBills();
    final freshBillIds = bills
        .where((b) => b.syncVersion == 0)
        .map((b) => b.id)
        .toSet();
    final payments = await db.loadPayments();
    final documents = await db.loadBulkDocuments();
    final customers = await db.loadCustomers();
    final expenses = await db.loadExpenses();
    final complaints = await db.loadComplaints();
    final remittances = await db.loadRemittances();
    final invoices = await db.loadInvoices();
    await persistWithOutbox(db, (_) async {}, [
      for (final c in customers)
        if (c.syncVersion == 0 && !queuedKeys.contains('customers:${c.id}'))
          customerDraft(c, baseSeq: 0),
      for (final b in bills)
        if (b.syncVersion == 0 && !queuedKeys.contains('bills:${b.id}'))
          billDraft(b, baseSeq: 0),
      for (final p in payments)
        if (freshBillIds.contains(p.billId) &&
            !queuedKeys.contains('bill_payments:${p.id}'))
          paymentDraft(p),
      for (final d in documents)
        if (d.syncVersion == 0 &&
            !queuedKeys.contains('bulk_documents:${d.id}'))
          bulkDocumentDraft(d, baseSeq: 0),
      for (final e in expenses)
        if (e.syncVersion == 0 && !queuedKeys.contains('expenses:${e.id}'))
          expenseDraft(e, baseSeq: 0),
      for (final c in complaints)
        if (c.syncVersion == 0 && !queuedKeys.contains('complaints:${c.id}'))
          complaintDraft(c, baseSeq: 0),
      for (final r in remittances)
        if (r.syncVersion == 0 && !queuedKeys.contains('remittances:${r.id}'))
          remittanceDraft(r, baseSeq: 0),
      for (final i in invoices)
        if (i.syncVersion == 0 && !queuedKeys.contains('invoices:${i.id}'))
          invoiceDraft(i, baseSeq: 0),
    ]);
  }

  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    _retry?.cancel();
    _periodic?.cancel();
    unawaited(_connectivitySub?.cancel());
  }

  /// Called after every local mutation. Debounced so burst edits/result
  /// chains collapse into one sync run.
  void notifyLocalChange() {
    if (db == null || current.email == null) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      unawaited(syncNow());
    });
  }

  void appResumed() {
    if (current.email != null) unawaited(syncNow());
  }

  Future<String> _serverUrl() async =>
      await _safeRead(_kServerUrl) ?? kDefaultServerUrl;

  Future<void> login({
    required String email,
    required String password,
    required String serverUrl,
    required String deviceName,
  }) async {
    final session = await api.login(
      baseUrl: serverUrl,
      email: email,
      password: password,
      deviceName: deviceName,
    );
    await storage.write(_kServerUrl, serverUrl);
    await storage.write(_kAccess, session.accessToken);
    await storage.write(_kRefresh, session.refreshToken);
    await storage.write(_kDevice, session.deviceId);
    await storage.write(_kEmail, session.email);
    await storage.write(_kAccount, session.accountId);
    if (session.role.isNotEmpty) await storage.write(_kRole, session.role);
    // A fresh sign-in may target another host — forget any earlier cooldown.
    _cooldownUntil = null;

    if (db != null) {
      final meta = await db!.loadSyncMeta();
      final differentAccount =
          meta.accountId != null && meta.accountId != session.accountId;
      if (differentAccount) {
        // Never push one account's queued ops (or cursor) into another,
        // and never delete local data on an account switch: drop the old
        // queue and version-stamp every row back to 0 so the initial
        // sweep re-uploads it under the new account.
        await db!.delete(db!.syncOutboxTable).go();
        await db!.delete(db!.syncConflictsTable).go();
        await db!.resetSyncVersions();
      }
      await db!.saveSyncMeta(
        SyncMetaTableCompanion(
          deviceId: Value(session.deviceId),
          accountId: Value(session.accountId),
          email: Value(session.email),
          lastSeq: Value(differentAccount ? 0 : meta.lastSeq),
          epoch: Value(differentAccount ? 1 : meta.epoch),
        ),
      );
    }
    _retryAttempt = 0;
    await _recordEvent('signed_in', 'Signed in on this device');
    _emit(
      current.copyWith(
        phase: SyncPhase.idle,
        email: session.email,
        role: session.role.isEmpty ? current.role : session.role,
        accountId: session.accountId,
        deviceId: session.deviceId,
        serverUrl: serverUrl,
        clearMessage: true,
      ),
    );
    await _enqueueInitialUploadIfNeeded();
    await syncNow();
  }

  Future<void> logout() async {
    final access = await _safeRead(_kAccess);
    final serverUrl = await _serverUrl();
    if (access != null) {
      try {
        await api.logout(baseUrl: serverUrl, accessToken: access);
      } catch (_) {
        // Best-effort: local sign-out proceeds regardless.
      }
    }
    await storage.clear();
    if (db != null) {
      // Pending ops belonged to the signed-out account; drop them so they
      // can never be pushed under a different login. Local data stays.
      await db!.delete(db!.syncOutboxTable).go();
      await db!.delete(db!.syncConflictsTable).go();
      await db!.saveSyncMeta(
        SyncMetaTableCompanion(
          accountId: const Value(null),
          email: const Value(null),
          lastSeq: const Value(0),
          epoch: const Value(1),
        ),
      );
    }
    await _recordEvent('signed_out', 'Signed out of cloud sync');
    _emit(
      const SyncUiState(
        phase: SyncPhase.signedOut,
        message: 'Signed out of cloud sync. Data on this device is kept.',
      ),
    );
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final access = await _requireAccess();
    final baseUrl = await _serverUrl();
    await _withAuthRetry(
      access,
      (token) => api.changePassword(
        baseUrl: baseUrl,
        accessToken: token,
        currentPassword: currentPassword,
        newPassword: newPassword,
      ),
    );
  }

  Future<SyncUiState> syncNow({bool manual = false}) {
    // While the hosting provider is cooling its machine down, automatic
    // attempts (the 2-minute timer, connectivity, retries) would only earn
    // another 409 — wait out the provider's own retryAfter instead. A person
    // pressing "Sync now" still goes through and reports the real reason.
    final cooldownUntil = _cooldownUntil;
    if (!manual &&
        cooldownUntil != null &&
        DateTime.now().isBefore(cooldownUntil)) {
      return Future.value(current);
    }
    final running = _running;
    if (running != null) return running.future;
    final completer = Completer<SyncUiState>();
    _running = completer;
    unawaited(() async {
      try {
        final result = await _doSync();
        completer.complete(result);
      } catch (e) {
        completer.complete(current);
      } finally {
        _running = null;
      }
    }());
    return completer.future;
  }

  Future<String> _requireAccess() async {
    final access = await _safeRead(_kAccess);
    if (access == null) throw const SyncAuthException();
    return access;
  }

  Future<T> _withAuthRetry<T>(
    String initialToken,
    Future<T> Function(String token) call,
  ) async {
    try {
      return await call(initialToken);
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) rethrow;
    }
    // One refresh attempt, then retry once.
    final deviceId = await _safeRead(_kDevice);
    final refresh = await _safeRead(_kRefresh);
    if (deviceId == null || refresh == null) {
      throw const SyncAuthException();
    }
    final AuthSession session;
    try {
      session = await api.refresh(
        baseUrl: await _serverUrl(),
        deviceId: deviceId,
        refreshToken: refresh,
      );
    } catch (_) {
      throw const SyncAuthException();
    }
    await storage.write(_kAccess, session.accessToken);
    await storage.write(_kRefresh, session.refreshToken);
    if (session.role.isNotEmpty) {
      await storage.write(_kRole, session.role);
      _emit(current.copyWith(role: session.role));
    }
    try {
      return await call(session.accessToken);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) throw const SyncAuthException();
      rethrow;
    }
  }

  Future<SyncUiState> _doSync() async {
    if (db == null || current.email == null) return current;
    _retry?.cancel();
    final access = await _safeRead(_kAccess);
    if (access == null) {
      _emit(current.copyWith(phase: SyncPhase.signedOut, clearEmail: true));
      return current;
    }
    _emit(
      current.copyWith(
        phase: SyncPhase.syncing,
        pendingOps: await db!.countOutbox(),
        clearMessage: true,
      ),
    );
    final stopwatch = Stopwatch()..start();
    try {
      final pushed = await _push(access);
      final pulled = await _pull(access);
      if (pushed || pulled) await reloadAll();
      _retryAttempt = 0;
      _cooldownUntil = null;
      _retry?.cancel();
      final syncedAt = DateTime.now();
      final durationMs = stopwatch.elapsedMilliseconds;
      await _recordEvent(
        'sync_success',
        'Synced',
        pushed: _lastPushedCount,
        pulled: _lastPulledCount,
        durationMs: durationMs,
      );
      await db!.saveSyncMeta(
        SyncMetaTableCompanion(
          lastSyncAt: Value(syncedAt),
          lastError: const Value(null),
        ),
      );
      _emit(
        current.copyWith(
          phase: SyncPhase.idle,
          lastSyncAt: syncedAt,
          pendingOps: await db!.countOutbox(),
          pendingByEntity: await _pendingByEntity(),
          lastPushed: _lastPushedCount,
          lastPulled: _lastPulledCount,
          lastDurationMs: durationMs,
          conflicts: (await db!.loadConflicts()).length,
          clearMessage: true,
        ),
      );
    } on SyncAuthException {
      await storage.delete(_kAccess);
      await storage.delete(_kRole);
      _emit(
        current.copyWith(
          phase: SyncPhase.signedOut,
          clearEmail: true,
          clearRole: true,
          message: 'Session expired. Sign in again to resume sync.',
        ),
      );
    } on _RejectedException catch (e) {
      await _recordEvent('sync_rejected', e.message, ok: false);
      _emit(
        current.copyWith(
          phase: SyncPhase.failed,
          message: e.message,
          pendingOps: await db!.countOutbox(),
          pendingByEntity: await _pendingByEntity(),
          conflicts: (await db!.loadConflicts()).length,
        ),
      );
    } catch (e) {
      final failure = describeSyncFailure(e);
      if (failure.kind == SyncFailureKind.cooldown &&
          failure.retryAfter != null) {
        // Provider pause: say when the server answers again and wait for that
        // moment instead of retrying into the same wall.
        _cooldownUntil = failure.resumesAt;
        await _recordEvent('sync_cooldown', failure.message, ok: false);
        _emit(
          current.copyWith(
            phase: SyncPhase.failed,
            message: failure.message,
            pendingOps: await db!.countOutbox(),
            pendingByEntity: await _pendingByEntity(),
            conflicts: (await db!.loadConflicts()).length,
          ),
        );
        _scheduleCooldown(failure.resumesAt!);
      } else {
        final message = failure.message;
        await _recordEvent('sync_failed', message, ok: false);
        _emit(
          current.copyWith(
            phase: SyncPhase.failed,
            message: message,
            pendingOps: await db!.countOutbox(),
            pendingByEntity: await _pendingByEntity(),
          ),
        );
        _scheduleRetry();
      }
    }
    return current;
  }

  /// Attempts again when [until] passes (capped at 15 minutes: a provider
  /// that is still down answers with a fresh `retryAfter`, which re-arms this).
  void _scheduleCooldown(DateTime until) {
    _retry?.cancel();
    var wait = until.difference(DateTime.now());
    if (wait > const Duration(minutes: 15)) {
      wait = const Duration(minutes: 15);
    }
    if (wait < const Duration(seconds: 5)) {
      wait = const Duration(seconds: 5);
    }
    _retry = Timer(wait, () {
      _cooldownUntil = null;
      unawaited(syncNow());
    });
  }

  void _scheduleRetry() {
    _retry?.cancel();
    const backoff = [2, 6, 15, 30, 60];
    final seconds = backoff[_retryAttempt.clamp(0, backoff.length - 1)];
    _retryAttempt++;
    _retry = Timer(Duration(seconds: seconds), () {
      unawaited(syncNow());
    });
  }

  Future<bool> _push(String initialAccess) async {
    final db = this.db!;
    _lastPushedCount = 0;
    final ops = await db.loadOutbox(limit: 200);
    if (ops.isEmpty) return false;
    final baseUrl = await _serverUrl();
    // Rebase every queued upload on the version this device has already
    // pulled. A stale base sequence turns a simple edit into a conflict;
    // the payload still wins where it differs.
    final rebased = <String, int>{};
    for (final op in ops) {
      if (op.op != 'upsert') continue;
      final version = await db.syncVersionOf(op.entity, op.entityId);
      if (version != null && version > op.baseSeq) {
        rebased[op.mutationId] = version;
      }
    }
    final results = await _withAuthRetry(
      initialAccess,
      (token) => api.push(
        baseUrl: baseUrl,
        accessToken: token,
        ops: [
          for (final op in ops)
            {
              'mutationId': op.mutationId,
              'entity': op.entity,
              'entityId': op.entityId,
              'op': op.op,
              'baseSeq': rebased[op.mutationId] ?? op.baseSeq,
              if (op.payloadJson != null)
                'payload': jsonDecode(op.payloadJson!),
            },
        ],
      ),
    );
    var changed = false;
    final byMutation = {for (final o in ops) o.mutationId: o};
    for (final result in results) {
      final op = byMutation[result.mutationId];
      if (op == null) continue;
      if (result.status == 'accepted') {
        _lastPushedCount++;
        await db.deleteOutboxByMutationId(result.mutationId);
        if (op.entity == '_account') {
          final payload = op.payloadJson == null
              ? null
              : jsonDecode(op.payloadJson!) as Map<String, dynamic>;
          await db.saveSyncMeta(
            SyncMetaTableCompanion(
              epoch: Value((payload?['epoch'] as num?)?.toInt() ?? 1),
            ),
          );
        } else {
          await db.setSyncVersion(
            op.entity,
            op.entityId,
            result.serverSeq ?? op.baseSeq,
          );
        }
        changed = true;
      } else if (result.status == 'conflict') {
        _lastPushedCount++;
        await db.deleteOutboxByMutationId(result.mutationId);
        final outcome = await _autoResolveConflict(op, result);
        await _recordEvent(
          'conflict_auto_resolved',
          'Conflict on ${op.entity} ${op.entityId} · $outcome',
        );
        changed = true;
      } else {
        // A permanently invalid op must never block the queue: drop it and
        // re-queue the entity from its current local data when that differs
        // from the rejected snapshot (the usual cause is a stale payload).
        final error = result.error ?? 'Server rejected this change';
        final repair = await _repairRejected(op);
        await db.deleteOutboxByMutationId(result.mutationId);
        await _recordEvent(
          'sync_rejected',
          repair ?? 'Dropped ${op.entity} ${op.entityId} · $error',
          ok: false,
        );
      }
    }
    return changed;
  }

  /// Decides a conflict without asking. The newer `updatedAt` wins when both
  /// sides carry one; immutable ledgers (payments, activity) keep the cloud
  /// copy; otherwise the local edit is re-pushed on top of the server version.
  Future<String> _autoResolveConflict(SyncOutboxRow op, OpResult result) async {
    final db = this.db!;
    final serverVersion = result.serverVersion ?? 0;
    final serverPayload = result.serverPayload;
    final localPayload = op.payloadJson == null
        ? null
        : jsonDecode(op.payloadJson!) as Map<String, dynamic>;
    final immutable =
        op.entity == 'bill_payments' || op.entity == 'bill_activity';
    var keepMine = !immutable;
    final localAt = _payloadUpdatedAt(localPayload);
    final serverAt = _payloadUpdatedAt(serverPayload);
    if (localAt != null && serverAt != null) {
      keepMine = localAt.isAfter(serverAt);
    }
    if (!keepMine) {
      if (serverPayload != null) {
        await _applyRemotePayload(op.entity, serverPayload, serverVersion);
      }
      await db.setSyncVersion(op.entity, op.entityId, serverVersion);
      return 'kept the cloud version';
    }
    await db.enqueueOutbox(
      mutationId: newMutationId(),
      entity: op.entity,
      entityId: op.entityId,
      op: op.op,
      baseSeq: serverVersion,
      payloadJson: op.payloadJson,
    );
    return 'kept this device version';
  }

  /// Only `updatedAt` is a modification time; `createdAt`/`bookingDate`
  /// would compare equal on both sides and wrongly hand the win to the
  /// server on every conflict.
  static DateTime? _payloadUpdatedAt(Map<String, dynamic>? payload) {
    final value = payload?['updatedAt'];
    if (value is! String) return null;
    return DateTime.tryParse(value);
  }

  /// Rebuilds a rejected upload from the current local row. Returns a note
  /// when a fresh op was queued, or null when retrying cannot help (the
  /// payload is unchanged or the row no longer exists).
  Future<String?> _repairRejected(SyncOutboxRow op) async {
    if (op.op != 'upsert') return null;
    final fresh = await _freshDraftFor(op.entity, op.entityId);
    if (fresh == null) return null;
    final old = op.payloadJson == null ? null : jsonDecode(op.payloadJson!);
    if (old != null &&
        const DeepCollectionEquality().equals(old, fresh.payload)) {
      return null;
    }
    final db = this.db!;
    await db.enqueueOutbox(
      mutationId: newMutationId(),
      entity: fresh.entity,
      entityId: fresh.entityId,
      op: fresh.op,
      baseSeq: fresh.baseSeq,
      payloadJson: fresh.payload == null ? null : jsonEncode(fresh.payload),
    );
    return 'Re-queued ${op.entity} ${op.entityId} with its current data';
  }

  Future<OutboxDraft?> _freshDraftFor(String entity, String entityId) async {
    final db = this.db!;
    final baseSeq = await db.syncVersionOf(entity, entityId) ?? 0;
    switch (entity) {
      case 'bills':
        final row = (await db.loadBills()).firstWhereOrNull(
          (r) => r.id == entityId,
        );
        return row == null ? null : billDraft(row, baseSeq: baseSeq);
      case 'customers':
        final row = (await db.loadCustomers()).firstWhereOrNull(
          (r) => r.id == entityId,
        );
        return row == null ? null : customerDraft(row, baseSeq: baseSeq);
      case 'expenses':
        final row = (await db.loadExpenses()).firstWhereOrNull(
          (r) => r.id == entityId,
        );
        return row == null ? null : expenseDraft(row, baseSeq: baseSeq);
      case 'complaints':
        final row = (await db.loadComplaints()).firstWhereOrNull(
          (r) => r.id == entityId,
        );
        return row == null ? null : complaintDraft(row, baseSeq: baseSeq);
      case 'bulk_documents':
        final row = (await db.loadBulkDocuments()).firstWhereOrNull(
          (r) => r.id == entityId,
        );
        return row == null ? null : bulkDocumentDraft(row, baseSeq: baseSeq);
      case 'remittances':
        final row = (await db.loadRemittances()).firstWhereOrNull(
          (r) => r.id == entityId,
        );
        return row == null ? null : remittanceDraft(row, baseSeq: baseSeq);
      case 'invoices':
        final row = (await db.loadInvoices()).firstWhereOrNull(
          (r) => r.id == entityId,
        );
        return row == null ? null : invoiceDraft(row, baseSeq: baseSeq);
      case 'bill_payments':
        final row = (await db.loadPayments()).firstWhereOrNull(
          (r) => r.id == entityId,
        );
        return row == null ? null : paymentDraft(row);
      case 'bill_activity':
        final row = (await db.loadAllBillActivity()).firstWhereOrNull(
          (r) => r.id == entityId,
        );
        return row == null ? null : billActivityDraft(row);
    }
    return null;
  }

  Future<bool> _pull(String initialAccess) async {
    final db = this.db!;
    _lastPulledCount = 0;
    var meta = await db.loadSyncMeta();
    var changed = false;
    var wiped = false;
    var guard = 0;
    while (true) {
      final baseUrl = await _serverUrl();
      final page = await _withAuthRetry(
        initialAccess,
        (token) => api.pull(
          baseUrl: baseUrl,
          accessToken: token,
          since: meta.lastSeq,
          limit: 500,
          epoch: meta.epoch,
        ),
      );
      if (page.epochMismatch || page.resyncRequired) {
        if (wiped) {
          throw const SyncAuthException(
            'Sync needs a fresh start. Sign in again.',
          );
        }
        // Safety: never destroy local rows that never reached the server.
        // If any exist (or ops are still queued), abort this pull loudly
        // instead of wiping — the sweep/push path will converge them.
        final queued = await db.countOutbox();
        final hasUnsynced =
            queued > 0 ||
            (await db.loadBills()).any((b) => b.syncVersion == 0) ||
            (await db.loadCustomers()).any((c) => c.syncVersion == 0) ||
            (await db.loadBulkDocuments()).any((d) => d.syncVersion == 0) ||
            (await db.loadExpenses()).any((e) => e.syncVersion == 0) ||
            (await db.loadComplaints()).any((c) => c.syncVersion == 0);
        if (hasUnsynced) {
          throw _RejectedException(
            'Cloud data changed shape (reset from another device?). '
            'Unsynced changes on this phone were kept — tap Sync again '
            'after reviewing, or sign out and back in.',
          );
        }
        await db.deleteAllSyncedEntities();
        meta = meta.copyWith(lastSeq: 0, epoch: page.epoch);
        await db.saveSyncMeta(
          SyncMetaTableCompanion(
            lastSeq: const Value(0),
            epoch: Value(page.epoch),
          ),
        );
        wiped = true;
        changed = true;
        continue;
      }
      if (page.changes.isNotEmpty) {
        await db.transaction(() async {
          for (final change in page.changes) {
            if (change.op == 'delete' || change.payload == null) {
              await _deleteRemote(change.entity, change.entityId);
            } else {
              await _applyRemotePayload(
                change.entity,
                change.payload!,
                change.seq,
              );
            }
          }
        });
        changed = true;
        _lastPulledCount += page.changes.length;
      }
      meta = meta.copyWith(lastSeq: page.cursor, epoch: page.epoch);
      await db.saveSyncMeta(
        SyncMetaTableCompanion(
          lastSeq: Value(page.cursor),
          epoch: Value(page.epoch),
        ),
      );
      if (!page.hasMore) break;
      if (++guard > 1000) break; // safety valve, pages are 500 each
    }
    return changed;
  }

  Future<void> _applyRemotePayload(
    String entity,
    Map<String, dynamic> payload,
    int seq,
  ) async {
    final db = this.db!;
    switch (entity) {
      case 'bills':
        final remote = BackupCodec.billFromJson(payload);
        final localPayments = await db.loadPayments();
        final localPaid = localPayments
            .where((p) => p.billId == remote.id)
            .fold<int>(0, (sum, p) => sum + p.amountPaise);
        await db.upsertBill(
          remote.copyWith(
            // The server derives paid from its ledger copy; if our
            // payments have not uploaded yet, their sum wins locally
            // until the push lands and the next pull converges.
            paidPaise: remote.paidPaise == 0 && localPaid > 0
                ? localPaid
                : remote.paidPaise,
            syncVersion: seq,
            clearDeletedAt: true,
            updatedAt: DateTime.now(),
          ),
        );
      case 'bill_payments':
        await db.upsertPayment(BackupCodec.paymentFromJson(payload));
      case 'bulk_documents':
        await db.upsertBulkDocument(
          BackupCodec.bulkDocumentFromJson(payload)
              .copyWith(syncVersion: seq, clearDeletedAt: true),
        );
      case 'customers':
        await db.upsertCustomer(
          BackupCodec.customerFromJson(payload).copyWith(
            syncVersion: seq,
            clearDeletedAt: true,
            updatedAt: DateTime.now(),
          ),
        );
      case 'expenses':
        await db.upsertExpense(
          BackupCodec.expenseFromJson(payload).copyWith(
            syncVersion: seq,
            clearDeletedAt: true,
            updatedAt: DateTime.now(),
          ),
        );
      case 'bill_activity':
        await db.upsertBillActivity(BackupCodec.billActivityFromJson(payload));
      case 'complaints':
        await db.upsertComplaint(
          BackupCodec.complaintFromJson(payload).copyWith(
            syncVersion: seq,
            clearDeletedAt: true,
            updatedAt: DateTime.now(),
          ),
        );
      case 'remittances':
        await db.upsertRemittance(
          BackupCodec.remittanceFromJson(payload).copyWith(
            syncVersion: seq,
            clearDeletedAt: true,
            updatedAt: DateTime.now(),
          ),
        );
      case 'invoices':
        await db.upsertInvoice(
          BackupCodec.invoiceFromJson(payload).copyWith(
            syncVersion: seq,
            clearDeletedAt: true,
            updatedAt: DateTime.now(),
          ),
        );
    }
  }

  Future<void> _deleteRemote(String entity, String entityId) async {
    final db = this.db!;
    switch (entity) {
      case 'bills':
        // Cascade documents/payments; activity rows stay as audit trail.
        await (db.delete(
          db.billPaymentsTable,
        )..where((t) => t.billId.equals(entityId))).go();
        await (db.delete(
          db.bulkDocumentsTable,
        )..where((t) => t.billId.equals(entityId))).go();
        await (db.delete(
          db.billsTable,
        )..where((t) => t.id.equals(entityId))).go();
      case 'bill_payments':
        await (db.delete(
          db.billPaymentsTable,
        )..where((t) => t.id.equals(entityId))).go();
      case 'bulk_documents':
        await (db.delete(
          db.bulkDocumentsTable,
        )..where((t) => t.id.equals(entityId))).go();
      case 'customers':
        await (db.delete(
          db.customersTable,
        )..where((t) => t.id.equals(entityId))).go();
      case 'expenses':
        await (db.delete(
          db.expensesTable,
        )..where((t) => t.id.equals(entityId))).go();
      case 'complaints':
        await (db.delete(
          db.complaintsTable,
        )..where((t) => t.id.equals(entityId))).go();
      case 'remittances':
        await (db.delete(
          db.remittancesTable,
        )..where((t) => t.id.equals(entityId))).go();
      case 'invoices':
        await (db.delete(
          db.invoicesTable,
        )..where((t) => t.id.equals(entityId))).go();
    }
  }

  // --- Roles & password reset (Phase 4) ----------------------------------
  // Thin authenticated pass-throughs: the server enforces admin-only
  // access; these surface its messages verbatim via SyncApiException.

  Future<List<ServerUser>> fetchUsers() async {
    final access = await _requireAccess();
    final baseUrl = await _serverUrl();
    return _withAuthRetry(
      access,
      (token) => api.listUsers(baseUrl: baseUrl, accessToken: token),
    );
  }

  Future<ServerUser> createUser({
    required String email,
    required String password,
    required String role,
  }) async {
    final access = await _requireAccess();
    final baseUrl = await _serverUrl();
    return _withAuthRetry(
      access,
      (token) => api.createUser(
        baseUrl: baseUrl,
        accessToken: token,
        email: email,
        password: password,
        role: role,
      ),
    );
  }

  Future<void> setUserDisabled(String userId, {required bool disabled}) async {
    final access = await _requireAccess();
    final baseUrl = await _serverUrl();
    await _withAuthRetry(
      access,
      (token) => api.setUserDisabled(
        baseUrl: baseUrl,
        accessToken: token,
        userId: userId,
        disabled: disabled,
      ),
    );
  }

  Future<void> adminResetPassword(String userId, String newPassword) async {
    final access = await _requireAccess();
    final baseUrl = await _serverUrl();
    await _withAuthRetry(
      access,
      (token) => api.adminResetPassword(
        baseUrl: baseUrl,
        accessToken: token,
        userId: userId,
        newPassword: newPassword,
      ),
    );
  }

  Future<List<ResetRequestInfo>> fetchResetRequests() async {
    final access = await _requireAccess();
    final baseUrl = await _serverUrl();
    return _withAuthRetry(
      access,
      (token) => api.listResetRequests(baseUrl: baseUrl, accessToken: token),
    );
  }

  Future<String> approveResetRequest(String requestId) async {
    final access = await _requireAccess();
    final baseUrl = await _serverUrl();
    return _withAuthRetry(
      access,
      (token) => api.approveResetRequest(
        baseUrl: baseUrl,
        accessToken: token,
        requestId: requestId,
      ),
    );
  }

  Future<void> requestPasswordReset(String email) =>
      api.requestPasswordReset(baseUrl: current.serverUrl, email: email);

  Future<void> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  }) => api.resetPasswordWithCode(
    baseUrl: current.serverUrl,
    email: email,
    code: code,
    newPassword: newPassword,
  );

  Future<List<SyncConflictRow>> loadConflicts() async =>
      db == null ? const [] : db!.loadConflicts();

  /// Keep mine: re-push the local payload against the server version.
  /// Use server: drop the conflict (server copy was already applied).
  Future<void> resolveConflict(int conflictId, {required bool keepMine}) async {
    final db = this.db;
    if (db == null) return;
    final rows = await db.loadConflicts();
    final row = rows.firstWhereOrNull((r) => r.id == conflictId);
    if (row == null) return;
    await db.deleteConflict(conflictId);
    await _recordEvent(
      'conflict_resolved',
      keepMine ? 'Kept this device version' : 'Accepted cloud version',
    );
    if (keepMine) {
      await db.enqueueOutbox(
        mutationId: newMutationId(),
        entity: row.entity,
        entityId: row.entityId,
        op: 'upsert',
        baseSeq: row.serverVersion,
        payloadJson: row.localPayloadJson,
      );
      _emit(
        current.copyWith(
          pendingOps: await db.countOutbox(),
          conflicts: (await db.loadConflicts()).length,
        ),
      );
      await syncNow();
    } else {
      _emit(
        current.copyWith(
          conflicts: (await db.loadConflicts()).length,
          message: 'Kept the cloud version.',
        ),
      );
    }
  }
}

/// Riverpod adapter: owns the coordinator, lifecycle triggers and the
/// reload-after-sync wiring into the data controllers.
class SyncEngine extends Notifier<SyncUiState> with WidgetsBindingObserver {
  late final SyncCoordinator _coordinator;

  @override
  SyncUiState build() {
    _coordinator = SyncCoordinator(
      db: ref.watch(appDatabaseProvider),
      api: DioSyncApi(),
      storage: SecureTokenStore(),
      listenConnectivity: true,
      reloadAll: _reloadAll,
      onState: (next) => state = next,
    );
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
      _coordinator.dispose();
    });
    _coordinator.start();
    return _coordinator.current;
  }

  Future<void> _reloadAll() async {
    await ref.read(billsProvider.notifier).reloadFromDb();
    await ref.read(paymentsProvider.notifier).reloadFromDb();
    await ref.read(bulkDocumentsProvider.notifier).reloadFromDb();
    await ref.read(customersProvider.notifier).reloadFromDb();
    await ref.read(expensesProvider.notifier).reloadFromDb();
    await ref.read(complaintsProvider.notifier).reloadFromDb();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _coordinator.appResumed();
  }

  void notifyLocalChange() => _coordinator.notifyLocalChange();

  Future<void> login({
    required String email,
    required String password,
    required String serverUrl,
    required String deviceName,
  }) => _coordinator.login(
    email: email,
    password: password,
    serverUrl: serverUrl,
    deviceName: deviceName,
  );

  Future<void> logout() => _coordinator.logout();

  Future<void> changePassword(String current, String next) =>
      _coordinator.changePassword(current, next);

  /// Manual attempt: what the "Sync now" buttons call. It bypasses the
  /// cooldown wait so the user always sees the live reason, not a stale one.
  Future<SyncUiState> syncNow() => _coordinator.syncNow(manual: true);

  Future<List<SyncConflictRow>> loadConflicts() => _coordinator.loadConflicts();

  Future<List<SyncEventRow>> loadEvents() => _coordinator.loadEvents();

  Future<void> resolveConflict(int id, {required bool keepMine}) =>
      _coordinator.resolveConflict(id, keepMine: keepMine);

  Future<List<ServerUser>> fetchUsers() => _coordinator.fetchUsers();

  Future<ServerUser> createUser({
    required String email,
    required String password,
    required String role,
  }) => _coordinator.createUser(email: email, password: password, role: role);

  Future<void> setUserDisabled(String userId, {required bool disabled}) =>
      _coordinator.setUserDisabled(userId, disabled: disabled);

  Future<void> adminResetPassword(String userId, String newPassword) =>
      _coordinator.adminResetPassword(userId, newPassword);

  Future<List<ResetRequestInfo>> fetchResetRequests() =>
      _coordinator.fetchResetRequests();

  Future<String> approveResetRequest(String requestId) =>
      _coordinator.approveResetRequest(requestId);

  Future<void> requestPasswordReset(String email) =>
      _coordinator.requestPasswordReset(email);

  Future<void> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  }) => _coordinator.resetPasswordWithCode(
    email: email,
    code: code,
    newPassword: newPassword,
  );
}

final syncEngineProvider = NotifierProvider<SyncEngine, SyncUiState>(
  SyncEngine.new,
);
