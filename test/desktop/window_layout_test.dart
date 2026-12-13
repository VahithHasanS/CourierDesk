import 'package:courierdesk/app/app.dart';
import 'package:courierdesk/core/platform/app_platform.dart';
import 'package:courierdesk/core/platform/platform_providers.dart';
import 'package:courierdesk/core/platform/window_service.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The remembered window needs a visible way out. On desktop the More screen
/// exposes "Window and layout"; on phones that hook must not exist at all.
void main() {
  Future<AppPreferences> pump(
    WidgetTester tester, {
    required AppPlatform platform,
    required WindowService windowService,
    Map<String, Object> prefs = const {'onboarding_completed': true},
    Size size = const Size(1024, 1400),
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final preferences = AppPreferences(await SharedPreferences.getInstance());

    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(preferences),
          appPlatformProvider.overrideWithValue(platform),
          windowServiceProvider.overrideWithValue(windowService),
        ],
        child: const CourierDeskApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    return preferences;
  }

  Future<void> openMore(WidgetTester tester) async {
    // Desktop shell: the More screen is the Settings destination, found by
    // tooltip because the rail is icon-only at these widths. Android keeps the
    // mobile bottom navigation.
    final settingsDestination = find.byTooltip('Settings');
    if (settingsDestination.evaluate().isNotEmpty) {
      await tester.tap(settingsDestination);
    } else {
      await tester.tap(find.text('More').last, warnIfMissed: false);
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('Linux exposes the window reset hook and it resets geometry', (
    tester,
  ) async {
    final service = _RecordingWindowService();
    final prefs = await pump(
      tester,
      platform: AppPlatform.linux,
      windowService: service,
      prefs: {
        'onboarding_completed': true,
        AppPreferences.windowBoundsKey:
            '{"width":1600,"height":900,"left":80,"top":40}',
      },
    );
    expect(prefs.loadWindowBounds(), isNotNull);

    await openMore(tester);
    await tester.scrollUntilVisible(
      find.text('Window and layout'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Window and layout'), findsOneWidget);

    await tester.tap(find.text('Window and layout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Reset window layout?'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(service.resetCalls, 1);
    expect(prefs.loadWindowBounds(), isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeping the current layout does nothing', (tester) async {
    final service = _RecordingWindowService();
    await pump(tester, platform: AppPlatform.linux, windowService: service);

    await openMore(tester);
    await tester.scrollUntilVisible(
      find.text('Window and layout'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Window and layout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Keep'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(service.resetCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the hook is hidden on Android', (tester) async {
    await pump(
      tester,
      platform: AppPlatform.android,
      windowService: _RecordingWindowService(),
    );

    await openMore(tester);
    expect(find.text('Window and layout'), findsNothing);
    expect(find.text('Appearance'), findsOneWidget);
  });
}

class _RecordingWindowService implements WindowService {
  int resetCalls = 0;
  int applyCalls = 0;

  @override
  bool get isSupported => true;

  @override
  Future<WindowBounds> restore({
    WindowBounds? saved,
    Size? screen,
    String? title,
  }) async => (saved ?? WindowBounds.initial).clampedToScreen(
    screen ?? WindowBounds.defaultSize,
  );

  @override
  Future<WindowBounds?> capture() async => WindowBounds.initial;

  @override
  Future<void> apply(WindowBounds bounds) async {
    applyCalls++;
  }

  @override
  Future<WindowBounds> reset({Size? screen}) async {
    resetCalls++;
    return WindowBounds.initial.clampedToScreen(
      screen ?? WindowBounds.defaultSize,
    );
  }

  @override
  Future<void> setTitle(String title) async {}

  @override
  Future<void> show() async {}

  @override
  void observeGeometry(void Function(WindowBounds bounds) onChanged) {}
}
