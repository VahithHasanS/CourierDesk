import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/database/app_database.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/status_pill.dart';

/// What the desktop sync panel shows about the offline-first engine: current
/// state, pending uploads by entity, recent sync events and the conflict inbox
/// with its two resolutions. It reads the existing engine only; the sync
/// protocol and the sign-in screen are unchanged.
class SyncActivityPage extends ConsumerStatefulWidget {
  const SyncActivityPage({super.key});

  @override
  ConsumerState<SyncActivityPage> createState() => _SyncActivityPageState();
}

class _SyncActivityPageState extends ConsumerState<SyncActivityPage> {
  late Future<List<SyncEventRow>> _events = _loadEvents();
  late Future<List<SyncConflictRow>> _conflicts = _loadConflicts();

  /// Inline outcome for a tap that cannot run (not signed in). It lives in
  /// the status panel rather than a snackbar: the page can be swapped out
  /// while the tap is being handled, and a snackbar lookup then crashed.
  String? _notice;

  Future<List<SyncEventRow>> _loadEvents() =>
      ref.read(syncEngineProvider.notifier).loadEvents();

  Future<List<SyncConflictRow>> _loadConflicts() =>
      ref.read(syncEngineProvider.notifier).loadConflicts();

  Future<void> _syncNow() async {
    // The status panel below shows the outcome (phase, message, pending
    // counts), so no snackbar after the await: looking up a ScaffoldMessenger
    // ancestor once the page may have been swapped out is unsafe and crashed.
    if (!ref.read(syncEngineProvider).isSignedIn) {
      setState(() => _notice = 'Sign in from Cloud sync first.');
      return;
    }
    setState(() => _notice = null);
    await ref.read(syncEngineProvider.notifier).syncNow();
    if (!mounted) return;
    setState(() {
      _events = _loadEvents();
      _conflicts = _loadConflicts();
    });
  }

  Future<void> _resolve(int conflictId, {required bool keepMine}) async {
    await ref
        .read(syncEngineProvider.notifier)
        .resolveConflict(conflictId, keepMine: keepMine);
    if (!mounted) return;
    setState(() {
      _events = _loadEvents();
      _conflicts = _loadConflicts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sync = ref.watch(syncEngineProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Sync activity',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: sync.phase == SyncPhase.syncing
                        ? null
                        : _syncNow,
                    icon: const Icon(Icons.sync_rounded, size: 18),
                    label: const Text('Sync now'),
                  ),
                ],
              ),
              const SizedBox(height: Space.xs),
              _Panel(
                title: sync.isSignedIn
                    ? 'Signed in as ${sync.email}'
                    : 'Local only',
                trailing: StatusPill(
                  label: switch (sync.phase) {
                    SyncPhase.signedOut => 'Off',
                    SyncPhase.syncing => 'Syncing',
                    SyncPhase.failed => 'Needs attention',
                    SyncPhase.idle => 'Idle',
                  },
                  dense: true,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sync.lastSyncAt == null
                          ? 'No sync has run on this device yet.'
                          : 'Last sync ${Dates.relative(sync.lastSyncAt!)} · '
                                '${sync.lastPushed} pushed · ${sync.lastPulled} pulled',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (sync.pendingByEntity.isNotEmpty) ...[
                      const SizedBox(height: Space.xs),
                      Wrap(
                        spacing: Space.xxs,
                        runSpacing: Space.xxs,
                        children: [
                          for (final entry in sync.pendingByEntity.entries)
                            Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text(
                                '${entry.key} · ${entry.value} pending',
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (sync.message != null) ...[
                      const SizedBox(height: Space.xs),
                      Text(
                        sync.message!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                    ],
                    if (_notice != null) ...[
                      const SizedBox(height: Space.xs),
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 14,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: Space.xxs),
                          Flexible(
                            child: Text(
                              _notice!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: Space.sm),
              _Panel(
                title: 'Conflicts',
                child: FutureBuilder<List<SyncConflictRow>>(
                  future: _conflicts,
                  builder: (context, snapshot) {
                    final rows = snapshot.data ?? const <SyncConflictRow>[];
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const LinearProgressIndicator(minHeight: 2);
                    }
                    if (rows.isEmpty) {
                      return Text(
                        'No conflicts. When this device and the cloud edit '
                        'the same record, both copies appear here.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final row in rows)
                          Padding(
                            padding: const EdgeInsets.only(bottom: Space.xs),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${row.entity} · ${row.entityId}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      _resolve(row.id, keepMine: true),
                                  child: const Text('Keep mine'),
                                ),
                                FilledButton.tonal(
                                  onPressed: () =>
                                      _resolve(row.id, keepMine: false),
                                  child: const Text('Use cloud'),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: Space.sm),
              _Panel(
                title: 'Recent activity',
                child: FutureBuilder<List<SyncEventRow>>(
                  future: _events,
                  builder: (context, snapshot) {
                    final rows = snapshot.data ?? const <SyncEventRow>[];
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const LinearProgressIndicator(minHeight: 2);
                    }
                    if (rows.isEmpty) {
                      return Text(
                        'Nothing yet. Sync events appear here after the first '
                        'sync.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final row in rows.take(20))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    row.summary,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ),
                                Text(
                                  Dates.relative(row.at),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: Space.xs),
          child,
        ],
      ),
    );
  }
}
