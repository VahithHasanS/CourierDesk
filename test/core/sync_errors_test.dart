import 'package:courierdesk/core/sync/sync_errors.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _response(int status, Object? data, {String message = 'err'}) =>
    DioException(
      requestOptions: RequestOptions(path: '/v1/sync/push'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/v1/sync/push'),
        statusCode: status,
        data: data,
      ),
      message: message,
    );

void main() {
  group('describeSyncFailure', () {
    test('hosting cooldown is named as a pause with a resume time', () {
      final failure = describeSyncFailure(
        _response(409, {
          'error': {'code': 'machine_cooldown', 'retryAfterSeconds': 4510},
        }),
      );

      expect(failure.kind, SyncFailureKind.cooldown);
      expect(failure.retryAfter, const Duration(seconds: 4510));
      expect(failure.resumesAt, isNotNull);
      expect(failure.message, contains('paused by its provider'));
      expect(failure.message, isNot(contains('server address')));
    });

    test('a bare cooling-down 409 body still classifies as cooldown', () {
      final failure = describeSyncFailure(
        _response(409, 'machine is cooling down until 2026-12-14T10:35:16Z'),
      );

      expect(failure.kind, SyncFailureKind.cooldown);
      expect(failure.retryAfter, isNotNull);
    });

    test('cooldown seconds are clamped into a sane window', () {
      final huge = describeSyncFailure(
        _response(409, {
          'error': {'code': 'machine_cooldown', 'retryAfterSeconds': 999999},
        }),
      );
      final zero = describeSyncFailure(
        _response(409, {
          'error': {'code': 'machine_cooldown', 'retryAfterSeconds': 0},
        }),
      );

      expect(huge.retryAfter!.inHours, lessThanOrEqualTo(6));
      expect(zero.retryAfter!.inSeconds, greaterThanOrEqualTo(5));
    });

    test('timeouts and refused connections read as offline', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.connectionError,
      ]) {
        final failure = describeSyncFailure(
          DioException(
            requestOptions: RequestOptions(path: '/v1/sync/pull'),
            type: type,
          ),
        );
        expect(failure.kind, SyncFailureKind.offline, reason: '$type');
        expect(failure.message, contains('No connection'));
      }
    });

    test('401 reads as an expired session, not a server problem', () {
      final failure = describeSyncFailure(_response(401, {'error': 'x'}));

      expect(failure.kind, SyncFailureKind.unauthorized);
      expect(failure.message, contains('Sign in again'));
    });

    test('other HTTP statuses keep the status in the message', () {
      final failure = describeSyncFailure(_response(500, null));

      expect(failure.kind, SyncFailureKind.unknown);
      expect(failure.message, contains('HTTP 500'));
    });

    test('a non-Dio error degrades to the generic message', () {
      final failure = describeSyncFailure(StateError('boom'));

      expect(failure.kind, SyncFailureKind.unknown);
      expect(failure.message, 'Sync hit a problem. Will retry.');
      expect(failure.retryAfter, isNull);
    });
  });
}
