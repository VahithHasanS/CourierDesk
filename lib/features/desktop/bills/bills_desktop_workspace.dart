import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/whatsapp.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/desktop/data_grid/desktop_data_grid.dart';
import '../../../core/widgets/desktop/master_detail_scaffold.dart';
import '../../../core/widgets/status_pill.dart';
import '../../bills/presentation/bill_composer_screen.dart';
import '../../bills/presentation/bill_detail_screen.dart';
import '../../bills/presentation/bills_screen.dart'
    show BookingFilter, BulkFilter;

/// Date window of the bills list (D2.3 will make these savable as views).
enum _DatePreset {
  all('All dates'),
  today('Today'),
  week('Last 7 days'),
  month('This month'),
  custom('Custom…');

  const _DatePreset(this.label);

  final String label;
}

/// Desktop Bills workspace: a virtualised grid with the bill detail beside
/// it. Mobile keeps its own Bills screen; this composition only runs on
/// desktop (the desktop router hosts it).
class BillsDesktopWorkspace extends ConsumerStatefulWidget {
  const BillsDesktopWorkspace({super.key});

  @override
  ConsumerState<BillsDesktopWorkspace> createState() =>
      _BillsDesktopWorkspaceState();
}

class _BillsDesktopWorkspaceState extends ConsumerState<BillsDesktopWorkspace> {
  final _searchController = TextEditingController();
  String _query = '';
  _DatePreset _datePreset = _DatePreset.all;
  DateTimeRange? _customRange;
  String? _source;
  BookingFilter _paymentFilter = BookingFilter.all;
  BulkFilter _bulkFilter = BulkFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _inDateRange(Bill bill) {
    final date = bill.bookingDate;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return switch (_datePreset) {
      _DatePreset.all => true,
      _DatePreset.today => !date.isBefore(today),
      _DatePreset.week => !date.isBefore(
        today.subtract(const Duration(days: 7)),
      ),
      _DatePreset.month => date.year == now.year && date.month == now.month,
      _DatePreset.custom =>
        _customRange == null ||
            (!date.isBefore(_customRange!.start) &&
                !date.isAfter(_customRange!.end.add(const Duration(days: 1)))),
    };
  }

  List<Bill> _filtered(
    List<Bill> bills,
    BillKind kind,
    Map<String, int> doneByBill,
  ) {
    final term = _query.trim().toLowerCase();
    return bills.where((bill) {
      if (bill.kind != kind) return false;
      if (!_inDateRange(bill)) return false;
      if (_source != null && bill.source != _source) return false;
      if (term.isNotEmpty) {
        final haystack = [
          bill.billNo,
          bill.fromName,
          bill.toName,
          bill.toCity,
          bill.fromCity,
          bill.fromPhone,
          bill.toPhone,
          bill.awb ?? '',
          bill.trackingId ?? '',
          bill.source,
        ].join(' ').toLowerCase();
        if (!haystack.contains(term)) return false;
      }
      if (kind == BillKind.bulk) {
        final done = doneByBill[bill.id] ?? 0;
        return switch (_bulkFilter) {
          BulkFilter.all => true,
          BulkFilter.inProgress => done < bill.quantity,
          BulkFilter.completed => done >= bill.quantity,
          BulkFilter.amountPending => !bill.actualKnown,
        };
      }
      return switch (_paymentFilter) {
        BookingFilter.all => true,
        BookingFilter.unpaid => bill.paymentStatus == PaymentStatus.unpaid,
        BookingFilter.pending => bill.paymentStatus == PaymentStatus.pending,
        BookingFilter.paid => bill.paymentStatus == PaymentStatus.paid,
      };
    }).toList();
  }

  Future<void> _print(Bill bill) async {
    try {
      await Printing.layoutPdf(onLayout: (_) => buildBillPdf(ref, bill));
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not open printing.')),
        );
    }
  }

  void _whatsApp(Bill bill) {
    final businessName = ref.read(setupControllerProvider).businessName;
    openWhatsAppFor(
      context,
      bill.toPhone,
      whatsappMessageForBill(bill, businessName: businessName),
    );
  }

  Future<void> _delete(Bill bill) =>
      confirmDeleteBill(context, ref, bill, popOnSuccess: false);

  Future<void> _pickCustomRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _customRange,
    );
    if (range == null) return;
    setState(() {
      _customRange = range;
      _datePreset = _DatePreset.custom;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bills = ref.watch(billsProvider);
    final documents = ref.watch(bulkDocumentsProvider);
    final kind = ref.watch(billKindTabProvider);
    final selectedId = ref.watch(selectedBillIdProvider);

    final doneByBill = <String, int>{};
    for (final document in documents) {
      doneByBill[document.billId] = (doneByBill[document.billId] ?? 0) + 1;
    }

    final filtered = _filtered(bills, kind, doneByBill);
    final amountPending = filtered.where((bill) => !bill.actualKnown).length;
    final priced = filtered.where((bill) => bill.actualKnown);
    final totalAmount = priced.fold<int>(
      0,
      (sum, bill) => sum + bill.actualPaise,
    );
    final totalDue = priced.fold<int>(0, (sum, bill) => sum + bill.duePaise);
    final sources = {for (final bill in bills) bill.source}.toList()..sort();

    final selected = selectedId == null
        ? null
        : bills.where((bill) => bill.id == selectedId).firstOrNull;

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
                          'Bills',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          '${filtered.length} shown · ${Money.format(totalAmount)} booked · '
                          '${Money.format(totalDue)} due'
                          '${amountPending > 0 ? ' · $amountPending amount pending' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  FilledButton.icon(
                    onPressed: () => _newBill(context, kind),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(
                      kind == BillKind.bulk ? 'New bulk bill' : 'New bill',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.sm),
              Wrap(
                spacing: Space.xs,
                runSpacing: Space.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AppSegmented<BillKind>(
                    segments: const [
                      AppSegment(value: BillKind.small, label: 'Small bills'),
                      AppSegment(value: BillKind.bulk, label: 'Bulk bills'),
                    ],
                    selected: kind,
                    onChanged: (value) =>
                        ref.read(billKindTabProvider.notifier).select(value),
                  ),
                  _SearchField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    onClear: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  ),
                  _FilterButton(
                    icon: Icons.calendar_today_outlined,
                    label:
                        _datePreset == _DatePreset.custom &&
                            _customRange != null
                        ? '${Dates.date(_customRange!.start)} – ${Dates.date(_customRange!.end)}'
                        : _datePreset.label,
                    active: _datePreset != _DatePreset.all,
                    onSelected: (value) {
                      if (value == _DatePreset.custom.name) {
                        _pickCustomRange();
                        return;
                      }
                      setState(() {
                        _datePreset = _DatePreset.values.firstWhere(
                          (preset) => preset.name == value,
                        );
                      });
                    },
                    items: [
                      for (final preset in _DatePreset.values)
                        if (preset != _DatePreset.custom)
                          (preset.name, preset.label, null),
                      (_DatePreset.custom.name, 'Custom…', null),
                    ],
                    onClear: _datePreset == _DatePreset.all
                        ? null
                        : () => setState(() => _datePreset = _DatePreset.all),
                  ),
                  _FilterButton(
                    icon: Icons.storefront_outlined,
                    label: _source ?? 'All sources',
                    active: _source != null,
                    onSelected: (value) => setState(() => _source = value),
                    items: [
                      ('__all__', 'All sources', null),
                      for (final source in sources) (source, source, null),
                    ],
                    onClear: _source == null
                        ? null
                        : () => setState(() => _source = null),
                  ),
                  if (kind == BillKind.small)
                    _FilterButton(
                      icon: Icons.payments_outlined,
                      label: _paymentFilter == BookingFilter.all
                          ? 'Any payment'
                          : _paymentFilter.name,
                      active: _paymentFilter != BookingFilter.all,
                      onSelected: (value) => setState(
                        () => _paymentFilter = BookingFilter.values.firstWhere(
                          (filter) => filter.name == value,
                        ),
                      ),
                      items: [
                        for (final filter in BookingFilter.values)
                          (filter.name, _paymentLabel(filter), null),
                      ],
                      onClear: _paymentFilter == BookingFilter.all
                          ? null
                          : () => setState(
                              () => _paymentFilter = BookingFilter.all,
                            ),
                    )
                  else
                    _FilterButton(
                      icon: Icons.payments_outlined,
                      label: _bulkFilter == BulkFilter.all
                          ? 'Any status'
                          : _bulkFilter.name,
                      active: _bulkFilter != BulkFilter.all,
                      onSelected: (value) => setState(
                        () => _bulkFilter = BulkFilter.values.firstWhere(
                          (filter) => filter.name == value,
                        ),
                      ),
                      items: [
                        for (final filter in BulkFilter.values)
                          (filter.name, _bulkLabel(filter), null),
                      ],
                      onClear: _bulkFilter == BulkFilter.all
                          ? null
                          : () => setState(() => _bulkFilter = BulkFilter.all),
                    ),
                ],
              ),
            ],
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
        Expanded(
          child: MasterDetailScaffold(
            storageKey: 'bills-workspace',
            masterMin: 420,
            masterMax: 640,
            masterInitial: 520,
            detailMin: 380,
            master: DesktopDataGrid<Bill>(
              storageKey: 'bills',
              rows: filtered,
              rowKey: (bill) => bill.id,
              selectedKeys: selectedId == null ? const {} : {selectedId},
              onSelectionChanged: (keys) => ref
                  .read(selectedBillIdProvider.notifier)
                  .select(keys.isEmpty ? null : keys.last),
              onRowActivate: (bill) => _openDetail(context, bill),
              actions: [
                DesktopGridAction(
                  id: 'print',
                  label: 'Print',
                  icon: Icons.print_outlined,
                  onRun: (context, bill) => _print(bill),
                ),
                DesktopGridAction(
                  id: 'whatsapp',
                  label: 'WhatsApp',
                  icon: Icons.chat_outlined,
                  available: (bill) =>
                      bill.isSmall && hasWhatsAppNumber(bill.toPhone),
                  onRun: (context, bill) => _whatsApp(bill),
                ),
                DesktopGridAction(
                  id: 'edit',
                  label: 'Edit',
                  icon: Icons.edit_outlined,
                  onRun: (context, bill) => openBillEditor(context, bill),
                ),
                DesktopGridAction(
                  id: 'delete',
                  label: 'Delete',
                  icon: Icons.delete_outline_rounded,
                  destructive: true,
                  onRun: (context, bill) => _delete(bill),
                ),
              ],
              columns: _columns(context, doneByBill, kind),
              emptyTitle: _query.isEmpty && _hasNoFilters
                  ? 'No ${kind == BillKind.bulk ? 'bulk bills' : 'bills'} here yet'
                  : 'No bills match these filters',
              emptyMessage: _query.isEmpty && _hasNoFilters
                  ? 'Book the first parcel and it will appear here with live dues and tracking.'
                  : 'Adjust the search or clear a filter to see more.',
              emptyIcon: Icons.receipt_long_outlined,
              emptyAction: _query.isEmpty && _hasNoFilters
                  ? FilledButton.tonalIcon(
                      onPressed: () => _newBill(context, kind),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('New bill'),
                    )
                  : TextButton(
                      onPressed: () => setState(() {
                        _searchController.clear();
                        _query = '';
                        _datePreset = _DatePreset.all;
                        _source = null;
                        _paymentFilter = BookingFilter.all;
                        _bulkFilter = BulkFilter.all;
                      }),
                      child: const Text('Clear all filters'),
                    ),
            ),
            detail: selected == null
                ? null
                : selected.isBulk
                ? BulkBillDetailView(bill: selected)
                : BillDetailView(bill: selected),
            detailPlaceholder: const BillDetailPlaceholder(),
          ),
        ),
      ],
    );
  }

  bool get _hasNoFilters =>
      _datePreset == _DatePreset.all &&
      _source == null &&
      _paymentFilter == BookingFilter.all &&
      _bulkFilter == BulkFilter.all;

  void _newBill(BuildContext context, BillKind kind) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => BillComposerScreen(kind: kind),
      ),
    );
  }

  void _openDetail(BuildContext context, Bill bill) {
    ref.read(selectedBillIdProvider.notifier).select(bill.id);
  }

  String _paymentLabel(BookingFilter filter) => switch (filter) {
    BookingFilter.all => 'Any payment',
    BookingFilter.unpaid => 'Unpaid',
    BookingFilter.pending => 'Partly paid',
    BookingFilter.paid => 'Paid',
  };

  String _bulkLabel(BulkFilter filter) => switch (filter) {
    BulkFilter.all => 'Any status',
    BulkFilter.inProgress => 'In progress',
    BulkFilter.completed => 'Completed',
    BulkFilter.amountPending => 'Amount pending',
  };

  List<DesktopGridColumn<Bill>> _columns(
    BuildContext context,
    Map<String, int> doneByBill,
    BillKind kind,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    DesktopGridColumn<Bill> text(
      String id,
      String label,
      String? Function(Bill) value, {
      double width = 130,
      bool numeric = false,
      Comparable<Object?> Function(Bill)? sortKey,
    }) {
      return DesktopGridColumn(
        id: id,
        label: label,
        width: width,
        numeric: numeric,
        sortKey: sortKey ?? (bill) => value(bill) ?? '',
        cell: (context, bill) {
          final text = value(bill);
          if (text == null || text.isEmpty) {
            return Text('—', style: muted);
          }
          return Text(text);
        },
      );
    }

    return [
      text('billNo', 'Bill no', (bill) => bill.billNo, width: 130),
      DesktopGridColumn(
        id: 'date',
        label: 'Date',
        width: 110,
        sortKey: (bill) => bill.bookingDate,
        cell: (context, bill) => Text(Dates.date(bill.bookingDate)),
      ),
      text('customer', 'Customer', (bill) => bill.toName, width: 160),
      text('route', 'Route', (bill) => bill.routeSummary, width: 170),
      text('account', 'Account', (bill) => bill.account, width: 90),
      if (kind == BillKind.bulk)
        DesktopGridColumn(
          id: 'documents',
          label: 'Documents',
          width: 120,
          sortKey: (bill) => doneByBill[bill.id] ?? 0,
          cell: (context, bill) {
            final done = doneByBill[bill.id] ?? 0;
            final total = bill.quantity;
            return Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : done / total,
                      minHeight: 4,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text('$done/$total'),
              ],
            );
          },
        ),
      DesktopGridColumn(
        id: 'amount',
        label: 'Amount',
        width: 110,
        numeric: true,
        sortKey: (bill) => bill.actualPaise,
        cell: (context, bill) => bill.actualKnown
            ? Text(Money.format(bill.actualPaise))
            : Text('Pending', style: muted?.copyWith(color: scheme.tertiary)),
      ),
      DesktopGridColumn(
        id: 'paid',
        label: 'Paid',
        width: 100,
        numeric: true,
        sortKey: (bill) => bill.paidPaise,
        cell: (context, bill) => Text(Money.format(bill.paidPaise)),
      ),
      DesktopGridColumn(
        id: 'due',
        label: 'Due',
        width: 100,
        numeric: true,
        sortKey: (bill) => bill.duePaise,
        cell: (context, bill) => Text(
          Money.format(bill.duePaise),
          style: TextStyle(
            color: bill.duePaise > 0 ? scheme.error : scheme.onSurface,
          ),
        ),
      ),
      DesktopGridColumn(
        id: 'status',
        label: 'Status',
        width: 120,
        sortKey: (bill) => bill.paymentStatus.index,
        cell: (context, bill) =>
            StatusPill.payment(bill.paymentStatus, dense: true),
      ),
      text('tracking', 'Tracking ID', (bill) => bill.trackingId, width: 130),
      text('awb', 'AWB', (bill) => bill.awb, width: 120),
      text('source', 'Source', (bill) => bill.source, width: 100),
    ];
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 240,
      height: 36,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: Theme.of(context).textTheme.bodySmall,
        decoration: InputDecoration(
          hintText: 'Search bills, people, AWB…',
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: Space.sm),
          prefixIcon: const Icon(Icons.search_rounded, size: 17),
          prefixIconConstraints: const BoxConstraints(minWidth: 32),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  iconSize: 15,
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded),
                ),
          suffixIconConstraints: const BoxConstraints(minWidth: 28),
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
    );
  }
}

/// Compact filter button that opens a menu; an active filter can be cleared
/// from its trailing ×.
class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onSelected,
    required this.items,
    this.onClear,
  });

  final IconData icon;
  final String label;
  final bool active;
  final ValueChanged<String> onSelected;
  final List<(String, String, IconData?)> items;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return PopupMenuButton<String>(
      tooltip: label,
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final (value, text, itemIcon) in items)
          PopupMenuItem(
            value: value,
            child: Row(
              children: [
                if (itemIcon != null) ...[
                  Icon(itemIcon, size: 16),
                  const SizedBox(width: Space.xs),
                ],
                Text(text),
              ],
            ),
          ),
      ],
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        decoration: BoxDecoration(
          color: active
              ? scheme.primaryContainer.withValues(alpha: 0.6)
              : context.palette.sunkenSurface,
          borderRadius: BorderRadius.circular(Radii.sm),
          border: Border.all(
            color: active ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: scheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurface,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            if (active && onClear != null)
              InkWell(
                onTap: onClear,
                child: const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(Icons.close_rounded, size: 14),
                ),
              )
            else
              const Icon(Icons.arrow_drop_down_rounded, size: 16),
          ],
        ),
      ),
    );
  }
}
