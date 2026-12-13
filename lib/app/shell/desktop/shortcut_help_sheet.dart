import 'package:flutter/material.dart';

import '../../theme/app_tokens.dart';
import 'shortcuts.dart';

/// Shows the keyboard help (`Ctrl+/`).
Future<void> showShortcutHelp(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (context) => const ShortcutHelpSheet(),
  );
}

/// Every registered shortcut, grouped. Generated from [kDesktopShortcuts], so
/// it can never drift from what the shell actually binds.
class ShortcutHelpSheet extends StatelessWidget {
  const ShortcutHelpSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final grouped = <ShortcutGroup, List<DesktopShortcut>>{};
    for (final shortcut in kDesktopShortcuts) {
      grouped.putIfAbsent(shortcut.group, () => []).add(shortcut);
    }

    return Dialog(
      insetPadding: const EdgeInsets.all(Space.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.lg,
            Space.md,
            Space.md,
            Space.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Keyboard shortcuts',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: Space.xs),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final entry in grouped.entries) ...[
                      Padding(
                        padding: const EdgeInsets.only(
                          top: Space.sm,
                          bottom: Space.xxs,
                        ),
                        child: Text(
                          entry.key.label.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      for (final shortcut in entry.value)
                        _ShortcutRow(shortcut: shortcut),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: Space.xs),
              Text(
                'Shortcuts are ignored while typing, except search (Ctrl K) '
                'and this help (Ctrl /).',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShortcutRow extends StatelessWidget {
  const _ShortcutRow({required this.shortcut});

  final DesktopShortcut shortcut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(shortcut.label, style: theme.textTheme.bodyMedium),
                if (shortcut.description != null)
                  Text(
                    shortcut.description!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: Space.sm),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final activator in shortcut.activators)
                _KeyChip(label: describeActivator(activator)),
            ],
          ),
        ],
      ),
    );
  }
}

class _KeyChip extends StatelessWidget {
  const _KeyChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
