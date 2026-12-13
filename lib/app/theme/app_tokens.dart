import 'package:flutter/material.dart';

/// Raw design tokens. Screens must not hard-code these values; they come from
/// the theme, theme extensions or these constants.

abstract final class Space {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 48;
  static const double giant = 64;
}

abstract final class Radii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double pill = 999;
}

abstract final class Sizes {
  static const double minTouch = 48;
  static const double contentMax = 1180;
  static const double railWidth = 84;
  static const double listPaneMin = 360;
  static const double listPaneMax = 440;
  static const double compactBreakpoint = 600;
  static const double mediumBreakpoint = 900;
  static const double expandedBreakpoint = 1240;
}

/// Desktop-only measurements (Linux/Windows shell, v2.0.0).
///
/// The mobile [Sizes] stay untouched: desktop is an additive layout, not a
/// second meaning for the phone numbers. Values come from
/// `DESIGN_SYSTEM_DESKTOP.md` §3.
abstract final class DesktopSizes {
  /// Below this width the app keeps the mobile shell (DESKTOP.md §4.2).
  static const double minWindowWidth = 900;
  static const double minWindowHeight = 600;

  static const double topBarMin = 56;
  static const double railCompact = 72;
  static const double railExtended = 236;

  /// Extended rail breakpoint. Below this the rail is icon-only.
  static const double railExtendedBreakpoint = 1400;

  /// At or below this text scale the extended rail can show labels.
  static const double railMaxTextScale = 1.3;

  static const double listMin = 380;
  static const double listMax = 520;
  static const double listDefault = 440;
  static const double aside = 320;
  static const double contentMax = 1400;
  static const double paletteWidth = 640;

  /// Row heights for the desktop data grid.
  static const double rowCompact = 36;
  static const double rowComfortable = 44;

  /// Below this top-bar width the global search is an icon, not a field.
  static const double searchFieldMinWidth = 760;
  static const double searchFieldWidth = 300;

  /// Below this top-bar width the sync chip loses its label.
  static const double syncLabelMinWidth = 980;
}

abstract final class Motion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration standard = Duration(milliseconds: 240);
  static const Duration slow = Duration(milliseconds: 380);
  static const Duration hero = Duration(milliseconds: 520);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve move = Curves.easeInOutCubic;
}

abstract final class Fonts {
  static const String display = 'PlusJakartaSans';
  static const String body = 'Inter';
}

/// Semantic colours that Material 3 does not express directly.
/// Pair every colour with an icon or text; never rely on colour alone.
@immutable
class AppPaletteColors extends ThemeExtension<AppPaletteColors> {
  const AppPaletteColors({
    required this.success,
    required this.onSuccess,
    required this.successSurface,
    required this.warning,
    required this.onWarning,
    required this.warningSurface,
    required this.danger,
    required this.onDanger,
    required this.dangerSurface,
    required this.info,
    required this.infoSurface,
    required this.heroStart,
    required this.heroEnd,
    required this.heroForeground,
    required this.heroMuted,
    required this.sunkenSurface,
    required this.outlineSoft,
    required this.glow,
  });

  final Color success;
  final Color onSuccess;
  final Color successSurface;
  final Color warning;
  final Color onWarning;
  final Color warningSurface;
  final Color danger;
  final Color onDanger;
  final Color dangerSurface;
  final Color info;
  final Color infoSurface;
  final Color heroStart;
  final Color heroEnd;
  final Color heroForeground;
  final Color heroMuted;
  final Color sunkenSurface;
  final Color outlineSoft;
  final Color glow;

  LinearGradient get heroGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [heroStart, heroEnd],
  );

  @override
  AppPaletteColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successSurface,
    Color? warning,
    Color? onWarning,
    Color? warningSurface,
    Color? danger,
    Color? onDanger,
    Color? dangerSurface,
    Color? info,
    Color? infoSurface,
    Color? heroStart,
    Color? heroEnd,
    Color? heroForeground,
    Color? heroMuted,
    Color? sunkenSurface,
    Color? outlineSoft,
    Color? glow,
  }) {
    return AppPaletteColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successSurface: successSurface ?? this.successSurface,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningSurface: warningSurface ?? this.warningSurface,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      dangerSurface: dangerSurface ?? this.dangerSurface,
      info: info ?? this.info,
      infoSurface: infoSurface ?? this.infoSurface,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      heroForeground: heroForeground ?? this.heroForeground,
      heroMuted: heroMuted ?? this.heroMuted,
      sunkenSurface: sunkenSurface ?? this.sunkenSurface,
      outlineSoft: outlineSoft ?? this.outlineSoft,
      glow: glow ?? this.glow,
    );
  }

  @override
  AppPaletteColors lerp(ThemeExtension<AppPaletteColors>? other, double t) {
    if (other is! AppPaletteColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return AppPaletteColors(
      success: mix(success, other.success),
      onSuccess: mix(onSuccess, other.onSuccess),
      successSurface: mix(successSurface, other.successSurface),
      warning: mix(warning, other.warning),
      onWarning: mix(onWarning, other.onWarning),
      warningSurface: mix(warningSurface, other.warningSurface),
      danger: mix(danger, other.danger),
      onDanger: mix(onDanger, other.onDanger),
      dangerSurface: mix(dangerSurface, other.dangerSurface),
      info: mix(info, other.info),
      infoSurface: mix(infoSurface, other.infoSurface),
      heroStart: mix(heroStart, other.heroStart),
      heroEnd: mix(heroEnd, other.heroEnd),
      heroForeground: mix(heroForeground, other.heroForeground),
      heroMuted: mix(heroMuted, other.heroMuted),
      sunkenSurface: mix(sunkenSurface, other.sunkenSurface),
      outlineSoft: mix(outlineSoft, other.outlineSoft),
      glow: mix(glow, other.glow),
    );
  }
}

extension AppThemeAccess on BuildContext {
  AppPaletteColors get palette => Theme.of(this).extension<AppPaletteColors>()!;
}
