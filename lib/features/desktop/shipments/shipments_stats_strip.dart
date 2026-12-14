import 'package:flutter/material.dart';

import '../../../core/demo/models.dart';
import '../../../core/widgets/desktop/desktop_stats_strip.dart';

/// Shipment movement totals behind the desktop Shipments strip.
///
/// Scope is every small bill (the same scope as the stage chips): search
/// and the active stage filter narrow the grid only, never these figures.
/// "Moving" follows the workspace's existing definition — not terminal and
/// not RTO (booked, picked up, in transit, out for delivery). Ages are
/// whole days since booking; a moving bill older than 7 days is "stuck".
class ShipmentsStats {
  const ShipmentsStats({
    required this.moving,
    required this.outForDelivery,
    required this.delivered,
    required this.oldestWaitingDays,
    required this.stuck,
    required this.stageCounts,
  });

  factory ShipmentsStats.fromBills(List<Bill> bills, {DateTime? asOf}) {
    final now = asOf ?? DateTime.now();
    var moving = 0;
    var outForDelivery = 0;
    var delivered = 0;
    var oldest = 0;
    var stuck = 0;
    final counts = <ShipmentStatus, int>{
      for (final status in ShipmentStatus.values) status: 0,
    };
    for (final bill in bills) {
      counts[bill.trackingStatus] = counts[bill.trackingStatus]! + 1;
      if (bill.trackingStatus == ShipmentStatus.outForDelivery) {
        outForDelivery++;
      }
      if (bill.trackingStatus == ShipmentStatus.delivered) delivered++;
      final isMoving =
          !bill.trackingStatus.isTerminal &&
          bill.trackingStatus != ShipmentStatus.rto;
      if (isMoving) {
        moving++;
        final age = now.difference(bill.bookingDate).inDays;
        if (age > oldest) oldest = age;
        if (age > 7) stuck++;
      }
    }
    return ShipmentsStats(
      moving: moving,
      outForDelivery: outForDelivery,
      delivered: delivered,
      oldestWaitingDays: oldest,
      stuck: stuck,
      stageCounts: counts,
    );
  }

  final int moving;
  final int outForDelivery;
  final int delivered;

  /// Age in days of the oldest still-moving shipment (0 when none move).
  final int oldestWaitingDays;

  /// Moving shipments booked more than 7 days ago.
  final int stuck;

  /// Bills per stage, all stages present (zeroes included).
  final Map<ShipmentStatus, int> stageCounts;

  String get semanticsSummary =>
      '$moving moving, $outForDelivery out for delivery, '
      '$delivered delivered, oldest waiting $oldestWaitingDays days, '
      '$stuck stuck over 7 days';
}

/// One divided row of shipment-movement figures above the tracking grid.
class ShipmentsStatsStrip extends StatelessWidget {
  const ShipmentsStatsStrip({super.key, required this.stats});

  final ShipmentsStats stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DesktopStatsStrip(
      semanticsLabel: 'Shipments: ${stats.semanticsSummary}',
      cells: [
        DesktopStatCellData(label: 'Moving', value: '${stats.moving}'),
        DesktopStatCellData(
          label: 'Out for delivery',
          value: '${stats.outForDelivery}',
        ),
        DesktopStatCellData(label: 'Delivered', value: '${stats.delivered}'),
        DesktopStatCellData(
          label: 'Oldest waiting',
          value: '${stats.oldestWaitingDays} d',
          valueColor: stats.oldestWaitingDays > 7 ? scheme.error : null,
        ),
        DesktopStatCellData(
          label: 'Stuck 7d+',
          value: '${stats.stuck}',
          valueColor: stats.stuck > 0 ? scheme.error : null,
        ),
      ],
    );
  }
}
