import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_tokens.dart';
import '../sync/sync_engine.dart';
import '../utils/date_formatters.dart';
import '../utils/haptics.dart';

/// Compact sync status chip (Bills/Customers). Intrinsic width, one short
/// line: icon + state word. Invisible while signed out so the offline UI
/// stays clean. Tap: conflicts → Cloud sync to resolve; otherwise sync now.
class SyncStatusStrip extends ConsumerWidget {
  const SyncStatusStrip({super.key, required this.horizontal});

  final double horizontal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final state = ref.watch(syncEngineProvider);
    if (!state.isSignedIn) return const SizedBox.shrink();

    final (IconData icon, String text, Color tint) = switch (state.phase) {
      SyncPhase.syncing => (
        Icons.cloud_sync_rounded,
        'Syncing…',
        theme.colorScheme.primary,
      ),
      SyncPhase.failed => (
        Icons.cloud_off_rounded,
        'Sync failed',
        colors.warning,
      ),
      SyncPhase.idle when state.conflicts > 0 => (
        Icons.warning_amber_rounded,
        '${state.conflicts} conflict${state.conflicts == 1 ? '' : 's'}',
        colors.warning,
      ),
      SyncPhase.idle when state.pendingOps > 0 => (
        Icons.cloud_upload_outlined,
        '${state.pendingOps} to upload',
        theme.colorScheme.primary,
      ),
      SyncPhase.idle => (
        Icons.cloud_done_rounded,
        state.lastSyncAt == null
            ? 'Cloud on'
            : 'Synced · ${Dates.relative(state.lastSyncAt!)}',
        colors.success,
      ),
      SyncPhase.signedOut => (
        Icons.cloud_off_outlined,
        'Cloud off',
        theme.colorScheme.onSurfaceVariant,
      ),
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(horizontal, Space.xs, 0, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Material(
          color: tint.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(Radii.pill),
          child: InkWell(
            borderRadius: BorderRadius.circular(Radii.pill),
            onTap: () {
              Haptics.tap();
              if (state.conflicts > 0) {
                context.push('/more/cloud-sync');
              } else {
                ref.read(syncEngineProvider.notifier).syncNow();
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, animation) =>
                    FadeTransition(opacity: animation, child: child),
                child: Row(
                  key: ValueKey(text),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 14, color: tint),
                    const SizedBox(width: 5),
                    Text(
                      text,
                      maxLines: 1,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: tint,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
