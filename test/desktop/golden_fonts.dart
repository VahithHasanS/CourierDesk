import 'dart:io';

import 'package:flutter/services.dart';

/// Fonts every desktop golden needs, loaded once in `setUpAll`.
///
/// The two brand families come from `assets/`. MaterialIcons comes from the
/// Flutter SDK cache — without it every icon renders as a tofu box and the
/// golden cannot show what the screen really looks like. The SDK path is
/// derived from `FLUTTER_ROOT` (set by `flutter test`) or from the running
/// executable, so the test works on any machine; if neither resolves the
/// goldens still render, with boxes instead of icons.
Future<void> loadDesktopGoldenFonts() async {
  for (final (family, path) in [
    ('Inter', 'assets/fonts/Inter.ttf'),
    ('PlusJakartaSans', 'assets/fonts/PlusJakartaSans.ttf'),
  ]) {
    final bytes = File(path).readAsBytesSync();
    final loader = FontLoader(family)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }

  // Ledger serif (headings): regular + bold in one family. This SDK's
  // FontLoader has no weight descriptors, so bold headings may synthesize
  // from the regular face in goldens; the app itself declares weights.
  final serifLoader = FontLoader('LedgerSerif');
  for (final path in [
    'assets/fonts/LedgerSerif.ttf',
    'assets/fonts/LedgerSerif-Bold.ttf',
  ]) {
    final bytes = File(path).readAsBytesSync();
    serifLoader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await serifLoader.load();

  final icons = _materialIconsPath();
  if (icons == null) return;
  final bytes = File(icons).readAsBytesSync();
  final loader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

String? _materialIconsPath() {
  const relative =
      'bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final candidate = '$root/$relative';
    if (File(candidate).existsSync()) return candidate;
  }
  // flutter_tester lives at <flutter>/bin/cache/artifacts/engine/<platform>/.
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    final candidate =
        '${dir.path}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
    if (File(candidate).existsSync()) return candidate;
    if (dir.parent.path == dir.path) break;
    dir = dir.parent;
  }
  return null;
}
