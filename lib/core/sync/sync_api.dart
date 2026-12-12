import 'package:dio/dio.dart';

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
}

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.deviceId,
    required this.userId,
    required this.accountId,
    required this.email,
  });

  final String accessToken;
  final String refreshToken;
  final String deviceId;
  final String userId;
  final String accountId;
  final String email;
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
    return AuthSession(
      accessToken: body['accessToken'] as String,
      refreshToken: body['refreshToken'] as String,
      deviceId: body['deviceId'] as String,
      userId: '',
      accountId: '',
      email: '',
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
}
