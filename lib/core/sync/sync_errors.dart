import 'package:dio/dio.dart';

import '../utils/date_formatters.dart';

/// Why an attempt against the sync backend did not finish, plus the words
/// shown to the user for it.
///
/// One classifier for the whole stack (sync engine, sign-in screen, status
/// strips): a hosting-provider cooldown must never read like a wrong server
/// address, and an offline device must never read like a server error.
enum SyncFailureKind {
  /// The hosting provider is between runs (free-plan pause): HTTP 409 with
  /// `machine_cooldown` and a `retryAfterSeconds`.
  cooldown,

  /// No route to the server at all (offline, refused, timed out, DNS).
  offline,

  /// HTTP 401: wrong credentials at sign-in, expired session while syncing.
  unauthorized,

  /// Anything else, including a server-side 5xx or an unexpected status.
  unknown,
}

/// A classified failure: [kind] for programmatic backoff, [message] for the
/// user, [retryAfter] only for [SyncFailureKind.cooldown].
class SyncFailure {
  const SyncFailure({
    required this.kind,
    required this.message,
    this.retryAfter,
  });

  final SyncFailureKind kind;
  final String message;

  /// How long the hosting provider asked us to wait. Null for every other
  /// kind — those retry on the engine's normal backoff instead.
  final Duration? retryAfter;

  /// Clock time a cooldown ends, for messages ("…again at 4:05 PM").
  DateTime? get resumesAt =>
      retryAfter == null ? null : DateTime.now().add(retryAfter!);
}

/// Classifies [error] from any `SyncApi` call (or Dio-backed sign-in).
///
/// Pure: no I/O, no timers — the caller decides what to do about a cooldown.
SyncFailure describeSyncFailure(Object error) {
  if (error is! DioException) {
    return const SyncFailure(
      kind: SyncFailureKind.unknown,
      message: 'Sync hit a problem. Will retry.',
    );
  }

  final cooldown = _cooldownSeconds(error);
  if (cooldown != null) {
    final seconds = cooldown.clamp(5, 6 * 60 * 60);
    final resumesAt = DateTime.now().add(Duration(seconds: seconds));
    return SyncFailure(
      kind: SyncFailureKind.cooldown,
      retryAfter: Duration(seconds: seconds),
      message:
          'The hosting server is paused by its provider until '
          '${Dates.time(resumesAt)}. Nothing is lost — your data stays on '
          'this device and sync resumes by itself.',
    );
  }

  if (_isOffline(error)) {
    return const SyncFailure(
      kind: SyncFailureKind.offline,
      message:
          'No connection — changes are saved on this device and will sync '
          'automatically.',
    );
  }

  if (error.response?.statusCode == 401) {
    return const SyncFailure(
      kind: SyncFailureKind.unauthorized,
      message: 'Session expired. Sign in again to resume sync.',
    );
  }

  final status = error.response?.statusCode;
  return SyncFailure(
    kind: SyncFailureKind.unknown,
    message: status == null
        ? 'Sync hit a problem. Will retry.'
        : 'Sync hit a problem (HTTP $status). Will retry.',
  );
}

/// `retryAfterSeconds` when the provider answered `machine_cooldown`, else
/// null. Tolerates the body arriving as a map, a JSON string or missing —
/// a proxy error page must degrade to the generic message, never crash.
int? _cooldownSeconds(DioException error) {
  final status = error.response?.statusCode;
  final data = error.response?.data;
  var text = error.message ?? '';
  if (data is Map) {
    final body = data['error'];
    final code = body is Map ? body['code'] : data['code'];
    final retry = body is Map ? body['retryAfterSeconds'] : null;
    text = '$text $code ${data.toString()}';
    if (code == 'machine_cooldown' && retry is num) return retry.toInt();
    if (code == 'machine_cooldown') return 600;
  } else if (data is String) {
    text = '$text $data';
  }
  if (status == 409 &&
      (text.contains('machine_cooldown') || text.contains('cooling down'))) {
    return 600;
  }
  return null;
}

bool _isOffline(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
      return true;
    case DioExceptionType.badCertificate:
    case DioExceptionType.cancel:
    case DioExceptionType.badResponse:
    case DioExceptionType.unknown:
      return false;
  }
}
