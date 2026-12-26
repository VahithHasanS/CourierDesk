import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/desktop_theme.dart';
import '../../demo/models.dart';

/// Horizontal tracking-stage stepper for the desktop bill detail pane
/// (UI upgrade 2026-12-26, from the owner-approved concept images).
///
/// Display-only: it renders [ShipmentStatus] progress for small bills and
/// never writes tracking state. RTO/Cancelled are shown as a terminal
/// label instead of a false forward stage. Labels scale down inside
/// their column so nothing clips at 900 px or text scale 2.0.
class DesktopTrackingStepper extends StatelessWidget {
  const DesktopTrackingStepper({super.key, required this.status});

  final ShipmentStatus status;

  static const _stages = <ShipmentStatus>[
    ShipmentStatus.booked,
    ShipmentStatus.pickedUp,
    ShipmentStatus.inTransit,
    ShipmentStatus.outForDelivery,
    ShipmentStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final desktop = DesktopTheme.of(context);
    final terminal =
        status == ShipmentStatus.rto || status == ShipmentStatus.cancelled;
    final currentIndex = terminal
        ? _stages.length - 1
        : _stages.indexOf(status);
    final danger = context.palette.danger;

    return Semantics(
      container: true,
      label: 'Tracking status: ${status.label}',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.sm,
          ),
          decoration: BoxDecoration(
            color: desktop.panelSurface,
            borderRadius: BorderRadius.circular(Radii.md),
            border: Border.all(color: desktop.panelBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  for (var i = 0; i < _stages.length; i++) ...[
                    if (i > 0)
                      Expanded(
                        flex: 1,
                        child: Container(
                          height: 2,
                          margin: const EdgeInsets.only(bottom: 22),
                          color: (!terminal && i <= currentIndex)
                              ? scheme.primary
                              : desktop.panelBorder,
                        ),
                      ),
                    Expanded(
                      flex: 2,
                      child: _StageDot(
                        label: _stages[i].label,
                        done: !terminal && i < currentIndex,
                        current: !terminal && i == currentIndex,
                        color: scheme.primary,
                        muted: desktop.railMuted,
                        onMuted: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
              if (terminal) ...[
                const SizedBox(height: Space.xs),
                Text(
                  status == ShipmentStatus.rto
                      ? 'Returned to origin (RTO)'
                      : 'Booking cancelled',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StageDot extends StatelessWidget {
  const _StageDot({
    required this.label,
    required this.done,
    required this.current,
    required this.color,
    required this.muted,
    required this.onMuted,
  });

  final String label;
  final bool done;
  final bool current;
  final Color color;
  final Color muted;
  final Color onMuted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = done || current;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? color : Colors.transparent,
            border: Border.all(
              color: active ? color : onMuted.withValues(alpha: 0.5),
              width: current ? 2 : 1.5,
            ),
          ),
          child: Icon(
            done ? Icons.check_rounded : Icons.circle,
            size: done ? 13 : 7,
            color: active ? Colors.white : onMuted.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: theme.textTheme.labelSmall?.copyWith(
              color: active ? theme.colorScheme.onSurface : onMuted,
              fontWeight: current ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
