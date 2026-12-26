import 'package:flutter/material.dart';

import '../../core/settings/theme_settings.dart';
import 'app_tokens.dart';

/// Desktop-only theme layer: interaction states, component chrome and the
/// dense type/metric scale.
///
/// It is applied on top of the existing [buildAppTheme] output (never a fork
/// of the palette), so mobile and desktop always share the same colours and
/// the same [AppPaletteColors] extension.
@immutable
class DesktopTheme extends ThemeExtension<DesktopTheme> {
  const DesktopTheme({
    required this.density,
    required this.hoverSurface,
    required this.pressedSurface,
    required this.selectedSurface,
    required this.selectedForeground,
    required this.focusRing,
    required this.tableHeader,
    required this.rowDivider,
    required this.tooltipSurface,
    required this.tooltipForeground,
    required this.panelSurface,
    required this.panelBorder,
    required this.shadow,
    required this.railSurface,
    required this.railForeground,
    required this.railMuted,
    required this.railSelectedSurface,
    required this.railSelectedForeground,
    required this.railBorder,
    required this.deskSurface,
    required this.sheetSurface,
    required this.ruleColor,
  });

  final AppDensity density;

  /// Row/control backgrounds for the four interaction states. Hover is a
  /// surface tint, selection uses the primary container so it never relies on
  /// colour alone (rows also get a leading accent and a checkmark).
  final Color hoverSurface;
  final Color pressedSurface;
  final Color selectedSurface;
  final Color selectedForeground;

  /// 2 px ring drawn around the focused control.
  final Color focusRing;

  final Color tableHeader;
  final Color rowDivider;
  final Color tooltipSurface;
  final Color tooltipForeground;

  /// Elevated panels (top bar/popovers/cards) and their hairline border.
  final Color panelSurface;
  final Color panelBorder;
  final Color shadow;

  /// Desktop rail identity (UI upgrade 2026-12-26): an always-dark rail
  /// derived from the active palette's primary, in light and dark mode
  /// alike (AMOLED rail is near-black). Content surfaces keep following
  /// the palette/brightness normally; only the rail is pinned dark.
  final Color railSurface;
  final Color railForeground;
  final Color railMuted;
  final Color railSelectedSurface;
  final Color railSelectedForeground;
  final Color railBorder;

  /// Ledger-book surfaces (2026-12-26 standalone desktop redesign):
  /// [deskSurface] is the window context a page sits on; [sheetSurface]
  /// is the paper page itself; [ruleColor] draws ledger hairlines.
  final Color deskSurface;
  final Color sheetSurface;
  final Color ruleColor;

  /// Bundled serif (Liberation Serif, OFL) for printed-document headings.
  static const String serifFamily = 'LedgerSerif';

  /// Serif page/section heading style in the active text theme.
  TextStyle? ledgerHeading(TextTheme textTheme) =>
      textTheme.headlineMedium?.copyWith(
        fontFamily: serifFamily,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      );

  static double _clampSat(HSLColor hsl) => hsl.saturation.clamp(0.35, 0.85);

  /// Deep shade of [primary] used as the rail background.
  static Color railSurfaceFor(
    Color primary, {
    required bool isDark,
    bool amoled = false,
  }) {
    final hsl = HSLColor.fromColor(primary);
    return hsl
        .withSaturation(_clampSat(hsl))
        .withLightness(amoled ? 0.03 : (isDark ? 0.09 : 0.16))
        .toColor();
  }

  /// Selected-pill shade: clearly lighter than the rail, dark enough for
  /// white text at WCAG AA in every palette.
  static Color railSelectedFor(Color primary, {required bool isDark}) {
    final hsl = HSLColor.fromColor(primary);
    return hsl
        .withSaturation(_clampSat(hsl))
        .withLightness(isDark ? 0.30 : 0.27)
        .toColor();
  }

  bool get isCompact => density == AppDensity.compact;

  /// Grid row height (DESIGN_SYSTEM_DESKTOP §2).
  double get rowHeight =>
      isCompact ? DesktopSizes.rowCompact : DesktopSizes.rowComfortable;

  /// Control height for toolbars and filter buttons.
  double get controlHeight => isCompact ? 32 : 36;

  /// Desktop type scale: tuned for a dense but premium operations surface.
  TextTheme applyTo(TextTheme base) => base.copyWith(
    displaySmall: base.displaySmall?.copyWith(
      fontFamily: serifFamily,
      fontSize: 30,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.4,
      height: 1.15,
    ),
    headlineMedium: base.headlineMedium?.copyWith(
      fontFamily: serifFamily,
      fontSize: 24,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      height: 1.2,
    ),
    titleLarge: base.titleLarge?.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      height: 1.25,
    ),
    titleMedium: base.titleMedium?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.1,
    ),
    bodyLarge: base.bodyLarge?.copyWith(fontSize: 14, height: 1.45),
    bodyMedium: base.bodyMedium?.copyWith(fontSize: 13, height: 1.45),
    bodySmall: base.bodySmall?.copyWith(fontSize: 12, height: 1.4),
    labelLarge: base.labelLarge?.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),
    labelMedium: base.labelMedium?.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),
    labelSmall: base.labelSmall?.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    ),
  );

  /// Money and counters: tabular figures so digits never shift a column.
  TextStyle? tabular(TextStyle? style) =>
      style?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  static DesktopTheme of(BuildContext context) =>
      Theme.of(context).extension<DesktopTheme>() ?? _fallback(context);

  static DesktopTheme _fallback(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    return DesktopTheme(
      density: AppDensity.compact,
      hoverSurface: scheme.surfaceContainerHigh,
      pressedSurface: scheme.surfaceContainerHighest,
      selectedSurface: scheme.primaryContainer,
      selectedForeground: scheme.onPrimaryContainer,
      focusRing: scheme.primary,
      tableHeader: scheme.surfaceContainerLow,
      rowDivider: scheme.outlineVariant,
      tooltipSurface: scheme.inverseSurface,
      tooltipForeground: scheme.onInverseSurface,
      panelSurface: scheme.surfaceContainerLow,
      panelBorder: scheme.outlineVariant,
      shadow: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
      railSurface: railSurfaceFor(scheme.primary, isDark: isDark),
      railForeground: Colors.white.withValues(alpha: 0.88),
      railMuted: Colors.white.withValues(alpha: 0.72),
      railSelectedSurface: railSelectedFor(scheme.primary, isDark: isDark),
      railSelectedForeground: Colors.white,
      railBorder: Colors.white.withValues(alpha: 0.10),
      deskSurface: isDark ? scheme.surface : scheme.surfaceContainerLow,
      sheetSurface: isDark ? scheme.surfaceContainerLow : scheme.surface,
      ruleColor: scheme.outlineVariant,
    );
  }

  @override
  DesktopTheme copyWith({
    AppDensity? density,
    Color? hoverSurface,
    Color? pressedSurface,
    Color? selectedSurface,
    Color? selectedForeground,
    Color? focusRing,
    Color? tableHeader,
    Color? rowDivider,
    Color? tooltipSurface,
    Color? tooltipForeground,
    Color? panelSurface,
    Color? panelBorder,
    Color? shadow,
    Color? railSurface,
    Color? railForeground,
    Color? railMuted,
    Color? railSelectedSurface,
    Color? railSelectedForeground,
    Color? railBorder,
    Color? deskSurface,
    Color? sheetSurface,
    Color? ruleColor,
  }) {
    return DesktopTheme(
      density: density ?? this.density,
      hoverSurface: hoverSurface ?? this.hoverSurface,
      pressedSurface: pressedSurface ?? this.pressedSurface,
      selectedSurface: selectedSurface ?? this.selectedSurface,
      selectedForeground: selectedForeground ?? this.selectedForeground,
      focusRing: focusRing ?? this.focusRing,
      tableHeader: tableHeader ?? this.tableHeader,
      rowDivider: rowDivider ?? this.rowDivider,
      tooltipSurface: tooltipSurface ?? this.tooltipSurface,
      tooltipForeground: tooltipForeground ?? this.tooltipForeground,
      panelSurface: panelSurface ?? this.panelSurface,
      panelBorder: panelBorder ?? this.panelBorder,
      shadow: shadow ?? this.shadow,
      railSurface: railSurface ?? this.railSurface,
      railForeground: railForeground ?? this.railForeground,
      railMuted: railMuted ?? this.railMuted,
      railSelectedSurface: railSelectedSurface ?? this.railSelectedSurface,
      railSelectedForeground:
          railSelectedForeground ?? this.railSelectedForeground,
      railBorder: railBorder ?? this.railBorder,
      deskSurface: deskSurface ?? this.deskSurface,
      sheetSurface: sheetSurface ?? this.sheetSurface,
      ruleColor: ruleColor ?? this.ruleColor,
    );
  }

  @override
  DesktopTheme lerp(DesktopTheme? other, double t) {
    if (other == null) return this;
    return DesktopTheme(
      density: t < 0.5 ? density : other.density,
      hoverSurface: Color.lerp(hoverSurface, other.hoverSurface, t)!,
      pressedSurface: Color.lerp(pressedSurface, other.pressedSurface, t)!,
      selectedSurface: Color.lerp(selectedSurface, other.selectedSurface, t)!,
      selectedForeground: Color.lerp(
        selectedForeground,
        other.selectedForeground,
        t,
      )!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
      tableHeader: Color.lerp(tableHeader, other.tableHeader, t)!,
      rowDivider: Color.lerp(rowDivider, other.rowDivider, t)!,
      tooltipSurface: Color.lerp(tooltipSurface, other.tooltipSurface, t)!,
      tooltipForeground: Color.lerp(
        tooltipForeground,
        other.tooltipForeground,
        t,
      )!,
      panelSurface: Color.lerp(panelSurface, other.panelSurface, t)!,
      panelBorder: Color.lerp(panelBorder, other.panelBorder, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      railSurface: Color.lerp(railSurface, other.railSurface, t)!,
      railForeground: Color.lerp(railForeground, other.railForeground, t)!,
      railMuted: Color.lerp(railMuted, other.railMuted, t)!,
      railSelectedSurface: Color.lerp(
        railSelectedSurface,
        other.railSelectedSurface,
        t,
      )!,
      railSelectedForeground: Color.lerp(
        railSelectedForeground,
        other.railSelectedForeground,
        t,
      )!,
      railBorder: Color.lerp(railBorder, other.railBorder, t)!,
      deskSurface: Color.lerp(deskSurface, other.deskSurface, t)!,
      sheetSurface: Color.lerp(sheetSurface, other.sheetSurface, t)!,
      ruleColor: Color.lerp(ruleColor, other.ruleColor, t)!,
    );
  }
}

/// Adds the desktop layer to an existing theme.
///
/// The palette, brightness and textScale decisions stay in [buildAppTheme];
/// this only refines the components desktop users touch with a mouse and
/// keyboard (scrollbars, tooltips, menus, dialogs, tables) and registers
/// [DesktopTheme] for the shell and future grids.
ThemeData withDesktopTheme(ThemeData base, {required AppDensity density}) {
  final scheme = base.colorScheme;
  final palette = base.extension<AppPaletteColors>();
  final isDark = scheme.brightness == Brightness.dark;
  final desktop = DesktopTheme(
    density: density,
    hoverSurface: scheme.surfaceContainerHigh,
    pressedSurface: scheme.surfaceContainerHighest,
    selectedSurface: scheme.primaryContainer.withValues(
      alpha: isDark ? 0.55 : 0.72,
    ),
    selectedForeground: scheme.onPrimaryContainer,
    focusRing: scheme.primary,
    tableHeader: palette?.sunkenSurface ?? scheme.surfaceContainerLow,
    rowDivider: scheme.outlineVariant,
    tooltipSurface: scheme.inverseSurface,
    tooltipForeground: scheme.onInverseSurface,
    panelSurface: scheme.surfaceContainerLow,
    panelBorder: palette?.outlineSoft ?? scheme.outlineVariant,
    shadow: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
    railSurface: DesktopTheme.railSurfaceFor(
      scheme.primary,
      isDark: isDark,
      amoled: scheme.surface == Colors.black,
    ),
    railForeground: Colors.white.withValues(alpha: 0.88),
    railMuted: Colors.white.withValues(alpha: 0.72),
    railSelectedSurface: DesktopTheme.railSelectedFor(
      scheme.primary,
      isDark: isDark,
    ),
    railSelectedForeground: Colors.white,
    railBorder: Colors.white.withValues(alpha: 0.10),
    deskSurface: isDark ? scheme.surface : scheme.surfaceContainerLow,
    sheetSurface: isDark ? scheme.surfaceContainerLow : scheme.surface,
    ruleColor: palette?.outlineSoft ?? scheme.outlineVariant,
  );

  final radiusMd = BorderRadius.circular(Radii.md);
  final radiusSm = BorderRadius.circular(Radii.sm);
  final radiusLg = BorderRadius.circular(Radii.lg);

  return base.copyWith(
    extensions: [
      ...base.extensions.values.where(
        (extension) => extension is! DesktopTheme,
      ),
      desktop,
    ],
    textTheme: desktop.applyTo(base.textTheme),
    primaryTextTheme: desktop.applyTo(base.primaryTextTheme),
    scaffoldBackgroundColor: scheme.surface,
    // Keyboard focus must be visible at a glance on desktop (the token
    // focusRing drives custom rings; this tints the M3 focus overlay for
    // stock buttons/fields too).
    focusColor: scheme.primary.withValues(alpha: 0.18),
    cardTheme: base.cardTheme.copyWith(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: desktop.panelSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: radiusLg,
        side: BorderSide(color: desktop.panelBorder),
      ),
    ),
    dialogTheme: base.dialogTheme.copyWith(
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.xl),
        side: BorderSide(color: desktop.panelBorder),
      ),
      titleTextStyle: desktop
          .applyTo(base.textTheme)
          .titleLarge
          ?.copyWith(color: scheme.onSurface),
    ),
    dividerTheme: DividerThemeData(
      color: desktop.rowDivider,
      thickness: 1,
      space: 1,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.hovered) ? 10 : 8,
      ),
      radius: const Radius.circular(5),
      crossAxisMargin: 2,
      thumbColor: WidgetStateProperty.resolveWith((states) {
        final baseColor = scheme.onSurfaceVariant;
        if (states.contains(WidgetState.dragged)) {
          return baseColor.withValues(alpha: 0.55);
        }
        if (states.contains(WidgetState.hovered)) {
          return baseColor.withValues(alpha: 0.38);
        }
        return baseColor.withValues(alpha: 0.22);
      }),
      mainAxisMargin: 2,
      trackColor: const WidgetStatePropertyAll(Colors.transparent),
      trackBorderColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: Size(0, desktop.controlHeight),
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
        textStyle: desktop
            .applyTo(base.textTheme)
            .labelLarge
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: Size(0, desktop.controlHeight),
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        side: BorderSide(color: desktop.panelBorder),
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
        textStyle: desktop
            .applyTo(base.textTheme)
            .labelLarge
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(36, 36),
        padding: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
      ),
    ),
    menuButtonTheme: MenuButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(0, desktop.controlHeight)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: Space.sm),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: radiusSm),
        ),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 350),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: desktop.tooltipSurface,
        borderRadius: radiusSm,
        boxShadow: [
          BoxShadow(
            color: desktop.shadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      textStyle: base.textTheme.labelSmall?.copyWith(
        color: desktop.tooltipForeground,
        fontSize: 11,
        fontWeight: FontWeight.w500,
      ),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(8),
        shadowColor: WidgetStatePropertyAll(desktop.shadow),
        side: WidgetStatePropertyAll(BorderSide(color: desktop.panelBorder)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: radiusMd),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: desktop.shadow,
      shape: RoundedRectangleBorder(
        borderRadius: radiusMd,
        side: BorderSide(color: desktop.panelBorder),
      ),
      textStyle: base.textTheme.bodySmall?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w500,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: base.textTheme.bodyMedium?.copyWith(
        color: scheme.onInverseSurface,
      ),
      shape: RoundedRectangleBorder(borderRadius: radiusMd),
      elevation: 6,
    ),
    dataTableTheme: DataTableThemeData(
      headingRowColor: WidgetStatePropertyAll(desktop.tableHeader),
      headingRowHeight: desktop.rowHeight,
      dataRowMinHeight: desktop.rowHeight,
      dataRowMaxHeight: desktop.rowHeight,
      horizontalMargin: Space.md,
      columnSpacing: Space.lg,
      dividerThickness: 1,
      headingTextStyle: base.textTheme.labelSmall?.copyWith(
        color: scheme.onSurfaceVariant,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
      ),
      dataTextStyle: base.textTheme.bodySmall?.copyWith(
        color: scheme.onSurface,
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: scheme.primary,
      selectionColor: scheme.primaryContainer.withValues(alpha: 0.6),
      selectionHandleColor: scheme.primary,
    ),
    listTileTheme: ListTileThemeData(
      minVerticalPadding: desktop.isCompact ? 4 : 8,
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.sm),
      shape: RoundedRectangleBorder(borderRadius: radiusSm),
      dense: desktop.isCompact,
    ),
  );
}
