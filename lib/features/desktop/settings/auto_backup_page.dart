import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/backup/backup_service.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../core/providers/app_providers.dart';

/// Automatic local backups with retention, a manual "back up now", and a
/// restore path (file picker → preview → apply).
///
/// Backups run only while the app is open; the page says so instead of
/// implying background work.
class AutoBackupPage extends ConsumerStatefulWidget {
  const AutoBackupPage({super.key});

  @override
  ConsumerState<AutoBackupPage> createState() => _AutoBackupPageState();
}

class _AutoBackupPageState extends ConsumerState<AutoBackupPage> {
  late Future<List<BackupFileInfo>> _files = _list();
  bool _busy = false;

  Future<List<BackupFileInfo>> _list() async =>
      listBackupFilesIn(await backupsDirectory());

  void _reload() => setState(() {
    _files = _list();
  });

  AppPreferences get _prefs => ref.read(appPreferencesProvider);

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _backupNow() async {
    setState(() => _busy = true);
    try {
      final payload = await backupPayloadFrom(ref);
      final directory = await backupsDirectory();
      final file = writeBackupFileSync(
        payload,
        automatic: false,
        directory: directory,
      );
      if (!mounted) return;
      _snack('Backup written to ${file.path}.');
      _reload();
    } on Object {
      if (mounted) _snack('Could not write the backup.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreFile([BackupFileInfo? info]) async {
    String raw;
    String label;
    if (info != null) {
      raw = info.file.readAsStringSync();
      label = info.name;
    } else {
      String? path;
      try {
        final picked = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['json'],
          dialogTitle: 'Choose a CourierDesk backup file',
        );
        path = picked.isEmpty ? null : picked.first.path;
      } on Object {
        path = null;
      }
      if (path == null) return;
      raw = File(path).readAsStringSync();
      label = path.split('/').last;
    }
    if (!mounted) return;

    final BackupPreview preview;
    try {
      preview = parseBackup(raw);
    } on Object {
      _snack('"$label" is not a CourierDesk backup. Nothing changed.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore backup?'),
        content: Text(
          'This replaces ALL current records with $label '
          '(${preview.exportedAt}):\n\n${preview.summary}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await applyBackup(ref, preview);
    if (!mounted) return;
    _snack('Backup restored.');
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final last = _prefs.autoBackupLastAt;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Backup', style: theme.textTheme.titleLarge),
              const SizedBox(height: Space.xs),
              Text(
                'Plain JSON files on this device (no encryption, ADR-016). '
                'Automatic backups run while CourierDesk is open.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.md),
              Material(
                color: scheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Radii.lg),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(Space.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Automatic backups'),
                        subtitle: Text(
                          last == null
                              ? 'Not run yet on this device.'
                              : 'Last automatic backup: ${last.toLocal()}',
                        ),
                        value: _prefs.autoBackupEnabled,
                        onChanged: (value) async {
                          await _prefs.setAutoBackupEnabled(value);
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: Space.xs),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Keep the newest automatic backups',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          DropdownButton<int>(
                            // A stored value outside the choices falls back to 10.
                            value:
                                const [
                                  5,
                                  10,
                                  20,
                                  50,
                                ].contains(_prefs.autoBackupRetention)
                                ? _prefs.autoBackupRetention
                                : 10,
                            items: const [
                              DropdownMenuItem(value: 5, child: Text('5')),
                              DropdownMenuItem(value: 10, child: Text('10')),
                              DropdownMenuItem(value: 20, child: Text('20')),
                              DropdownMenuItem(value: 50, child: Text('50')),
                            ],
                            onChanged: (value) async {
                              if (value == null) return;
                              await _prefs.setAutoBackupRetention(value);
                              final dir = await backupsDirectory();
                              pruneAutoBackups(dir, keep: value);
                              if (!mounted) return;
                              setState(() {});
                              _reload();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: Space.sm),
                      Wrap(
                        spacing: Space.xs,
                        runSpacing: Space.xs,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: _busy ? null : _backupNow,
                            icon: const Icon(Icons.save_outlined, size: 18),
                            label: const Text('Back up now'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _restoreFile,
                            icon: const Icon(Icons.restore_rounded, size: 18),
                            label: const Text('Restore from file…'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Space.md),
              Text(
                'Backup files',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: Space.xs),
              FutureBuilder<List<BackupFileInfo>>(
                future: _files,
                builder: (context, snapshot) {
                  final files = snapshot.data ?? const <BackupFileInfo>[];
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const LinearProgressIndicator(minHeight: 2);
                  }
                  if (files.isEmpty) {
                    return Text(
                      'No backup files yet. One is written automatically '
                      'while the app is open, or use "Back up now".',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    );
                  }
                  return Material(
                    color: scheme.surfaceContainerLow,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Radii.lg),
                      side: BorderSide(color: scheme.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        for (final (index, info) in files.indexed) ...[
                          if (index > 0)
                            Divider(height: 1, color: scheme.outlineVariant),
                          ListTile(
                            dense: true,
                            leading: Icon(
                              info.automatic
                                  ? Icons.autorenew_rounded
                                  : Icons.save_outlined,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                            title: Text(
                              info.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                            subtitle: Text(
                              '${info.modified.toLocal()} · '
                              '${(info.size / 1024).toStringAsFixed(1)} KB'
                              '${info.automatic ? ' · automatic' : ''}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            trailing: TextButton(
                              onPressed: () => _restoreFile(info),
                              child: const Text('Restore'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
