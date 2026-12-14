import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/desktop/data_grid/desktop_data_grid.dart';
import '../../../core/widgets/desktop/desktop_breakdown_panel.dart';
import '../../../core/widgets/desktop/desktop_search_field.dart';
import '../../../core/widgets/desktop/desktop_filter_chip.dart';
import '../../../core/widgets/desktop/desktop_workspace_header.dart';
import '../../../core/widgets/desktop/master_detail_scaffold.dart';
import '../../../core/widgets/status_pill.dart';
import '../../bills/presentation/bill_detail_screen.dart';
import '../bills/bill_detail_pane.dart';
import 'shipments_stats_strip.dart';

/// Desktop Shipments workspace: stage filters over every small bill, the
/// tracking grid and the shipment detail beside it.
///
/// Bulk documents have their own flow inside the bulk bill, so they are not
/// listed here (same scope as mobile).
class ShipmentsDesktopWorkspace extends ConsumerStatefulWidget {
  const ShipmentsDesktopWorkspace({super.key});

  @override
  ConsumerState<ShipmentsDesktopWorkspace> createState() =>
      _ShipmentsDesktopWorkspaceState();
}

class _ShipmentsDesktopWorkspaceState
    extends ConsumerState<ShipmentsDesktopWorkspace> {
  final _searchController = TextEditingController();
  String _query = '';
  ShipmentStatus? _stage;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Bill> _filtered(List<Bill> bills) {
    final term = _query.trim().toLowerCase();
    return bills.where((bill) {
      if (_stage != null && bill.trackingStatus != _stage) return false;
      if (term.isEmpty) return true;
      return [
        bill.billNo,
        bill.toName,
        bill.toCity,
        bill.awb ?? '',
        bill.trackingId ?? '',
        bill.toPhone,
      ].join(' ').toLowerCase().contains(term);
    }).toList();
  }

  bool _isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 1000;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(billsProvider).where((bill) => bill.isSmall).toList()
      ..sort((a, b) => b.bookingDate.compareTo(a.bookingDate));
    final filtered = _filtered(all);
    final selectedId = ref.watch(selectedBillIdProvider);
    final selected = selectedId == null
        ? null
        : all.where((bill) => bill.id == selectedId).firstOrNull;

    final stats = ShipmentsStats.fromBills(all);
    final stageEntries = [
      for (final status in ShipmentStatus.values)
        if (stats.stageCounts[status]! > 0)
          DesktopBreakdownEntry(
            label: status.label,
            amountPaise: stats.stageCounts[status]!,
          ),
    ];

    int count(ShipmentStatus status) =>
        all.where((bill) => bill.trackingStatus == status).length;
    final moving = all
        .where(
          (bill) =>
              !bill.trackingStatus.isTerminal &&
              bill.trackingStatus != ShipmentStatus.rto,
        )
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesktopWorkspaceHeader(
          title: 'Shipments',
          subtitle:
              '${all.length} small bills · $moving moving · '
              '${count(ShipmentStatus.delivered)} delivered',
          actions: [
            DesktopSearchField(
              controller: _searchController,
              hintText: 'Search AWB, tracking, customer…',
              onChanged: (value) => setState(() => _query = value),
              onClear: () {
                _searchController.clear();
                setState(() => _query = '');
              },
            ),
          ],
          toolbar: Wrap(
            spacing: Space.xxs,
            runSpacing: Space.xxs,
            children: [
              DesktopFilterChip(
                label: 'All · ${all.length}',
                selected: _stage == null,
                onTap: () => setState(() => _stage = null),
              ),
              for (final status in ShipmentStatus.values)
                DesktopFilterChip(
                  label: '${status.label} · ${count(status)}',
                  selected: _stage == status,
                  onTap: () => setState(() => _stage = status),
                ),
            ],
          ),
        ),
        ShipmentsStatsStrip(stats: stats),
        // The funnel panel yields on short windows / large text so the
        // tracking grid always keeps a usable share of the height; the
        // strip above still carries the headline movement figures.
        if (stageEntries.isNotEmpty &&
            MediaQuery.sizeOf(context).height >= 760 &&
            MediaQuery.textScalerOf(context).scale(1) <= 1.5)
          DesktopBreakdownPanel(
            title: 'By stage',
            entries: stageEntries,
            amountLabel: (count) => '$count',
          ),
        Expanded(
          child: MasterDetailScaffold(
            storageKey: 'shipments-workspace',
            masterMin: 560,
            masterMax: 1100,
            masterInitial: 1000,
            detailMin: 310,
            master: DesktopDataGrid<Bill>(
              storageKey: 'shipments',
              rows: filtered,
              rowKey: (bill) => bill.id,
              selectedKeys: selectedId == null ? const {} : {selectedId},
              onSelectionChanged: (keys) {
                final id = keys.isEmpty ? null : keys.last;
                ref.read(selectedBillIdProvider.notifier).select(id);
                if (id != null && _isCompact(context)) {
                  context.push('/bills/$id');
                }
              },
              actions: [
                DesktopGridAction(
                  id: 'update',
                  label: 'Update status',
                  icon: Icons.local_shipping_outlined,
                  onRun: (context, bill) =>
                      showTrackingSheet(context, ref, bill),
                ),
                DesktopGridAction(
                  id: 'edit',
                  label: 'Edit',
                  icon: Icons.edit_outlined,
                  onRun: (context, bill) => openBillEditor(context, bill),
                ),
              ],
              columns: [
                DesktopGridColumn(
                  id: 'billNo',
                  label: 'Bill no',
                  width: 130,
                  minWidth: 126,
                  sortKey: (bill) => bill.billNo,
                  cell: (context, bill) => Text(bill.billNo),
                ),
                DesktopGridColumn(
                  id: 'date',
                  label: 'Date',
                  width: 110,
                  minWidth: 96,
                  sortKey: (bill) => bill.bookingDate,
                  cell: (context, bill) => Text(Dates.date(bill.bookingDate)),
                ),
                DesktopGridColumn(
                  id: 'age',
                  label: 'Age',
                  width: 76,
                  minWidth: 60,
                  numeric: true,
                  sortKey: (bill) =>
                      DateTime.now().difference(bill.bookingDate).inDays,
                  cell: (context, bill) {
                    final days = DateTime.now()
                        .difference(bill.bookingDate)
                        .inDays;
                    final moving =
                        !bill.trackingStatus.isTerminal &&
                        bill.trackingStatus != ShipmentStatus.rto;
                    return Text(
                      '$days d',
                      style: TextStyle(
                        color: moving && days > 7
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    );
                  },
                ),
                DesktopGridColumn(
                  id: 'customer',
                  label: 'Customer',
                  width: 150,
                  minWidth: 114,
                  sortKey: (bill) => bill.toName,
                  cell: (context, bill) =>
                      Text(bill.toName.isEmpty ? '—' : bill.toName),
                ),
                DesktopGridColumn(
                  id: 'route',
                  label: 'Route',
                  width: 160,
                  minWidth: 160,
                  sortKey: (bill) => bill.toCity,
                  cell: (context, bill) => Text(bill.routeSummary),
                ),
                DesktopGridColumn(
                  id: 'awb',
                  label: 'AWB',
                  width: 130,
                  minWidth: 124,
                  sortKey: (bill) => bill.awb ?? '',
                  cell: (context, bill) => Text(bill.awb ?? '—'),
                ),
                DesktopGridColumn(
                  id: 'tracking',
                  label: 'Tracking',
                  minWidth: 100,
                  width: 130,
                  sortKey: (bill) => bill.trackingId ?? '',
                  cell: (context, bill) => Text(bill.trackingId ?? '—'),
                ),
                DesktopGridColumn(
                  id: 'status',
                  label: 'Status',
                  width: 140,
                  minWidth: 104,
                  sortKey: (bill) => bill.trackingStatus.index,
                  cell: (context, bill) =>
                      StatusPill.shipment(bill.trackingStatus, dense: true),
                ),
              ],
              emptyTitle: _query.isEmpty && _stage == null
                  ? 'No shipments yet'
                  : 'No shipments match these filters',
              emptyMessage: _query.isEmpty && _stage == null
                  ? 'Book a parcel and it will appear here with its tracking stages.'
                  : 'Adjust the search or pick another stage.',
              emptyIcon: Icons.local_shipping_outlined,
              emptyAction: _query.isEmpty && _stage == null
                  ? null
                  : TextButton(
                      onPressed: () => setState(() {
                        _searchController.clear();
                        _query = '';
                        _stage = null;
                      }),
                      child: const Text('Clear filters'),
                    ),
            ),
            detail: selected == null ? null : BillDetailPane(bill: selected),
            detailPlaceholder: const _SelectShipment(),
          ),
        ),
      ],
    );
  }
}

class _SelectShipment extends StatelessWidget {
  const _SelectShipment();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_shipping_outlined,
            size: 32,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: Space.sm),
          Text('Select a shipment', style: theme.textTheme.titleSmall),
          Text(
            'Pick a bill to see its tracking timeline and update its stage.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
