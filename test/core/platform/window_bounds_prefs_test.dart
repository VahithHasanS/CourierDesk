import 'dart:convert';

import 'package:courierdesk/core/platform/window_service.dart';
import 'package:courierdesk/core/platform/window_service_factory.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembered window geometry is the difference between a desktop app that
/// feels native and one that forgets you every morning. The persistence rules
/// are pinned here, including the corrupt-value path.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppPreferences> prefs([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    return AppPreferences(await SharedPreferences.getInstance());
  }

  group('window geometry persistence', () {
    test('starts with no remembered geometry', () async {
      expect((await prefs()).loadWindowBounds(), isNull);
    });

    test('round-trips size, position and maximised', () async {
      final store = await prefs();
      const bounds = WindowBounds(
        width: 1440,
        height: 900,
        left: 64,
        top: 32,
        maximised: true,
      );
      await store.saveWindowBounds(bounds);
      expect(store.loadWindowBounds(), bounds);
    });

    test('round-trips an unpositioned window', () async {
      final store = await prefs();
      const bounds = WindowBounds(width: 1280, height: 800);
      await store.saveWindowBounds(bounds);
      final restored = store.loadWindowBounds();
      expect(restored, bounds);
      expect(restored!.hasPosition, isFalse);
    });

    test('the newest save wins', () async {
      final store = await prefs();
      await store.saveWindowBounds(
        const WindowBounds(width: 1024, height: 700, left: 10, top: 10),
      );
      await store.saveWindowBounds(
        const WindowBounds(width: 1600, height: 1000, left: 200, top: 120),
      );
      expect(store.loadWindowBounds()!.width, 1600);
      expect(store.loadWindowBounds()!.left, 200);
    });

    test('clearing forgets the geometry', () async {
      final store = await prefs();
      await store.saveWindowBounds(
        const WindowBounds(width: 1280, height: 800),
      );
      await store.clearWindowBounds();
      expect(store.loadWindowBounds(), isNull);
    });

    test(
      'a corrupt stored value falls back to null instead of throwing',
      () async {
        final store = await prefs({
          AppPreferences.windowBoundsKey: 'not json at all',
        });
        expect(store.loadWindowBounds(), isNull);
      },
    );

    test('a stored value without a height is rejected', () async {
      final store = await prefs({
        AppPreferences.windowBoundsKey: jsonEncode({'width': 1200}),
      });
      expect(store.loadWindowBounds(), isNull);
    });
  });

  test('the factory returns the real (VM/desktop) service off the web', () {
    // On web the conditional export resolves the stub; on the VM it resolves
    // the window_manager service. Constructing it must not touch a plugin.
    final service = createPlatformWindowService();
    expect(service.isSupported, isTrue);
    service.observeGeometry((_) {});
  });
}
