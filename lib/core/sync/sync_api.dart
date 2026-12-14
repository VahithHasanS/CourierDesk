import 'package:dio/dio.dart';

import 'sync_errors.dart';

/// Transport contract for the CourierDesk cloud backend (docs/SYNC.md).
/// The engine talks only to this interface; production uses [DioSyncApi],
/// tests use a fake.
abstract class SyncApi {
  Future<AuthSession> login({
    required String baseUrl,
    required String email,
    required String password,
    required String deviceName,
  });

  Future<AuthSession> refresh({
    required String baseUrl,
    required String deviceId,
    required String refreshToken,
  });

  Future<void> logout({required String baseUrl, required String accessToken});

  /// The signed-in user (email + role) — used to learn the role for
  /// sessions minted before roles were persisted client-side.
  Future<ServerUser> me({required String baseUrl, required String accessToken});

  Future<void> changePassword({
    required String baseUrl,
    required String accessToken,
    required String currentPassword,
    required String newPassword,
  });

  Future<List<OpResult>> push({
    required String baseUrl,
    required String accessToken,
    required List<Map<String, dynamic>> ops,
  });

  Future<PullPage> pull({
    required String baseUrl,
    required String accessToken,
    required int since,
    required int limit,
    required int epoch,
  });

  // --- Roles & password reset (Phase 4) -----------------------------------

  Future<List<ServerUser>> listUsers({
    required String baseUrl,
    required String accessToken,
  });

  Future<ServerUser> createUser({
    required String baseUrl,
    required String accessToken,
    required String email,
    required String password,
    required String role,
  });

  Future<void> setUserDisabled({
    required String baseUrl,
    required String accessToken,
    required String userId,
    required bool disabled,
  });

  Future<void> adminResetPassword({
    required String baseUrl,
    required String accessToken,
    required String userId,
    required String newPassword,
  });

  Future<List<ResetRequestInfo>> listResetRequests({
    required String baseUrl,
    required String accessToken,
  });

  /// Approves a pending request; returns the 6-digit code (shown once).
  Future<String> approveResetRequest({
    required String baseUrl,
    required String accessToken,
    required String requestId,
  });

  /// Files a password-reset request. Never reveals whether the email has
  /// an account.
  Future<void> requestPasswordReset({
    required String baseUrl,
    required String email,
  });

  Future<void> resetPasswordWithCode({
    required String baseUrl,
    required String email,
    required String code,
    required String newPassword,
  });
}

/// Server-side user account (Phase 4 roles).
class ServerUser {
  const ServerUser({
    required this.id,
    required this.email,
    required this.role,
    this.disabled = false,
  });

  final String id;
  final String email;

  /// `owner` (admin) or `staff`.
  final String role;
  final bool disabled;

  bool get isAdmin => role == 'owner';
}

/// A pending/approved password-reset request as the admin sees it.
class ResetRequestInfo {
  const ResetRequestInfo({
    required this.id,
    required this.email,
    required this.requestedAt,
    this.approved = false,
    this.expiresAt,
  });

  final String id;
  final String email;
  final DateTime requestedAt;
  final bool approved;
  final DateTime? expiresAt;
}

/// A server refusal with a human-readable message (validation, conflict,
/// permission). Transport failures surface as [DioException] instead.
class SyncApiException implements Exception {
  const SyncApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.deviceId,
    required this.userId,
    required this.accountId,
    required this.email,
    this.role = '',
  });

  final String accessToken;
  final String refreshToken;
  final String deviceId;
  final String userId;
  final String accountId;
  final String email;

  /// `owner` (admin) or `staff`; empty when the server did not say.
  final String role;
}

class OpResult {
  const OpResult({
    required this.mutationId,
    required this.status,
    this.serverSeq,
    this.serverVersion,
    this.serverPayload,
    this.error,
  });

  final String mutationId;

  /// accepted | conflict | rejected
  final String status;
  final int? serverSeq;
  final int? serverVersion;
  final Map<String, dynamic>? serverPayload;
  final String? error;
}

class PullChange {
  const PullChange({
    required this.seq,
    required this.entity,
    required this.entityId,
    required this.op,
    this.payload,
  });

  final int seq;
  final String entity;
  final String entityId;
  final String op;
  final Map<String, dynamic>? payload;
}

class PullPage {
  const PullPage({
    required this.epoch,
    required this.epochMismatch,
    required this.resyncRequired,
    required this.changes,
    required this.cursor,
    required this.hasMore,
    required this.latestSeq,
  });

  final int epoch;
  final bool epochMismatch;
  final bool resyncRequired;
  final List<PullChange> changes;
  final int cursor;
  final bool hasMore;
  final int latestSeq;
}

class SyncAuthException implements Exception {
  const SyncAuthException([this.message = 'Session expired. Sign in again.']);
  final String message;
  @override
  String toString() => message;
}

class DioSyncApi implements SyncApi {
  DioSyncApi([Dio? dio]) : _dio = dio ?? Dio();

  final Dio _dio;

  Dio _client(String baseUrl) {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          'accept': 'application/json',
          'content-type': 'application/json',
        },
      ),
    )..httpClientAdapter = _dio.httpClientAdapter;
  }

  @override
  Future<AuthSession> login({
    required String baseUrl,
    required String email,
    required String password,
    required String deviceName,
  }) async {
    final res = await _client(baseUrl).post<Map<String, dynamic>>(
      '/v1/auth/login',
      data: {'email': email, 'password': password, 'deviceName': deviceName},
    );
    final body = res.data ?? {};
    final user = (body['user'] as Map?)?.cast<String, dynamic>() ?? {};
    return AuthSession(
      accessToken: body['accessToken'] as String,
      refreshToken: body['refreshToken'] as String,
      deviceId: body['deviceId'] as String,
      userId: (user['id'] ?? body['userId'] ?? '') as String,
      accountId: (user['accountId'] ?? '') as String,
      email: email,
      role: (user['role'] ?? '') as String,
    );
  }

  @override
  Future<AuthSession> refresh({
    required String baseUrl,
    required String deviceId,
    required String refreshToken,
  }) async {
    final res = await _client(baseUrl).post<Map<String, dynamic>>(
      '/v1/auth/refresh',
      data: {'deviceId': deviceId, 'refreshToken': refreshToken},
    );
    final body = res.data ?? {};
    final user = (body['user'] as Map?)?.cast<String, dynamic>() ?? {};
    return AuthSession(
      accessToken: body['accessToken'] as String,
      refreshToken: body['refreshToken'] as String,
      deviceId: body['deviceId'] as String,
      userId: (user['id'] ?? '') as String,
      accountId: '',
      email: (user['email'] ?? '') as String,
      role: (user['role'] ?? '') as String,
    );
  }

  @override
  Future<void> logout({
    required String baseUrl,
    required String accessToken,
  }) async {
    await _client(baseUrl).post(
      '/v1/auth/logout',
      options: Options(headers: {'authorization': 'Bearer $accessToken'}),
    );
  }

  @override
  Future<ServerUser> me({
    required String baseUrl,
    required String accessToken,
  }) => _guard(() async {
    final res = await _client(baseUrl)
        .get<Map<String, dynamic>>('/v1/me', options: _auth(accessToken));
    final user = (res.data?['user'] as Map?)?.cast<String, dynamic>() ?? {};
    return ServerUser(
      id: (user['id'] ?? '') as String,
      email: (user['email'] ?? '') as String,
      role: (user['role'] ?? '') as String,
    );
  });

  @override
  Future<void> changePassword({
    required String baseUrl,
    required String accessToken,
    required String currentPassword,
    required String newPassword,
  }) async {
    await _client(baseUrl).post(
      '/v1/auth/change-password',
      data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      options: Options(headers: {'authorization': 'Bearer $accessToken'}),
    );
  }

  @override
  Future<List<OpResult>> push({
    required String baseUrl,
    required String accessToken,
    required List<Map<String, dynamic>> ops,
  }) async {
    final res = await _client(baseUrl).post<Map<String, dynamic>>(
      '/v1/sync/push',
      data: {'protocol': 1, 'ops': ops},
      options: Options(headers: {'authorization': 'Bearer $accessToken'}),
    );
    final results = (res.data?['results'] as List?) ?? [];
    return [
      for (final raw in results)
        OpResult(
          mutationId: (raw as Map)['mutationId'] as String,
          status: raw['status'] as String,
          serverSeq: (raw['serverSeq'] as num?)?.toInt(),
          serverVersion: (raw['serverVersion'] as num?)?.toInt(),
          serverPayload: (raw['serverPayload'] as Map?)
              ?.cast<String, dynamic>(),
          error: raw['error'] as String?,
        ),
    ];
  }

  @override
  Future<PullPage> pull({
    required String baseUrl,
    required String accessToken,
    required int since,
    required int limit,
    required int epoch,
  }) async {
    final res = await _client(baseUrl).get<Map<String, dynamic>>(
      '/v1/sync/pull',
      queryParameters: {'since': since, 'limit': limit, 'epoch': epoch},
      options: Options(headers: {'authorization': 'Bearer $accessToken'}),
    );
    final body = res.data ?? {};
    final changes = (body['changes'] as List?) ?? [];
    return PullPage(
      epoch: (body['epoch'] as num?)?.toInt() ?? epoch,
      epochMismatch: body['epochMismatch'] == true,
      resyncRequired: body['resyncRequired'] == true,
      changes: [
        for (final raw in changes)
          PullChange(
            seq: ((raw as Map)['seq'] as num).toInt(),
            entity: raw['entity'] as String,
            entityId: raw['entityId'] as String,
            op: raw['op'] as String,
            payload: (raw['payload'] as Map?)?.cast<String, dynamic>(),
          ),
      ],
      cursor: (body['cursor'] as num?)?.toInt() ?? since,
      hasMore: body['hasMore'] == true,
      latestSeq: (body['latestSeq'] as num?)?.toInt() ?? since,
    );
  }

  Options _auth(String accessToken) =>
      Options(headers: {'authorization': 'Bearer $accessToken'});

  /// Maps a Dio failure to a readable [SyncApiException]: the server's own
  /// message when it sent one, otherwise the shared sync classification
  /// (cooldown stays a pause, offline stays offline).
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map) {
        final error = data['error'];
        if (error is Map && error['message'] is String) {
          throw SyncApiException(error['message'] as String);
        }
      }
      if (e.response != null) {
        throw SyncApiException(
          'Server refused the request (HTTP ${e.response!.statusCode}).',
        );
      }
      throw SyncApiException(describeSyncFailure(e).message);
    }
  }

  @override
  Future<List<ServerUser>> listUsers({
    required String baseUrl,
    required String accessToken,
  }) => _guard(() async {
    final res = await _client(
      baseUrl,
    ).get<Map<String, dynamic>>('/v1/admin/users', options: _auth(accessToken));
    final users = (res.data?['users'] as List?) ?? [];
    return [
      for (final raw in users)
        ServerUser(
          id: (raw as Map)['id'] as String,
          email: raw['email'] as String,
          role: (raw['role'] ?? 'staff') as String,
          disabled: raw['disabled'] == true,
        ),
    ];
  });

  @override
  Future<ServerUser> createUser({
    required String baseUrl,
    required String accessToken,
    required String email,
    required String password,
    required String role,
  }) => _guard(() async {
    final res = await _client(baseUrl).post<Map<String, dynamic>>(
      '/v1/admin/users',
      data: {'email': email, 'password': password, 'role': role},
      options: _auth(accessToken),
    );
    final user = (res.data?['user'] as Map?)?.cast<String, dynamic>() ?? {};
    return ServerUser(
      id: (user['id'] ?? '') as String,
      email: (user['email'] ?? email) as String,
      role: (user['role'] ?? role) as String,
    );
  });

  @override
  Future<void> setUserDisabled({
    required String baseUrl,
    required String accessToken,
    required String userId,
    required bool disabled,
  }) => _guard(() async {
    await _client(baseUrl).post(
      '/v1/admin/users/$userId/access',
      data: {'disabled': disabled},
      options: _auth(accessToken),
    );
  });

  @override
  Future<void> adminResetPassword({
    required String baseUrl,
    required String accessToken,
    required String userId,
    required String newPassword,
  }) => _guard(() async {
    await _client(baseUrl).post(
      '/v1/admin/users/$userId/reset-password',
      data: {'newPassword': newPassword},
      options: _auth(accessToken),
    );
  });

  @override
  Future<List<ResetRequestInfo>> listResetRequests({
    required String baseUrl,
    required String accessToken,
  }) => _guard(() async {
    final res = await _client(baseUrl).get<Map<String, dynamic>>(
      '/v1/admin/reset-requests',
      options: _auth(accessToken),
    );
    final requests = (res.data?['requests'] as List?) ?? [];
    return [
      for (final raw in requests)
        ResetRequestInfo(
          id: (raw as Map)['id'] as String,
          email: raw['email'] as String,
          requestedAt:
              DateTime.tryParse((raw['requestedAt'] ?? '').toString()) ??
              DateTime.now(),
          approved: raw['approved'] == true,
          expiresAt: raw['expiresAt'] == null
              ? null
              : DateTime.tryParse(raw['expiresAt'].toString()),
        ),
    ];
  });

  @override
  Future<String> approveResetRequest({
    required String baseUrl,
    required String accessToken,
    required String requestId,
  }) => _guard(() async {
    final res = await _client(baseUrl).post<Map<String, dynamic>>(
      '/v1/admin/reset-requests/$requestId/approve',
      data: const {},
      options: _auth(accessToken),
    );
    return (res.data?['code'] ?? '') as String;
  });

  @override
  Future<void> requestPasswordReset({
    required String baseUrl,
    required String email,
  }) => _guard(() async {
    await _client(baseUrl)
        .post('/v1/auth/request-reset', data: {'email': email});
  });

  @override
  Future<void> resetPasswordWithCode({
    required String baseUrl,
    required String email,
    required String code,
    required String newPassword,
  }) => _guard(() async {
    await _client(baseUrl).post(
      '/v1/auth/reset-with-code',
      data: {'email': email, 'code': code, 'newPassword': newPassword},
    );
  });
}
