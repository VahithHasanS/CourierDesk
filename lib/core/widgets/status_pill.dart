import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../demo/models.dart';

enum PillTone { neutral, brand, success, warning, danger, info }

/// Status communicates with text + icon + colour. Never colour alone.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.tone = PillTone.neutral,
    this.icon,
    this.dense = false,
  });

  StatusPill.payment(PaymentStatus status, {super.key, this.dense = false})
    : label = status.label,
      tone = switch (status) {
        PaymentStatus.amountPending => PillTone.warning,
        PaymentStatus.unpaid => PillTone.danger,
        PaymentStatus.pending => PillTone.warning,
        PaymentStatus.paid => PillTone.success,
      },
      icon = switch (status) {
        PaymentStatus.amountPending => Icons.edit_note_rounded,
        PaymentStatus.unpaid => Icons.error_outline_rounded,
        PaymentStatus.pending => Icons.schedule_rounded,
        PaymentStatus.paid => Icons.check_circle_outline_rounded,
      };

  StatusPill.shipment(ShipmentStatus status, {super.key, this.dense = false})
    : label = status.label,
      tone = switch (status) {
        ShipmentStatus.booked => PillTone.neutral,
        ShipmentStatus.pickedUp => PillTone.info,
        ShipmentStatus.inTransit => PillTone.info,
        ShipmentStatus.outForDelivery => PillTone.brand,
        ShipmentStatus.delivered => PillTone.success,
        ShipmentStatus.rto => PillTone.warning,
        ShipmentStatus.cancelled => PillTone.danger,
      },
      icon = switch (status) {
        ShipmentStatus.booked => Icons.receipt_long_outlined,
        ShipmentStatus.pickedUp => Icons.inventory_2_outlined,
        ShipmentStatus.inTransit => Icons.local_shipping_outlined,
        ShipmentStatus.outForDelivery => Icons.moving_rounded,
        ShipmentStatus.delivered => Icons.check_circle_outline_rounded,
        ShipmentStatus.rto => Icons.undo_rounded,
        ShipmentStatus.cancelled => Icons.block_rounded,
      };

  final String label;
  final PillTone tone;
  final IconData? icon;
  final bool dense;

  StatusPill.priority(
    ComplaintPriority priority, {
    super.key,
    this.dense = false,
  }) : label = priority.label,
       tone = switch (priority) {
         ComplaintPriority.low => PillTone.info,
         ComplaintPriority.medium => PillTone.warning,
         ComplaintPriority.high => PillTone.danger,
       },
       icon = switch (priority) {
         ComplaintPriority.low => Icons.low_priority_rounded,
         ComplaintPriority.medium => Icons.flag_outlined,
         ComplaintPriority.high => Icons.priority_high_rounded,
       };

  StatusPill.complaint(ComplaintStatus status, {super.key, this.dense = false})
    : label = status.label,
      tone = switch (status) {
        ComplaintStatus.open => PillTone.warning,
        ComplaintStatus.inProgress => PillTone.info,
        ComplaintStatus.resolved => PillTone.success,
      },
      icon = switch (status) {
        ComplaintStatus.open => Icons.report_outlined,
        ComplaintStatus.inProgress => Icons.autorenew_rounded,
        ComplaintStatus.resolved => Icons.check_circle_outline_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final (background, foreground) = switch (tone) {
      PillTone.neutral => (
        theme.colorScheme.surfaceContainerHigh,
        theme.colorScheme.onSurfaceVariant,
      ),
      PillTone.brand => (
        theme.colorScheme.primaryContainer,
        theme.colorScheme.onPrimaryContainer,
      ),
      PillTone.success => (colors.successSurface, colors.success),
      PillTone.warning => (colors.warningSurface, colors.warning),
      PillTone.danger => (colors.dangerSurface, colors.danger),
      PillTone.info => (colors.infoSurface, colors.info),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? Space.xs : Space.sm,
        vertical: dense ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: foreground.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 12 : 14, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style:
                  (dense
                          ? theme.textTheme.labelSmall
                          : theme.textTheme.labelMedium)
                      ?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
            ),
          ),
        ],
      ),
    );
  }
}
