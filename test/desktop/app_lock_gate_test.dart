import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/core/platform/lock_service.dart';
import 'package:courierdesk/core/platform/platform_providers.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/security/app_lock.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A lock that flashes the app before asking for the PIN is not a lock: the
/// gate must hide the content on the very first frame and only a correct PIN
/// (or biometrics) may reveal it.
void main() {
  Future<void> pump(
    WidgetTester tester, {
    required LockService service,
    bool enabled = true,
  }) async {
    SharedPreferences.setMockInitialValues({
      if (enabled) 'app_lock_enabled': true,
      'app_lock_idle_minutes': 0,
    });
    final appPrefs = AppPreferences(await SharedPreferences.getInstance());
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWithValue(appPrefs),
          lockServiceProvider.overrideWithValue(service),
        ],
        child: MaterialApp(
          theme: buildAppTheme(
            const ThemeSettings(density: AppDensity.compact),
            Brightness.light,
          ),
          home: const AppLockGate(child: Text('secret content')),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('locked at launch hides the content', (tester) async {
    await pump(tester, service: _FakeLockService(pin: '1234'));
    expect(find.text('CourierDesk is locked'), findsOneWidget);
    expect(find.text('secret content'), findsNothing);
  });

  testWidgets('the right PIN unlocks', (tester) async {
    await pump(tester, service: _FakeLockService(pin: '1234'));
    await tester.enterText(find.byType(TextField), '1234');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text('secret content'), findsOneWidget);
    expect(find.text('CourierDesk is locked'), findsNothing);
  });

  testWidgets('a wrong PIN keeps the lock and explains', (tester) async {
    await pump(tester, service: _FakeLockService(pin: '1234'));
    await tester.enterText(find.byType(TextField), '0000');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text('secret content'), findsNothing);
    expect(find.text('Wrong PIN.'), findsOneWidget);
  });

  testWidgets('without a configured lock the app is shown', (tester) async {
    await pump(
      tester,
      service: _FakeLockService(pin: '1234', configured: false),
      enabled: false,
    );
    expect(find.text('secret content'), findsOneWidget);
  });
}

class _FakeLockService implements LockService {
  _FakeLockService({required this.pin, this.configured = true})
    : _locked = configured;

  final String pin;
  final bool configured;
  bool _locked;

  @override
  LockCapability get capability => LockCapability.pin;

  @override
  Future<LockStatus> status() async => LockStatus(
    capability: LockCapability.pin,
    configured: configured,
    locked: configured && _locked,
  );

  @override
  Future<void> lock() async => _locked = true;

  @override
  Future<bool> verifyPin(String value) async {
    final ok = configured && value == pin;
    if (ok) _locked = false;
    return ok;
  }

  @override
  Future<void> setPin(String value) async {}

  @override
  Future<bool> unlockWithBiometrics() async => false;

  @override
  Future<void> clear() async {}
}
