import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';

/// Bar shown above the Bills grid when more than one bill is selected.
///
/// Only batch-safe actions live here: no money edits ever (payments belong to
/// the ledger and one bill at a time), and every destructive action asks
/// first. Actions that cannot run explain why through their tooltip.
class BillsBatchBar extends StatelessWidget {
  const BillsBatchBar({
    super.key,
    required this.count,
    required this.whatsappEligible,
    required this.onPrint,
    required this.onExport,
    required this.onWhatsApp,
    required this.onSms,
    required this.onCopyIds,
    required this.onDelete,
    required this.onClear,
  });

  final int count;

  /// Selected bills that can receive a WhatsApp message (small, usable
  /// number).
  final int whatsappEligible;

  final VoidCallback onPrint;
  final VoidCallback onExport;
  final VoidCallback onWhatsApp;
  final VoidCallback onSms;
  final VoidCallback onCopyIds;
  final VoidCallback onDelete;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(Space.sm, 0, Space.sm, Space.xs),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.xs,
      ),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, size: 16, color: scheme.primary),
          const SizedBox(width: 6),
          Text(
            '$count selected',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _BatchAction(
                    icon: Icons.print_outlined,
                    label: 'Print',
                    onPressed: onPrint,
                  ),
                  _BatchAction(
                    icon: Icons.table_view_outlined,
                    label: 'Export CSV',
                    onPressed: onExport,
                  ),
                  _BatchAction(
                    icon: Icons.chat_outlined,
                    label: whatsappEligible > 0
                        ? 'WhatsApp ($whatsappEligible)'
                        : 'WhatsApp',
                    onPressed: whatsappEligible > 0 ? onWhatsApp : null,
                    disabledReason: 'Only small bills with a usable mobile number can be messaged.',
                  ),
                  _BatchAction(
                    icon: Icons.sms_outlined,
                    label: whatsappEligible > 0
                        ? 'SMS ($whatsappEligible)'
                        : 'SMS',
                    onPressed: whatsappEligible > 0 ? onSms : null,
                    disabledReason: 'Only small bills with a usable mobile number can be messaged.',
                  ),
                  _BatchAction(
                    icon: Icons.tag_rounded,
                    label: 'Copy IDs',
                    onPressed: onCopyIds,
                  ),
                ],
              ),
            ),
          ),
          TextButton(onPressed: onClear, child: const Text('Clear')),
          const SizedBox(width: Space.xxs),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
              visualDensity: VisualDensity.compact,
            ),
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded, size: 16),
            label: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _BatchAction extends StatelessWidget {
  const _BatchAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.disabledReason,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final String? disabledReason;

  @override
  Widget build(BuildContext context) {
    final button = TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
      icon: Icon(icon, size: 16),
      label: Text(label),
    );
    if (onPressed != null || disabledReason == null) return button;
    return Tooltip(message: disabledReason!, child: button);
  }
}
