import 'package:flutter/services.dart';

/// Small, consistent haptic vocabulary. No-op on platforms without haptics.
abstract final class Haptics {
  static Future<void> tap() => HapticFeedback.selectionClick();

  static Future<void> light() => HapticFeedback.lightImpact();

  static Future<void> medium() => HapticFeedback.mediumImpact();

  static Future<void> success() async {
    await HapticFeedback.lightImpact();
    await Future<void>.delayed(const Duration(milliseconds: 70));
    await HapticFeedback.mediumImpact();
  }

  static Future<void> warning() => HapticFeedback.heavyImpact();
}
