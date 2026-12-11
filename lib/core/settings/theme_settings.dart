import 'package:flutter/material.dart';

enum AppThemeMode { system, light, dark }

enum AppDensity { comfortable, compact }

enum AppPalette {
  indigoInk,
  tealTidal,
  royalViolet,
  emerald,
  ocean,
  sunsetAmber,
  rose,
}

extension AppPaletteX on AppPalette {
  String get label => switch (this) {
    AppPalette.indigoInk => 'Indigo Ink',
    AppPalette.tealTidal => 'Teal Tidal',
    AppPalette.royalViolet => 'Royal Violet',
    AppPalette.emerald => 'Emerald',
    AppPalette.ocean => 'Ocean',
    AppPalette.sunsetAmber => 'Sunset Amber',
    AppPalette.rose => 'Rose',
  };

  String get note => switch (this) {
    AppPalette.indigoInk => 'Calm, confident, classic',
    AppPalette.tealTidal => 'Fresh and grounded',
    AppPalette.royalViolet => 'Rich and expressive',
    AppPalette.emerald => 'Money-green and steady',
    AppPalette.ocean => 'Cool and precise',
    AppPalette.sunsetAmber => 'Warm and energetic',
    AppPalette.rose => 'Bold and modern',
  };

  Color get seed => switch (this) {
    AppPalette.indigoInk => const Color(0xFF4F46E5),
    AppPalette.tealTidal => const Color(0xFF0F766E),
    AppPalette.royalViolet => const Color(0xFF7C3AED),
    AppPalette.emerald => const Color(0xFF059669),
    AppPalette.ocean => const Color(0xFF0284C7),
    AppPalette.sunsetAmber => const Color(0xFFEA580C),
    AppPalette.rose => const Color(0xFFE11D48),
  };
}

@immutable
class ThemeSettings {
  const ThemeSettings({
    this.mode = AppThemeMode.system,
    this.palette = AppPalette.indigoInk,
    this.amoled = false,
    this.dynamicColor = false,
    this.textScale = 1,
    this.density = AppDensity.comfortable,
    this.reduceMotion = false,
  });

  final AppThemeMode mode;
  final AppPalette palette;
  final bool amoled;
  final bool dynamicColor;
  final double textScale;
  final AppDensity density;
  final bool reduceMotion;

  bool get isDarkPreferred => mode == AppThemeMode.dark;

  ThemeSettings copyWith({
    AppThemeMode? mode,
    AppPalette? palette,
    bool? amoled,
    bool? dynamicColor,
    double? textScale,
    AppDensity? density,
    bool? reduceMotion,
  }) {
    return ThemeSettings(
      mode: mode ?? this.mode,
      palette: palette ?? this.palette,
      amoled: amoled ?? this.amoled,
      dynamicColor: dynamicColor ?? this.dynamicColor,
      textScale: textScale ?? this.textScale,
      density: density ?? this.density,
      reduceMotion: reduceMotion ?? this.reduceMotion,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ThemeSettings &&
          other.mode == mode &&
          other.palette == palette &&
          other.amoled == amoled &&
          other.dynamicColor == dynamicColor &&
          other.textScale == textScale &&
          other.density == density &&
          other.reduceMotion == reduceMotion;

  @override
  int get hashCode => Object.hash(
    mode,
    palette,
    amoled,
    dynamicColor,
    textScale,
    density,
    reduceMotion,
  );
}
