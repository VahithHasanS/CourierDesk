import 'dart:ui' show Size;

import 'package:courierdesk/core/platform/window_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// A remembered window must never become unreachable, and it must never be
/// smaller than the desktop shell can render. These rules are pure and pinned.
void main() {
  group('WindowBounds.clampedToScreen', () {
    test('keeps a fitting window where it was', () {
      const saved = WindowBounds(width: 1280, height: 800, left: 100, top: 50);
      final result = saved.clampedToScreen(const Size(1920, 1080));
      expect(result.width, 1280);
      expect(result.height, 800);
      expect(result.left, 100);
      expect(result.top, 50);
    });

    test('shrinks a window that no longer fits the screen', () {
      const saved = WindowBounds(width: 2560, height: 1440, left: 0, top: 0);
      final result = saved.clampedToScreen(const Size(1366, 768));
      expect(result.width, 1366);
      expect(result.height, 768);
    });

    test('enforces the minimum size', () {
      const tiny = WindowBounds(width: 400, height: 300, left: 10, top: 10);
      final result = tiny.clampedToScreen(const Size(1920, 1080));
      expect(result.width, WindowBounds.minimumSize.width);
      expect(result.height, WindowBounds.minimumSize.height);
    });

    test('the minimum wins on a screen smaller than the minimum', () {
      // Owner-approved 900x600 minimum: the shell needs it, even if the screen
      // is smaller. Documented behaviour, not an accident.
      const saved = WindowBounds(width: 1280, height: 800);
      final result = saved.clampedToScreen(const Size(800, 500));
      expect(result.width, 900);
      expect(result.height, 600);
    });

    test('pulls an off-screen window back into reach', () {
      const saved = WindowBounds(
        width: 1200,
        height: 700,
        left: 4000,
        top: 3000,
      );
      final result = saved.clampedToScreen(const Size(1920, 1080));
      expect(result.left, 1920 - WindowBounds.minimumVisible);
      expect(result.top, 1080 - WindowBounds.minimumVisible);
    });

    test('keeps a left/above-screen window partly visible', () {
      const saved = WindowBounds(
        width: 1200,
        height: 700,
        left: -5000,
        top: -5000,
      );
      final result = saved.clampedToScreen(const Size(1920, 1080));
      expect(result.left, -(1200 - WindowBounds.minimumVisible));
      // The title bar must stay reachable.
      expect(result.top, 0);
    });

    test('unpositioned bounds stay unpositioned', () {
      final result = const WindowBounds(
        width: 1280,
        height: 800,
      ).clampedToScreen(const Size(1920, 1080));
      expect(result.hasPosition, isFalse);
      expect(result.left, isNull);
      expect(result.top, isNull);
    });

    test('keeps the maximised flag', () {
      final result = const WindowBounds(
        width: 1280,
        height: 800,
        left: 10,
        top: 10,
        maximised: true,
      ).clampedToScreen(const Size(1920, 1080));
      expect(result.maximised, isTrue);
    });
  });

  group('persistence', () {
    test('round-trips position, size and maximised', () {
      const bounds = WindowBounds(
        width: 1400,
        height: 900,
        left: 120.5,
        top: 64,
        maximised: true,
      );
      final restored = WindowBounds.fromJson(bounds.toJson());
      expect(restored, bounds);
    });

    test('round-trips an unpositioned window', () {
      const bounds = WindowBounds(width: 1280, height: 800);
      final json = bounds.toJson();
      expect(json.containsKey('left'), isFalse);
      expect(WindowBounds.fromJson(json), bounds);
    });

    test('rejects corrupt or incomplete stored values', () {
      expect(WindowBounds.fromJson(null), isNull);
      expect(WindowBounds.fromJson('nonsense'), isNull);
      expect(WindowBounds.fromJson(<String, Object?>{}), isNull);
      expect(
        WindowBounds.fromJson({'width': 0, 'height': 800}),
        isNull,
        reason: 'zero width is not a usable window',
      );
      expect(
        WindowBounds.fromJson({'width': 1280}),
        isNull,
        reason: 'height is required',
      );
    });

    test('tolerates a partial position', () {
      final restored = WindowBounds.fromJson({
        'width': 1024,
        'height': 700,
        'left': 40,
      });
      expect(restored, isNotNull);
      expect(restored!.hasPosition, isFalse);
      expect(restored.width, 1024);
    });
  });

  group('NoopWindowService', () {
    test('reports unsupported and returns clamped defaults', () async {
      const service = NoopWindowService();
      expect(service.isSupported, isFalse);

      final restored = await service.restore(
        saved: const WindowBounds(width: 3000, height: 100, left: 9000, top: 0),
        screen: const Size(1920, 1080),
        title: 'CourierDesk',
      );
      expect(restored.width, 1920);
      expect(restored.height, WindowBounds.minimumSize.height);

      final reset = await service.reset(screen: const Size(1024, 700));
      expect(reset.width, 1024);
      expect(reset.height, 700);
      expect(await service.capture(), isNull);
    });

    test('no-ops never throw in tests or on mobile', () async {
      const service = NoopWindowService();
      await service.apply(WindowBounds.initial);
      await service.setTitle('CourierDesk');
      await service.show();
    });
  });
}
