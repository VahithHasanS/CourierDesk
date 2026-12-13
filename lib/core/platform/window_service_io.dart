import 'dart:async';
import 'dart:ui' show Offset, Size;

import 'package:screen_retriever/screen_retriever.dart';
import 'package:window_manager/window_manager.dart';

import 'window_service.dart';

/// Builds the real window service. Web resolves the stub instead, so this file
/// (and `window_manager`'s `dart:io`) never reaches a browser build.
WindowService createPlatformWindowService() => WindowManagerWindowService();

/// A [WindowService] backed by `window_manager`.
///
/// Only ever constructed on desktop (see [WindowService]
/// / `AppPlatform.supportsWindowManagement`). Every call is wrapped so a
/// missing platform implementation degrades instead of crashing startup.
class WindowManagerWindowService with WindowListener implements WindowService {
  WindowManagerWindowService({Future<Size?> Function()? primaryDisplaySize})
    : _primaryDisplaySize = primaryDisplaySize ?? _queryPrimaryDisplay;

  /// Injectable for tests; defaults to the OS primary display.
  final Future<Size?> Function() _primaryDisplaySize;

  final List<void Function(WindowBounds bounds)> _geometryListeners = [];
  Timer? _debounce;
  bool _listening = false;

  /// Geometry before a maximise, so un-maximising (and the next launch) keeps
  /// the size the user actually chose instead of a screen-sized frame.
  WindowBounds? _lastNormal;

  @override
  bool get isSupported => true;

  @override
  Future<WindowBounds> restore({
    WindowBounds? saved,
    Size? screen,
    String? title,
  }) async {
    final target = (saved ?? WindowBounds.initial).clampedToScreen(
      await _screen(screen),
    );
    final manager = WindowManager.instance;
    await manager.ensureInitialized();
    await manager.waitUntilReadyToShow(
      WindowOptions(
        size: Size(target.width, target.height),
        // A remembered position is restored below; a fresh install is centred.
        center: !target.hasPosition,
        title: title,
      ),
    );
    if (target.hasPosition) {
      await manager.setPosition(Offset(target.left!, target.top!));
    }
    if (target.maximised) await manager.maximize();
    _lastNormal = target.copyWith(maximised: false);
    await manager.show();
    await manager.focus();
    // GDK only accepts geometry hints once the window is realised, so the
    // 900x600 floor is applied after `show` — applying it earlier is silently
    // dropped (verified with xprop on Xvfb, D1.2).
    await manager.setMinimumSize(WindowBounds.minimumSize);
    _startListening();
    return target;
  }

  @override
  Future<WindowBounds?> capture() async {
    try {
      final manager = WindowManager.instance;
      final maximised = await manager.isMaximized();
      final rect = await manager.getBounds();
      final current = WindowBounds(
        width: rect.width,
        height: rect.height,
        left: rect.left,
        top: rect.top,
      );
      if (!maximised) _lastNormal = current;
      final source = maximised ? (_lastNormal ?? current) : current;
      return source.copyWith(maximised: maximised);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> apply(WindowBounds bounds) async {
    try {
      final manager = WindowManager.instance;
      await manager.setMinimumSize(WindowBounds.minimumSize);
      if (bounds.maximised) {
        if (bounds.hasPosition) {
          await manager.setPosition(Offset(bounds.left!, bounds.top!));
        }
        await manager.maximize();
        return;
      }
      await manager.unmaximize();
      await manager.setSize(Size(bounds.width, bounds.height));
      if (bounds.hasPosition) {
        await manager.setPosition(Offset(bounds.left!, bounds.top!));
      }
      _lastNormal = bounds.copyWith(maximised: false);
    } on Object {
      // Unsupported platform or display: the window keeps its geometry.
    }
  }

  @override
  Future<WindowBounds> reset({Size? screen}) async {
    final target = WindowBounds.initial.clampedToScreen(await _screen(screen));
    try {
      final manager = WindowManager.instance;
      await manager.setMinimumSize(WindowBounds.minimumSize);
      await manager.unmaximize();
      await manager.setSize(Size(target.width, target.height));
      await manager.center();
      _lastNormal = target.copyWith(clearPosition: true);
      return await capture() ?? target.copyWith(clearPosition: true);
    } on Object {
      return target;
    }
  }

  @override
  Future<void> setTitle(String title) async {
    try {
      await WindowManager.instance.setTitle(title);
    } on Object {
      // Cosmetic only.
    }
  }

  @override
  Future<void> show() async {
    try {
      await WindowManager.instance.show();
      await WindowManager.instance.focus();
    } on Object {
      // Nothing to show on a headless or unsupported display.
    }
  }

  @override
  void observeGeometry(void Function(WindowBounds bounds) onChanged) {
    _geometryListeners.add(onChanged);
  }

  @override
  void onWindowResize() => _scheduleCapture();

  @override
  void onWindowResized() => _scheduleCapture();

  @override
  void onWindowMove() => _scheduleCapture();

  @override
  void onWindowMoved() => _scheduleCapture();

  @override
  void onWindowMaximize() => _scheduleCapture();

  @override
  void onWindowUnmaximize() => _scheduleCapture();

  @override
  void onWindowClose() => _scheduleCapture(immediate: true);

  void _startListening() {
    if (_listening) return;
    _listening = true;
    WindowManager.instance.addListener(this);
  }

  /// Dragging fires dozens of events per second; persist once the user stops.
  void _scheduleCapture({bool immediate = false}) {
    if (_geometryListeners.isEmpty) return;
    _debounce?.cancel();
    if (immediate) {
      unawaited(_emit());
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      unawaited(_emit());
    });
  }

  Future<void> _emit() async {
    final bounds = await capture();
    if (bounds == null) return;
    for (final listener in List.of(_geometryListeners)) {
      listener(bounds);
    }
  }

  Future<Size> _screen(Size? hint) async {
    if (hint != null) return hint;
    try {
      final display = await _primaryDisplaySize();
      if (display != null && !display.isEmpty) return display;
    } on Object {
      // Fall through to the default size.
    }
    return WindowBounds.defaultSize;
  }

  static Future<Size?> _queryPrimaryDisplay() async {
    try {
      final display = await ScreenRetriever.instance.getPrimaryDisplay();
      final visible = display.visibleSize ?? display.size;
      return visible.isEmpty ? null : visible;
    } on Object {
      return null;
    }
  }
}
