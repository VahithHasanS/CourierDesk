import 'dart:ui' show Size;

import 'package:flutter/foundation.dart';

/// A window's size, optional position and maximised state.
///
/// Pure data: no window toolkit is imported here, so the same model is used by
/// tests, preferences and the desktop implementation. Positions are in logical
/// pixels; a null [left]/[top] means "the OS decides" (first run, or after a
/// layout reset).
@immutable
class WindowBounds {
  const WindowBounds({
    required this.width,
    required this.height,
    this.left,
    this.top,
    this.maximised = false,
  });

  /// Smallest usable window. Below this the desktop shell cannot show a rail
  /// and two panes without clipping.
  static const Size minimumSize = Size(900, 600);

  /// First-run size; also the fallback when saved bounds are unusable.
  static const Size defaultSize = Size(1280, 800);

  /// How many pixels of the window must stay inside the screen, so a remembered
  /// position can never hide the title bar or the close button.
  static const double minimumVisible = 120;

  /// Default geometry for a first launch.
  static const initial = WindowBounds(
    width: 1280,
    height: 800,
    left: null,
    top: null,
  );

  final double width;
  final double height;
  final double? left;
  final double? top;
  final bool maximised;

  /// True once a concrete position is known.
  bool get hasPosition => left != null && top != null;

  /// Clamps these bounds into [screen], keeping the window usable.
  ///
  /// - size never goes below [minimumSize] nor beyond the screen;
  /// - position keeps at least [minimumVisible] px of the window on screen;
  /// - `top` never goes above 0, so the title bar stays reachable;
  /// - unpositioned bounds stay unpositioned.
  WindowBounds clampedToScreen(
    Size screen, {
    double minimumVisible = WindowBounds.minimumVisible,
  }) {
    final maxWidth = screen.width < minimumSize.width
        ? minimumSize.width
        : screen.width;
    final maxHeight = screen.height < minimumSize.height
        ? minimumSize.height
        : screen.height;
    final clampedWidth = width.clamp(minimumSize.width, maxWidth);
    final clampedHeight = height.clamp(minimumSize.height, maxHeight);

    if (!hasPosition) {
      return WindowBounds(
        width: clampedWidth,
        height: clampedHeight,
        maximised: maximised,
      );
    }

    final minLeft = -(clampedWidth - minimumVisible);
    final maxLeft = screen.width - minimumVisible;
    final maxTop = screen.height - minimumVisible;
    return WindowBounds(
      width: clampedWidth,
      height: clampedHeight,
      left: left!.clamp(minLeft < maxLeft ? minLeft : maxLeft, maxLeft),
      top: top!.clamp(0.0, maxTop < 0 ? 0.0 : maxTop),
      maximised: maximised,
    );
  }

  WindowBounds copyWith({
    double? width,
    double? height,
    double? left,
    double? top,
    bool? maximised,
    bool clearPosition = false,
  }) {
    return WindowBounds(
      width: width ?? this.width,
      height: height ?? this.height,
      left: clearPosition ? null : (left ?? this.left),
      top: clearPosition ? null : (top ?? this.top),
      maximised: maximised ?? this.maximised,
    );
  }

  Map<String, Object?> toJson() => {
    'width': width,
    'height': height,
    if (left != null) 'left': left,
    if (top != null) 'top': top,
    'maximised': maximised,
  };

  /// Tolerant parse: a corrupt or partial stored value yields null so the app
  /// falls back to [initial] instead of failing to start.
  static WindowBounds? fromJson(Object? json) {
    if (json is! Map) return null;
    final width = _positiveDouble(json['width']);
    final height = _positiveDouble(json['height']);
    if (width == null || height == null) return null;
    final left = _double(json['left']);
    final top = _double(json['top']);
    return WindowBounds(
      width: width,
      height: height,
      left: left,
      top: top,
      maximised: json['maximised'] == true,
    );
  }

  static double? _double(Object? value) => switch (value) {
    final num n when n.isFinite => n.toDouble(),
    _ => null,
  };

  static double? _positiveDouble(Object? value) {
    final parsed = _double(value);
    return parsed != null && parsed > 0 ? parsed : null;
  }

  @override
  bool operator ==(Object other) =>
      other is WindowBounds &&
      other.width == width &&
      other.height == height &&
      other.left == left &&
      other.top == top &&
      other.maximised == maximised;

  @override
  int get hashCode => Object.hash(width, height, left, top, maximised);

  @override
  String toString() =>
      'WindowBounds(${width}x$height at ${left ?? '-'},${top ?? '-'}'
      '${maximised ? ', maximised' : ''})';
}

/// Controls the OS window: restore, capture and reset geometry.
///
/// Implemented with `window_manager` in D1.2. Tests and unsupported platforms
/// use [NoopWindowService], so nothing here needs `dart:io`.
abstract interface class WindowService {
  /// False on Android/iOS and web.
  bool get isSupported;

  /// Applies [saved] (clamped into [screen]) or [WindowBounds.initial], then
  /// shows the window. Returns the geometry actually applied.
  ///
  /// Pass [screen] when the caller already knows the monitor size. When it is
  /// null the service asks the OS (desktop) and falls back to
  /// [WindowBounds.defaultSize], so shared code never needs a display API.
  Future<WindowBounds> restore({
    WindowBounds? saved,
    Size? screen,
    String? title,
  });

  /// Current geometry, or null when unsupported.
  Future<WindowBounds?> capture();

  /// Applies [bounds] immediately (used by the reset action).
  Future<void> apply(WindowBounds bounds);

  /// Forgets saved geometry and returns to the first-run layout.
  Future<WindowBounds> reset({Size? screen});

  /// Updates the window title.
  Future<void> setTitle(String title);

  /// Shows and focuses the window.
  Future<void> show();

  /// Registers a callback for geometry changes caused by the user (move,
  /// resize, maximise). Implementations debounce; the no-op ignores it.
  ///
  /// Used to persist bounds without polling.
  void observeGeometry(void Function(WindowBounds bounds) onChanged);
}

/// No-op implementation for web, mobile and tests.
class NoopWindowService implements WindowService {
  const NoopWindowService({this.screenSize = const Size(1280, 800)});

  final Size screenSize;

  @override
  bool get isSupported => false;

  @override
  Future<WindowBounds> restore({
    WindowBounds? saved,
    Size? screen,
    String? title,
  }) async =>
      (saved ?? WindowBounds.initial).clampedToScreen(screen ?? screenSize);

  @override
  Future<WindowBounds?> capture() async => null;

  @override
  Future<void> apply(WindowBounds bounds) async {}

  @override
  Future<WindowBounds> reset({Size? screen}) async =>
      WindowBounds.initial.clampedToScreen(screen ?? screenSize);

  @override
  Future<void> setTitle(String title) async {}

  @override
  Future<void> show() async {}

  @override
  void observeGeometry(void Function(WindowBounds bounds) onChanged) {}
}
