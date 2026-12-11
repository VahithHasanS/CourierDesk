import 'package:flutter/material.dart';

import '../../core/settings/theme_settings.dart';
import 'app_tokens.dart';

/// Builds the Material 3 theme for a palette, brightness and density.
///
/// All screens read colours and text styles from the theme, never from
/// hard-coded hex values.
ThemeData buildAppTheme(
  ThemeSettings settings,
  Brightness brightness, {
  Color? dynamicSeed,
}) {
  final isDark = brightness == Brightness.dark;
  final seed = settings.palette.seed;
  var scheme = ColorScheme.fromSeed(
    seedColor: settings.dynamicColor && dynamicSeed != null
        ? dynamicSeed
        : seed,
    brightness: brightness,
  );

  final baseSurface = isDark
      ? (settings.amoled ? const Color(0xFF000000) : const Color(0xFF0B1120))
      : const Color(0xFFF7F8FA);
  final cardSurface = isDark
      ? (settings.amoled ? const Color(0xFF0A0A0A) : const Color(0xFF111827))
      : Colors.white;
  final raisedSurface = isDark
      ? (settings.amoled ? const Color(0xFF141414) : const Color(0xFF172033))
      : const Color(0xFFF1F3F7);
  final highestSurface = isDark
      ? (settings.amoled ? const Color(0xFF1C1C1C) : const Color(0xFF1F2A3C))
      : const Color(0xFFE7EBF2);

  scheme = scheme.copyWith(
    surface: baseSurface,
    surfaceDim: baseSurface,
    surfaceBright: isDark ? raisedSurface : Colors.white,
    surfaceContainerLowest: isDark ? baseSurface : Colors.white,
    surfaceContainerLow: cardSurface,
    surfaceContainer: cardSurface,
    surfaceContainerHigh: raisedSurface,
    surfaceContainerHighest: highestSurface,
  );

  final heroStart = Color.lerp(seed, Colors.black, isDark ? 0.34 : 0.10)!;
  final heroEnd = Color.lerp(seed, Colors.black, isDark ? 0.62 : 0.46)!;

  final colors = AppPaletteColors(
    success: isDark ? const Color(0xFF34D399) : const Color(0xFF047857),
    onSuccess: isDark ? const Color(0xFF052E23) : Colors.white,
    successSurface: isDark ? const Color(0xFF0C2C22) : const Color(0xFFE6F6EF),
    warning: isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309),
    onWarning: isDark ? const Color(0xFF3A2503) : Colors.white,
    warningSurface: isDark ? const Color(0xFF2F2205) : const Color(0xFFFDF3E0),
    danger: isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626),
    onDanger: isDark ? const Color(0xFF3F0808) : Colors.white,
    dangerSurface: isDark ? const Color(0xFF33110F) : const Color(0xFFFDECEC),
    info: isDark ? const Color(0xFF60A5FA) : const Color(0xFF0369A1),
    infoSurface: isDark ? const Color(0xFF0B2542) : const Color(0xFFE7F2FC),
    heroStart: heroStart,
    heroEnd: heroEnd,
    heroForeground: Colors.white,
    heroMuted: Colors.white.withValues(alpha: 0.74),
    sunkenSurface: isDark
        ? (settings.amoled ? const Color(0xFF050505) : const Color(0xFF080D17))
        : const Color(0xFFF0F2F7),
    outlineSoft: isDark
        ? (settings.amoled ? const Color(0xFF1E1E1E) : const Color(0xFF243044))
        : const Color(0xFFE2E6EE),
    glow: seed.withValues(alpha: isDark ? 0.42 : 0.24),
  );

  final textTheme = _buildTextTheme(scheme, brightness);

  final radiusMd = BorderRadius.circular(Radii.md);
  final radiusLg = BorderRadius.circular(Radii.lg);
  final radiusXl = BorderRadius.circular(Radii.xl);

  final visualDensity = settings.density == AppDensity.compact
      ? VisualDensity.compact
      : VisualDensity.standard;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: baseSurface,
    canvasColor: baseSurface,
    visualDensity: visualDensity,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    splashFactory: InkSparkle.splashFactory,
    extensions: [colors],
    appBarTheme: AppBarThemeData(
      backgroundColor: baseSurface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: Space.md,
      toolbarHeight: settings.density == AppDensity.compact ? 52 : 60,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontFamily: Fonts.display,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      iconTheme: IconThemeData(color: scheme.onSurface, size: 22),
      actionsIconTheme: IconThemeData(color: scheme.onSurface, size: 22),
    ),
    cardTheme: CardThemeData(
      color: cardSurface,
      surfaceTintColor: Colors.transparent,
      shadowColor: isDark ? Colors.transparent : const Color(0x14000000),
      elevation: isDark ? 0 : 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: radiusXl,
        side: BorderSide(color: colors.outlineSoft),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: colors.outlineSoft,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: isDark ? colors.sunkenSurface : Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.md,
      ),
      hintStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
      ),
      labelStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      floatingLabelStyle: textTheme.bodySmall?.copyWith(
        color: scheme.primary,
        fontWeight: FontWeight.w600,
      ),
      errorStyle: textTheme.bodySmall?.copyWith(color: colors.danger),
      border: OutlineInputBorder(
        borderRadius: radiusMd,
        borderSide: BorderSide(color: colors.outlineSoft),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radiusMd,
        borderSide: BorderSide(color: colors.outlineSoft),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radiusMd,
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radiusMd,
        borderSide: BorderSide(color: colors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radiusMd,
        borderSide: BorderSide(color: colors.danger, width: 1.6),
      ),
      prefixIconColor: scheme.onSurfaceVariant,
      suffixIconColor: scheme.onSurfaceVariant,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, Sizes.minTouch),
        padding: const EdgeInsets.symmetric(horizontal: Space.xl),
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
        textStyle: textTheme.labelLarge?.copyWith(
          fontFamily: Fonts.body,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, Sizes.minTouch),
        padding: const EdgeInsets.symmetric(horizontal: Space.xl),
        side: BorderSide(color: colors.outlineSoft),
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        shape: RoundedRectangleBorder(borderRadius: radiusMd),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: isDark ? colors.sunkenSurface : Colors.white,
      selectedColor: scheme.primaryContainer,
      secondarySelectedColor: scheme.primaryContainer,
      disabledColor: colors.sunkenSurface,
      side: BorderSide(color: colors.outlineSoft),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      labelStyle: textTheme.labelMedium!.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      secondaryLabelStyle: textTheme.labelMedium!.copyWith(
        fontWeight: FontWeight.w600,
        color: scheme.onPrimaryContainer,
      ),
      padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 6),
      showCheckmark: false,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 3,
      focusElevation: 3,
      hoverElevation: 4,
      highlightElevation: 2,
      shape: RoundedRectangleBorder(borderRadius: radiusLg),
      extendedTextStyle: textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      backgroundColor: cardSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: scheme.primaryContainer,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return textTheme.labelSmall?.copyWith(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          letterSpacing: 0.1,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 23,
          color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        );
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: cardSurface,
      elevation: 0,
      indicatorColor: scheme.primaryContainer,
      indicatorShape: RoundedRectangleBorder(borderRadius: radiusMd),
      selectedIconTheme: IconThemeData(
        color: scheme.onPrimaryContainer,
        size: 23,
      ),
      unselectedIconTheme: IconThemeData(
        color: scheme.onSurfaceVariant,
        size: 23,
      ),
      selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      minWidth: Sizes.railWidth,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: cardSurface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: cardSurface,
      showDragHandle: true,
      dragHandleColor: colors.outlineSoft,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xxl)),
      ),
      constraints: const BoxConstraints(maxWidth: 640),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: cardSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: radiusXl),
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontFamily: Fonts.display,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? highestSurface : const Color(0xFF111827),
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
      actionTextColor: isDark ? scheme.primary : const Color(0xFF93C5FD),
      shape: RoundedRectangleBorder(borderRadius: radiusMd),
      elevation: 4,
      insetPadding: const EdgeInsets.all(Space.md),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: scheme.onSurfaceVariant,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: 2,
      ),
      minVerticalPadding: Space.sm,
      shape: RoundedRectangleBorder(borderRadius: radiusMd),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: colors.sunkenSurface,
      circularTrackColor: colors.sunkenSurface,
    ),
    tabBarTheme: TabBarThemeData(
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      labelColor: scheme.onSurface,
      unselectedLabelColor: scheme.onSurfaceVariant,
      labelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      unselectedLabelStyle: textTheme.labelLarge,
      indicator: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      overlayColor: WidgetStatePropertyAll(
        scheme.primary.withValues(alpha: 0.06),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: isDark ? highestSurface : const Color(0xFF111827),
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      textStyle: textTheme.bodySmall?.copyWith(color: Colors.white),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: scheme.primary,
      selectionColor: scheme.primary.withValues(alpha: 0.22),
      selectionHandleColor: scheme.primary,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.linux: ZoomPageTransitionsBuilder(),
        TargetPlatform.windows: ZoomPageTransitionsBuilder(),
      },
    ),
  );
}

TextTheme _buildTextTheme(ColorScheme scheme, Brightness brightness) {
  final base = ThemeData(brightness: brightness, useMaterial3: true).textTheme;

  TextStyle display(TextStyle? style, double size, FontWeight weight) =>
      (style ?? const TextStyle()).copyWith(
        fontFamily: Fonts.display,
        fontSize: size,
        fontWeight: weight,
        height: 1.12,
        letterSpacing: -0.8,
        color: scheme.onSurface,
      );

  TextStyle body(TextStyle? style, double size, FontWeight weight) =>
      (style ?? const TextStyle()).copyWith(
        fontFamily: Fonts.body,
        fontSize: size,
        fontWeight: weight,
        height: 1.45,
        letterSpacing: -0.1,
        color: scheme.onSurface,
      );

  return base.copyWith(
    displayLarge: display(base.displayLarge, 40, FontWeight.w800),
    displayMedium: display(base.displayMedium, 34, FontWeight.w800),
    displaySmall: display(base.displaySmall, 30, FontWeight.w700),
    headlineLarge: display(base.headlineLarge, 28, FontWeight.w700),
    headlineMedium: display(base.headlineMedium, 24, FontWeight.w700),
    headlineSmall: display(base.headlineSmall, 21, FontWeight.w700),
    titleLarge: display(base.titleLarge, 19, FontWeight.w700),
    titleMedium: (base.titleMedium ?? const TextStyle()).copyWith(
      fontFamily: Fonts.display,
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 1.3,
      letterSpacing: -0.2,
      color: scheme.onSurface,
    ),
    titleSmall: (base.titleSmall ?? const TextStyle()).copyWith(
      fontFamily: Fonts.display,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 1.3,
      color: scheme.onSurface,
    ),
    bodyLarge: body(base.bodyLarge, 16, FontWeight.w400),
    bodyMedium: body(base.bodyMedium, 14, FontWeight.w400),
    bodySmall: body(base.bodySmall, 12.5, FontWeight.w400),
    labelLarge: (base.labelLarge ?? const TextStyle()).copyWith(
      fontFamily: Fonts.body,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.3,
      letterSpacing: 0.1,
      color: scheme.onSurface,
    ),
    labelMedium: (base.labelMedium ?? const TextStyle()).copyWith(
      fontFamily: Fonts.body,
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      height: 1.3,
      letterSpacing: 0.1,
      color: scheme.onSurfaceVariant,
    ),
    labelSmall: (base.labelSmall ?? const TextStyle()).copyWith(
      fontFamily: Fonts.body,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      height: 1.3,
      letterSpacing: 0.3,
      color: scheme.onSurfaceVariant,
    ),
  );
}
