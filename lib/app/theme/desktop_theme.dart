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

  bool get isCompact => density == AppDensity.compact;

  /// Grid row height (DESIGN_SYSTEM_DESKTOP §2).
  double get rowHeight =>
      isCompact ? DesktopSizes.rowCompact : DesktopSizes.rowComfortable;

  /// Control height for toolbars and filter buttons.
  double get controlHeight => isCompact ? 32 : 36;

  /// Desktop type scale: display 28, title 22, large 18, body 15,
  /// base 13, label 11.
  TextTheme applyTo(TextTheme base) => base.copyWith(
    displaySmall: base.displaySmall?.copyWith(fontSize: 28),
    headlineMedium: base.headlineMedium?.copyWith(fontSize: 22),
    titleLarge: base.titleLarge?.copyWith(fontSize: 18),
    bodyLarge: base.bodyLarge?.copyWith(fontSize: 15),
    bodyMedium: base.bodyMedium?.copyWith(fontSize: 13),
    labelSmall: base.labelSmall?.copyWith(fontSize: 11),
  );

  /// Money and counters: tabular figures so digits never shift a column.
  TextStyle? tabular(TextStyle? style) =>
      style?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  static DesktopTheme of(BuildContext context) =>
      Theme.of(context).extension<DesktopTheme>() ?? _fallback(context);

  static DesktopTheme _fallback(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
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
  final desktop = DesktopTheme(
    density: density,
    hoverSurface: scheme.surfaceContainerHigh,
    pressedSurface: scheme.surfaceContainerHighest,
    selectedSurface: scheme.primaryContainer,
    selectedForeground: scheme.onPrimaryContainer,
    focusRing: scheme.primary,
    tableHeader: palette?.sunkenSurface ?? scheme.surfaceContainerLow,
    rowDivider: scheme.outlineVariant,
    tooltipSurface: scheme.inverseSurface,
    tooltipForeground: scheme.onInverseSurface,
  );

  final radiusMd = BorderRadius.circular(Radii.md);
  final radiusSm = BorderRadius.circular(Radii.sm);

  return base.copyWith(
    extensions: [
      ...base.extensions.values.where(
        (extension) => extension is! DesktopTheme,
      ),
      desktop,
    ],
    textTheme: desktop.applyTo(base.textTheme),
    primaryTextTheme: desktop.applyTo(base.primaryTextTheme),
    scrollbarTheme: ScrollbarThemeData(
      thickness: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.hovered) ? 10 : 8,
      ),
      radius: const Radius.circular(5),
      crossAxisMargin: 2,
      mainAxisMargin: 2,
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.dragged) ||
                states.contains(WidgetState.hovered)
            ? scheme.outline
            : scheme.outlineVariant,
      ),
      trackColor: const WidgetStatePropertyAll(Colors.transparent),
      trackBorderColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 450),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: radiusSm,
      ),
      textStyle: base.textTheme.labelSmall?.copyWith(
        color: scheme.onInverseSurface,
        fontSize: 11,
      ),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
        elevation: const WidgetStatePropertyAll(3),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: radiusMd),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: 4),
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: scheme.surfaceContainerHigh,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: radiusMd),
      textStyle: base.textTheme.bodySmall,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      titleTextStyle: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: base.textTheme.bodyMedium,
    ),
    dataTableTheme: DataTableThemeData(
      headingRowColor: WidgetStatePropertyAll(desktop.tableHeader),
      headingRowHeight: desktop.rowHeight,
      dataRowMinHeight: desktop.rowHeight,
      dataRowMaxHeight: desktop.rowHeight,
      horizontalMargin: Space.sm,
      columnSpacing: Space.md,
      dividerThickness: 1,
      headingTextStyle: base.textTheme.labelSmall?.copyWith(
        color: scheme.onSurfaceVariant,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
      dataTextStyle: base.textTheme.bodySmall,
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
      thickness: 1,
      space: 1,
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
