import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/desktop/data_grid/desktop_data_grid.dart';
import '../../../core/widgets/desktop/master_detail_scaffold.dart';
import '../../../core/widgets/status_pill.dart';
import '../../bills/presentation/bill_detail_screen.dart';
import '../bills/bill_detail_pane.dart';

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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final all = ref.watch(billsProvider).where((bill) => bill.isSmall).toList()
      ..sort((a, b) => b.bookingDate.compareTo(a.bookingDate));
    final filtered = _filtered(all);
    final selectedId = ref.watch(selectedBillIdProvider);
    final selected = selectedId == null
        ? null
        : all.where((bill) => bill.id == selectedId).firstOrNull;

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
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            Space.sm,
            Space.md,
            Space.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Shipments',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          '${all.length} small bills · $moving moving · '
                          '${count(ShipmentStatus.delivered)} delivered',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    height: 36,
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      style: theme.textTheme.bodySmall,
                      decoration: InputDecoration(
                        hintText: 'Search AWB, tracking, customer…',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: Space.sm,
                        ),
                        prefixIcon: const Icon(Icons.search_rounded, size: 17),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 32,
                        ),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                iconSize: 15,
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close_rounded),
                              ),
                        suffixIconConstraints: const BoxConstraints(
                          minWidth: 28,
                        ),
                        filled: true,
                        fillColor: context.palette.sunkenSurface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(Radii.sm),
                          borderSide: BorderSide(color: scheme.outlineVariant),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(Radii.sm),
                          borderSide: BorderSide(color: scheme.outlineVariant),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.sm),
              Wrap(
                spacing: Space.xxs,
                runSpacing: Space.xxs,
                children: [
                  _StageChip(
                    label: 'All',
                    count: all.length,
                    selected: _stage == null,
                    onTap: () => setState(() => _stage = null),
                  ),
                  for (final status in ShipmentStatus.values)
                    _StageChip(
                      label: status.label,
                      count: count(status),
                      selected: _stage == status,
                      onTap: () => setState(() => _stage = status),
                    ),
                ],
              ),
            ],
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
        Expanded(
          child: MasterDetailScaffold(
            storageKey: 'shipments-workspace',
            masterMin: 420,
            masterMax: 640,
            masterInitial: 520,
            detailMin: 380,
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
                  sortKey: (bill) => bill.billNo,
                  cell: (context, bill) => Text(bill.billNo),
                ),
                DesktopGridColumn(
                  id: 'date',
                  label: 'Date',
                  width: 110,
                  sortKey: (bill) => bill.bookingDate,
                  cell: (context, bill) => Text(Dates.date(bill.bookingDate)),
                ),
                DesktopGridColumn(
                  id: 'customer',
                  label: 'Customer',
                  width: 150,
                  sortKey: (bill) => bill.toName,
                  cell: (context, bill) => Text(bill.toName),
                ),
                DesktopGridColumn(
                  id: 'route',
                  label: 'Route',
                  width: 160,
                  sortKey: (bill) => bill.toCity,
                  cell: (context, bill) => Text(bill.routeSummary),
                ),
                DesktopGridColumn(
                  id: 'awb',
                  label: 'AWB',
                  width: 130,
                  sortKey: (bill) => bill.awb ?? '',
                  cell: (context, bill) => Text(bill.awb ?? '—'),
                ),
                DesktopGridColumn(
                  id: 'tracking',
                  label: 'Tracking ID',
                  width: 130,
                  sortKey: (bill) => bill.trackingId ?? '',
                  cell: (context, bill) => Text(bill.trackingId ?? '—'),
                ),
                DesktopGridColumn(
                  id: 'status',
                  label: 'Status',
                  width: 140,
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

class _StageChip extends StatelessWidget {
  const _StageChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.7)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(Radii.pill),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: Text(
          '$label · $count',
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
          ),
        ),
      ),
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
