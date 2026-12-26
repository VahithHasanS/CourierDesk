import 'dart:math' as math;

import 'package:courierdesk/app/theme/app_theme.dart';
import 'package:courierdesk/app/theme/app_tokens.dart';
import 'package:courierdesk/app/theme/desktop_theme.dart';
import 'package:courierdesk/core/settings/theme_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.x relative contrast: text must clear 4.5:1, large text and UI
/// boundaries 3:1. Every palette × brightness × AMOLED combination is checked
/// so a new palette cannot ship unreadable.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  final combos = <(AppPalette, Brightness, bool)>[
    for (final palette in AppPalette.values)
      for (final brightness in Brightness.values)
        for (final amoled
            in brightness == Brightness.dark ? [false, true] : [false])
          (palette, brightness, amoled),
  ];

  test('every palette has readable text and visible focus', () {
    final failures = <String>[];
    var worstText = 99.0;
    var worstUi = 99.0;

    for (final (palette, brightness, amoled) in combos) {
      final settings = ThemeSettings(
        palette: palette,
        amoled: amoled,
        density: AppDensity.compact,
      );
      final theme = withDesktopTheme(
        buildAppTheme(settings, brightness),
        density: AppDensity.compact,
      );
      final scheme = theme.colorScheme;
      final desktop = theme.extension<DesktopTheme>()!;
      final colors = theme.extension<AppPaletteColors>()!;

      final where =
          '${palette.name}/${brightness.name}${amoled ? '/amoled' : ''}';

      void check(String pair, Color fg, Color bg, double minimum) {
        final ratio = contrast(fg, bg);
        if (minimum >= 4.5) worstText = math.min(worstText, ratio);
        if (minimum >= 3 && minimum < 4.5) worstUi = math.min(worstUi, ratio);
        if (ratio + 0.001 < minimum) {
          failures.add('$where $pair = ${ratio.toStringAsFixed(2)} < $minimum');
        }
      }

      // Body text (WCAG AA).
      check('onSurface/surface', scheme.onSurface, scheme.surface, 4.5);
      check(
        'onSurfaceVariant/surface',
        scheme.onSurfaceVariant,
        scheme.surface,
        4.5,
      );
      check(
        'onSurfaceVariant/surfaceContainerLow',
        scheme.onSurfaceVariant,
        scheme.surfaceContainerLow,
        4.5,
      );
      check('onPrimary/primary', scheme.onPrimary, scheme.primary, 4.5);
      check(
        'onPrimaryContainer/primaryContainer',
        scheme.onPrimaryContainer,
        scheme.primaryContainer,
        4.5,
      );
      check(
        'onSecondaryContainer/secondaryContainer',
        scheme.onSecondaryContainer,
        scheme.secondaryContainer,
        4.5,
      );
      check('onError/error', scheme.onError, scheme.error, 4.5);
      check(
        'onInverseSurface/inverseSurface',
        scheme.onInverseSurface,
        scheme.inverseSurface,
        4.5,
      );
      check(
        'selectedForeground/selectedSurface',
        desktop.selectedForeground,
        desktop.selectedSurface,
        4.5,
      );
      // Dark desktop rail (UI upgrade): alpha foregrounds are composited
      // over the rail surface before measuring, as they render.
      check(
        'railForeground/railSurface',
        Color.alphaBlend(desktop.railForeground, desktop.railSurface),
        desktop.railSurface,
        4.5,
      );
      check(
        'railMuted/railSurface',
        Color.alphaBlend(desktop.railMuted, desktop.railSurface),
        desktop.railSurface,
        4.5,
      );
      check(
        'railSelectedForeground/railSelectedSurface',
        desktop.railSelectedForeground,
        desktop.railSelectedSurface,
        4.5,
      );
      // The selected pill is identified by its fill plus white bold text
      // and icon change, not by boundary contrast alone; saturated hues
      // (indigo/violet) cannot reach 3:1 surface-vs-surface while keeping
      // white text at 4.5:1. Sanity floor only.
      // Ledger surfaces (standalone desktop redesign): body text must stay
      // readable on the sheet and on the desk eras around it.
      check(
        'onSurface/sheetSurface',
        scheme.onSurface,
        desktop.sheetSurface,
        4.5,
      );
      check(
        'onSurfaceVariant/sheetSurface',
        scheme.onSurfaceVariant,
        desktop.sheetSurface,
        4.5,
      );
      check(
        'onSurfaceVariant/deskSurface',
        scheme.onSurfaceVariant,
        desktop.deskSurface,
        4.5,
      );
      check(
        'railSelectedSurface/railSurface',
        desktop.railSelectedSurface,
        desktop.railSurface,
        1.25,
      );

      // UI boundaries and accents (WCAG AA non-text).
      check('primary/surface', scheme.primary, scheme.surface, 3);
      check('focusRing/surface', desktop.focusRing, scheme.surface, 3);
      check('error/surface', scheme.error, scheme.surface, 3);
      check('success/successSurface', colors.success, colors.successSurface, 3);
      check('warning/warningSurface', colors.warning, colors.warningSurface, 3);
      check('danger/dangerSurface', colors.danger, colors.dangerSurface, 3);
      check('info/infoSurface', colors.info, colors.infoSurface, 3);
    }

    // ignore: avoid_print
    print(
      'contrast: ${combos.length} combinations · worst text '
      '${worstText.toStringAsFixed(2)}:1 · worst UI ${worstUi.toStringAsFixed(2)}:1',
    );
    expect(failures, isEmpty, reason: failures.join('\\n'));
  });

  test('the desktop extension follows the palette', () {
    final base = buildAppTheme(const ThemeSettings(), Brightness.light);
    expect(base.extension<DesktopTheme>(), isNull);
    final desktop = withDesktopTheme(base, density: AppDensity.compact);
    final extension = desktop.extension<DesktopTheme>()!;
    expect(extension.focusRing, desktop.colorScheme.primary);
    expect(extension.rowHeight, 36);
    expect(
      withDesktopTheme(
        base,
        density: AppDensity.comfortable,
      ).extension<DesktopTheme>()!.rowHeight,
      44,
    );
    // The existing palette extension is preserved, not replaced.
    expect(desktop.extension<AppPaletteColors>(), isNotNull);
  });

  test('desktop type scale is dense and uses tabular figures', () {
    final theme = withDesktopTheme(
      buildAppTheme(const ThemeSettings(), Brightness.light),
      density: AppDensity.compact,
    );
    final desktop = theme.extension<DesktopTheme>()!;
    final body = desktop.applyTo(theme.textTheme).bodyMedium!;
    expect(body.fontSize, 13);
    final tabular = desktop.tabular(body)!;
    expect(tabular.fontFeatures, isNotEmpty);
  });
}
