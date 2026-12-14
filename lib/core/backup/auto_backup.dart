import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../platform/app_platform.dart';
import '../preferences/app_preferences.dart';
import '../providers/app_providers.dart';
import 'backup_service.dart';

/// How often an automatic backup runs.
const autoBackupInterval = Duration(hours: 24);

/// How often the host checks whether a backup is due.
const autoBackupCheckInterval = Duration(minutes: 30);

/// True when no automatic backup exists yet or the last one is older than
/// [interval].
bool isAutoBackupDue(
  DateTime? last,
  DateTime now, {
  Duration interval = autoBackupInterval,
}) => last == null || now.difference(last) >= interval;

/// Writes one automatic backup when enabled and due, prunes retention and
/// records the run time. Returns the new file, or null when nothing ran.
///
/// Pure enough to test: the payload builder, clock and folder are injected.
Future<File?> autoBackupOnce({
  required AppPreferences prefs,
  required Future<Map<String, dynamic>> Function() payload,
  DateTime? now,
  Directory? directory,
}) async {
  if (!prefs.autoBackupEnabled) return null;
  final at = now ?? DateTime.now();
  if (!isAutoBackupDue(prefs.autoBackupLastAt, at)) return null;
  try {
    final dir = directory ?? await backupsDirectory();
    final file = await writeBackupFile(
      await payload(),
      automatic: true,
      directory: dir,
      at: at,
    );
    pruneAutoBackups(dir, keep: prefs.autoBackupRetention);
    await prefs.setAutoBackupLastAt(at);
    return file;
  } on Object {
    // A backup failure must never break the app; it retries on the next tick.
    return null;
  }
}

/// Runs [autoBackupOnce] at startup and every [autoBackupCheckInterval] while
/// the app is open (desktop only). Backups cannot run when the app is closed;
/// the UI says so.
class AutoBackupHost extends ConsumerStatefulWidget {
  const AutoBackupHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AutoBackupHost> createState() => _AutoBackupHostState();
}

class _AutoBackupHostState extends ConsumerState<AutoBackupHost> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (!AppPlatform.current.isDesktop) return;
    unawaited(_run());
    _timer = Timer.periodic(autoBackupCheckInterval, (_) => _run());
  }

  Future<void> _run() => autoBackupOnce(
    prefs: ref.read(appPreferencesProvider),
    payload: () => backupPayloadFrom(ref),
  );

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
