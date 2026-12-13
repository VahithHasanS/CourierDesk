import 'dart:io';

import 'package:courierdesk/app/shell/desktop/desktop_destination.dart';
import 'package:courierdesk/app/shell/desktop/desktop_shell.dart';
import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/preferences/app_preferences.dart';
import 'package:courierdesk/core/providers/app_providers.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Layout goldens for the desktop shell chrome at the three reference widths.
///
/// The content pane is a fixture: the point of these goldens is the shell
/// (rail width/mode, top bar composition, spacing), not dashboard data, which
/// depends on the date and the device database and would make a golden
/// non-deterministic.
///
/// Regenerate deliberately with:
///   flutter test --update-goldens test/desktop/desktop_golden_test.dart
/// and inspect each image before committing it.
void main() {
  setUpAll(() async {
    // Real fonts, or every golden is boxes.
    for (final (family, path) in [
      ('Inter', 'assets/fonts/Inter.ttf'),
      ('PlusJakartaSans', 'assets/fonts/PlusJakartaSans.ttf'),
    ]) {
      final bytes = File(path).readAsBytesSync();
      final loader = FontLoader(family)
        ..addFont(Future.value(ByteData.sublistView(bytes)));
      await loader.load();
    }
  });

  Future<void> pumpShell(WidgetTester tester, Size size) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = AppPreferences(await SharedPreferences.getInstance());

    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final settings = ThemeSettings(
      mode: AppThemeMode.light,
      density: AppDensity.compact,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: withDesktopTheme(
            buildAppTheme(settings, Brightness.light),
            density: settings.density,
          ),
          home: DesktopShell(
            destinations: kDesktopDestinations,
            selectedIndex: 1,
            onSelected: (_) {},
            location: '/bills',
            onOpenLocation: (_) {},
            child: const _ContentFixture(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (name, size) in [
    ('1024x700', const Size(1024, 700)),
    ('1280x800', const Size(1280, 800)),
    ('1440x900', const Size(1440, 900)),
  ]) {
    testWidgets('shell golden $name', (tester) async {
      await pumpShell(tester, size);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/shell_$name.png'),
      );
    });
  }
}

/// A deterministic stand-in for a workspace pane.
class _ContentFixture extends StatelessWidget {
  const _ContentFixture();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final desktop = DesktopTheme.of(context);
    return Container(
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Workspace fixture', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Deterministic content for shell goldens.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < 6; i++)
            Container(
              height: desktop.rowHeight,
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: i == 1 ? desktop.selectedSurface : desktop.hoverSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Row ${i + 1} · CD-2612-000${i + 1}',
                style: desktop.tabular(theme.textTheme.bodySmall),
              ),
            ),
        ],
      ),
    );
  }
}
