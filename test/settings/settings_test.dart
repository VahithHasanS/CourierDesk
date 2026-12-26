import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/setup_controller.dart';
import 'package:courierdesk/core/settings/theme_controller.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> makeContainer({
  Map<String, Object> values = const {},
  SharedPreferences? prefs,
}) async {
  if (prefs == null) {
    SharedPreferences.setMockInitialValues(values);
    prefs = await SharedPreferences.getInstance();
  } else {
    await prefs.reload();
  }
  return ProviderContainer(
    overrides: [
      appPreferencesProvider.overrideWithValue(AppPreferences(prefs)),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeController', () {
    test('starts with calm defaults', () async {
      final container = await makeContainer();
      addTearDown(container.dispose);
      final state = container.read(themeControllerProvider);
      expect(state.mode, AppThemeMode.system);
      expect(state.palette, AppPalette.indigoInk);
      expect(state.amoled, isFalse);
      expect(state.textScale, 1);
      expect(state.density, AppDensity.comfortable);
    });

    test('persists every change and restores it', () async {
      final container = await makeContainer();
      addTearDown(container.dispose);
      final controller = container.read(themeControllerProvider.notifier);

      controller.setMode(AppThemeMode.dark);
      controller.setPalette(AppPalette.emerald);
      controller.setAmoled(true);
      controller.setTextScale(1.2);
      controller.setDensity(AppDensity.compact);
      controller.setReduceMotion(true);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final reloaded = await makeContainer(
        prefs: await SharedPreferences.getInstance(),
      );
      addTearDown(reloaded.dispose);
      final state = reloaded.read(themeControllerProvider);
      expect(state.mode, AppThemeMode.dark);
      expect(state.palette, AppPalette.emerald);
      expect(state.amoled, isTrue);
      expect(state.textScale, 1.2);
      expect(state.density, AppDensity.compact);
      expect(state.reduceMotion, isTrue);
    });

    test('text scale is clamped to the safe range', () async {
      final container = await makeContainer();
      addTearDown(container.dispose);
      final controller = container.read(themeControllerProvider.notifier);

      controller.setTextScale(9);
      expect(container.read(themeControllerProvider).textScale, 1.4);

      controller.setTextScale(0.1);
      expect(container.read(themeControllerProvider).textScale, 0.85);
    });

    test('reset returns the defaults', () async {
      final container = await makeContainer();
      addTearDown(container.dispose);
      final controller = container.read(themeControllerProvider.notifier);
      controller.setPalette(AppPalette.rose);
      controller.setMode(AppThemeMode.light);
      controller.reset();
      final state = container.read(themeControllerProvider);
      expect(state.palette, AppPalette.indigoInk);
      expect(state.mode, AppThemeMode.system);
    });
  });

  group('SetupController', () {
    test('commission defaults to the owner-confirmed 25%', () async {
      final container = await makeContainer();
      addTearDown(container.dispose);
      final setup = container.read(setupControllerProvider);
      // ADR-014: 25% = 2500 bp until the branch edits it in Settings.
      expect(setup.commissionRateBp, 2500);
      expect(setup.hasCommission, isTrue);
      expect(setup.businessName, AppPreferences.defaultBusinessName);
    });

    test('onboarding stores name and rate once', () async {
      final container = await makeContainer();
      addTearDown(container.dispose);
      await container
          .read(setupControllerProvider.notifier)
          .completeOnboarding(
            businessName: '  ${AppPreferences.defaultBusinessName}  ',
            commissionRateBp: 2000,
          );

      final setup = container.read(setupControllerProvider);
      expect(setup.businessName, AppPreferences.defaultBusinessName);
      expect(setup.commissionRateBp, 2000);
      expect(setup.hasCommission, isTrue);
      expect(setup.onboardingCompleted, isTrue);

      final reloaded = await makeContainer(
        prefs: await SharedPreferences.getInstance(),
      );
      addTearDown(reloaded.dispose);
      expect(reloaded.read(setupControllerProvider).commissionRateBp, 2000);
      expect(
        reloaded.read(setupControllerProvider).onboardingCompleted,
        isTrue,
      );
    });

    test('blank business names never overwrite a real one', () async {
      final container = await makeContainer(
        values: {'business_name': 'Namakkal Desk'},
      );
      addTearDown(container.dispose);
      await container
          .read(setupControllerProvider.notifier)
          .setBusinessName('   ');
      expect(
        container.read(setupControllerProvider).businessName,
        'Namakkal Desk',
      );
    });

    test('clearing the rate falls back to the 25% default on reload', () async {
      final container = await makeContainer(
        values: {'commission_rate_bp': 2000},
      );
      addTearDown(container.dispose);
      await container
          .read(setupControllerProvider.notifier)
          .setCommissionRate(null);
      final reloaded = await makeContainer(
        prefs: await SharedPreferences.getInstance(),
      );
      addTearDown(reloaded.dispose);
      expect(reloaded.read(setupControllerProvider).commissionRateBp, 2500);
      expect(reloaded.read(setupControllerProvider).hasCommission, isTrue);
    });
  });

  group('ThemeSettings', () {
    test('value equality supports provider rebuild checks', () {
      const a = ThemeSettings(palette: AppPalette.ocean, textScale: 1.1);
      const b = ThemeSettings(palette: AppPalette.ocean, textScale: 1.1);
      const c = ThemeSettings(palette: AppPalette.rose, textScale: 1.1);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    });
  });
}
