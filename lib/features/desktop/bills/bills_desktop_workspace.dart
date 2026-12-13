import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/documents/bill_pdf.dart';
import '../../../core/platform/platform_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/whatsapp.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/desktop/data_grid/desktop_data_grid.dart';
import '../../../core/widgets/desktop/master_detail_scaffold.dart';
import '../../../core/widgets/status_pill.dart';
import '../../bills/presentation/bill_detail_screen.dart';
import '../../bills/presentation/bills_screen.dart'
    show BookingFilter, BulkFilter;
import 'bill_composer_sheet.dart';
import 'bill_detail_pane.dart';
import 'bills_batch_bar.dart';
import 'bills_saved_views.dart';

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
  BillsDatePreset _datePreset = BillsDatePreset.all;
  DateTimeRange? _customRange;
  String? _source;
  BookingFilter _paymentFilter = BookingFilter.all;
  BulkFilter _bulkFilter = BulkFilter.all;

  /// Bumped when a saved view replaces the grid layout (the grid reads its
  /// preferences on mount).
  int _gridEpoch = 0;

  /// Multi-selection for the batch bar; [_focusedId] is the bill shown in the
  /// detail pane (the last one added to the selection).
  Set<String> _selected = {};
  String? _focusedId;

  /// Lowercase search text per bill, rebuilt only when the bill list changes.
  /// Building it per keystroke over 10 000 bills cost ~380 ms; cached it is a
  /// map lookup.
  List<Bill>? _haystackSource;
  Map<String, String> _haystacks = const {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
      _datePreset = BillsDatePreset.custom;
    });
  }

  Map<String, String> _haystacksFor(List<Bill> bills) {
    if (!identical(_haystackSource, bills)) {
      _haystackSource = bills;
      _haystacks = {
        for (final bill in bills)
          bill.id: [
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
          ].join(' ').toLowerCase(),
      };
    }
    return _haystacks;
  }

  List<Bill> _filtered(
    List<Bill> bills,
    BillKind kind,
    Map<String, int> doneByBill,
  ) => filterDesktopBills(
    bills,
    kind: kind,
    haystacks: _haystacksFor(bills),
    query: _query,
    datePreset: _datePreset,
    range: _customRange,
    source: _source,
    paymentFilter: _paymentFilter,
    bulkFilter: _bulkFilter,
    doneByBill: doneByBill,
  );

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
                  _ViewsButton(
                    views: ref.watch(billsSavedViewsProvider),
                    onApply: _applyView,
                    onSave: _saveCurrentView,
                    onManage: _manageViews,
                  ),
                  const SizedBox(width: Space.xs),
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
                        _datePreset == BillsDatePreset.custom &&
                            _customRange != null
                        ? '${Dates.date(_customRange!.start)} – ${Dates.date(_customRange!.end)}'
                        : _datePreset.label,
                    active: _datePreset != BillsDatePreset.all,
                    onSelected: (value) {
                      if (value == BillsDatePreset.custom.name) {
                        _pickCustomRange();
                        return;
                      }
                      setState(() {
                        _datePreset = BillsDatePreset.values.firstWhere(
                          (preset) => preset.name == value,
                        );
                      });
                    },
                    items: [
                      for (final preset in BillsDatePreset.values)
                        if (preset != BillsDatePreset.custom)
                          (preset.name, preset.label, null),
                      (BillsDatePreset.custom.name, 'Custom…', null),
                    ],
                    onClear: _datePreset == BillsDatePreset.all
                        ? null
                        : () =>
                              setState(() => _datePreset = BillsDatePreset.all),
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
        if (_selected.length > 1)
          BillsBatchBar(
            count: _selected.length,
            whatsappEligible: _selectedBills(bills).where(_canWhatsApp).length,
            onPrint: () => _batchPrint(bills),
            onExport: () => _batchExport(bills),
            onWhatsApp: () => _batchWhatsApp(bills),
            onCopyIds: () => _batchCopyIds(bills),
            onDelete: () => _batchDelete(bills),
            onClear: _clearSelection,
          ),
        Expanded(
          child: MasterDetailScaffold(
            storageKey: 'bills-workspace',
            masterMin: 420,
            masterMax: 640,
            masterInitial: 520,
            detailMin: 380,
            master: DesktopDataGrid<Bill>(
              key: ValueKey('bills-grid-$_gridEpoch'),
              storageKey: 'bills',
              rows: filtered,
              rowKey: (bill) => bill.id,
              selectedKeys: _selected,
              onSelectionChanged: (keys) {
                setState(() {
                  _selected = keys;
                  _focusedId = keys.isEmpty ? null : keys.last;
                });
                ref.read(selectedBillIdProvider.notifier).select(_focusedId);
              },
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
                  onRun: (context, bill) =>
                      showBillComposerSheet(context, bill: bill),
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
                        _datePreset = BillsDatePreset.all;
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
                : BillDetailPane(bill: selected),
            detailPlaceholder: const BillDetailPlaceholder(),
          ),
        ),
      ],
    );
  }

  /// Current filters as a (not yet named) saved view.
  BillsSavedView _currentView(String id, String name) => BillsSavedView(
    id: id,
    name: name,
    query: _query,
    datePreset: _datePreset,
    rangeStart: _customRange?.start,
    rangeEnd: _customRange?.end,
    source: _source,
    paymentFilter: _paymentFilter,
    bulkFilter: _bulkFilter,
    kind: ref.read(billKindTabProvider),
    gridLayout: ref.read(uiPreferencesProvider).gridLayout('bills'),
  );

  void _applyView(BillsSavedView view) {
    setState(() {
      _query = view.query;
      _searchController.text = view.query;
      _datePreset = view.datePreset;
      _customRange = view.range;
      _source = view.source;
      _paymentFilter = view.paymentFilter;
      _bulkFilter = view.bulkFilter;
      _gridEpoch++;
    });
    ref.read(billKindTabProvider.notifier).select(view.kind);
    final layout = view.gridLayout;
    if (layout != null) {
      ref.read(uiPreferencesProvider).setGridLayout('bills', layout);
    }
  }

  Future<void> _saveCurrentView() async {
    var name = 'View ${ref.read(billsSavedViewsProvider).length + 1}';
    final saved = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save current view'),
        content: TextFormField(
          initialValue: name,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'e.g. Unpaid this month',
          ),
          onChanged: (value) => name = value,
          onFieldSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(name.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == null || saved.isEmpty) return;
    await ref
        .read(billsSavedViewsProvider.notifier)
        .save(_currentView(BillsSavedViewsController.newId(), saved));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Saved “$saved”.')));
  }

  Future<void> _manageViews() async {
    final notifier = ref.read(billsSavedViewsProvider.notifier);
    await showDialog<void>(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final views = ref.watch(billsSavedViewsProvider);
          return AlertDialog(
            title: const Text('Saved views'),
            content: SizedBox(
              width: 420,
              child: views.isEmpty
                  ? const Text(
                      'No saved views yet. Set your filters and save the view '
                      'from the Bills toolbar.',
                    )
                  : ListView(
                      shrinkWrap: true,
                      children: [
                        for (final view in views)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(view.name),
                            subtitle: Text(
                              [
                                view.kind == BillKind.bulk
                                    ? 'Bulk bills'
                                    : 'Small bills',
                                view.datePreset.label,
                                if (view.source != null) view.source!,
                              ].join(' · '),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Rename',
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                  ),
                                  onPressed: () => _renameView(view),
                                ),
                                IconButton(
                                  tooltip: 'Delete',
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () => notifier.delete(view.id),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _renameView(BillsSavedView view) async {
    var name = view.name;
    final renamed = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename view'),
        content: TextFormField(
          initialValue: name,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
          onChanged: (value) => name = value,
          onFieldSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(name.trim()),
            child: const Text('Rename'),
          ),
        ],
      ),
    );
    if (renamed == null || renamed.isEmpty) return;
    await ref.read(billsSavedViewsProvider.notifier).rename(view.id, renamed);
  }

  bool get _hasNoFilters =>
      _datePreset == BillsDatePreset.all &&
      _source == null &&
      _paymentFilter == BookingFilter.all &&
      _bulkFilter == BulkFilter.all;

  void _newBill(BuildContext context, BillKind kind) {
    showBillComposerSheet(context, kind: kind);
  }

  bool _isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 1000;

  void _openDetail(BuildContext context, Bill bill) {
    ref.read(selectedBillIdProvider.notifier).select(bill.id);
    if (_isCompact(context)) context.push('/bills/${bill.id}');
  }

  List<Bill> _selectedBills(List<Bill> bills) => [
    for (final bill in bills)
      if (_selected.contains(bill.id)) bill,
  ];

  bool _canWhatsApp(Bill bill) =>
      bill.isSmall && hasWhatsAppNumber(bill.toPhone);

  void _clearSelection() {
    setState(() {
      _selected = {};
      _focusedId = null;
    });
    ref.read(selectedBillIdProvider.notifier).select(null);
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Prints the selection as one multi-page A5 statement (one bill per row)
  /// instead of opening a print dialog per bill.
  Future<void> _batchPrint(List<Bill> bills) async {
    final selected = _selectedBills(bills);
    if (selected.isEmpty) return;
    final businessName = ref.read(setupControllerProvider).businessName;
    final totalDue = selected.fold<int>(0, (sum, bill) => sum + bill.duePaise);
    try {
      await Printing.layoutPdf(
        onLayout: (_) => BillPdf.buildStatement(
          title: 'Selected bills',
          periodLabel:
              '${selected.length} bill${selected.length == 1 ? '' : 's'}',
          businessName: businessName,
          headers: const [
            'Bill no',
            'Date',
            'Customer',
            'Amount',
            'Paid',
            'Due',
          ],
          rows: [
            for (final bill in selected)
              [
                bill.billNo,
                Dates.date(bill.bookingDate),
                bill.toName,
                Money.format(bill.actualPaise),
                Money.format(bill.paidPaise),
                Money.format(bill.duePaise),
              ],
          ],
          totalLabel: 'Total due',
          totalText: Money.format(totalDue),
        ),
      );
    } on Object {
      if (mounted) _snack('Could not open printing.');
    }
  }

  /// Saves the selection as CSV through the desktop save dialog.
  Future<void> _batchExport(List<Bill> bills) async {
    final selected = _selectedBills(bills);
    if (selected.isEmpty) return;
    String cell(Object? value) {
      final text = '$value';
      final needsQuotes =
          text.contains(',') || text.contains('"') || text.contains('\n');
      return needsQuotes ? '"${text.replaceAll('"', '""')}"' : text;
    }

    final rows = <List<Object?>>[
      [
        'Bill no',
        'Date',
        'Customer',
        'Route',
        'Account',
        'Kind',
        'Documents',
        'Amount',
        'Paid',
        'Due',
        'Status',
        'Tracking ID',
        'AWB',
        'Source',
      ],
      for (final bill in selected)
        [
          bill.billNo,
          Dates.date(bill.bookingDate),
          bill.toName,
          bill.routeSummary,
          bill.account,
          bill.kind.name,
          bill.quantity,
          (bill.actualPaise / 100).toStringAsFixed(2),
          (bill.paidPaise / 100).toStringAsFixed(2),
          (bill.duePaise / 100).toStringAsFixed(2),
          bill.paymentStatus.label,
          bill.trackingId ?? '',
          bill.awb ?? '',
          bill.source,
        ],
    ];
    final csv = rows.map((row) => row.map(cell).join(',')).join('\n');
    final stamp = DateTime.now()
        .toIso8601String()
        .split('T')
        .first
        .replaceAll('-', '');
    final result = await ref
        .read(fileSaveServiceProvider)
        .saveBytes(
          suggestedFileName: 'courierdesk_bills_$stamp.csv',
          bytes: utf8.encode(csv),
          mimeType: 'text/csv',
          dialogTitle: 'Export ${selected.length} bills',
        );
    if (!mounted) return;
    if (result.saved) {
      _snack('Exported ${selected.length} bills to ${result.location}.');
    }
  }

  /// Asks WhatsApp only for eligible bills, with a summary before anything is
  /// sent.
  Future<void> _batchWhatsApp(List<Bill> bills) async {
    final selected = _selectedBills(bills);
    final eligible = selected.where(_canWhatsApp).toList();
    if (eligible.isEmpty) {
      _snack('No selected bill has a usable mobile number.');
      return;
    }
    final skipped = selected.length - eligible.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Message ${eligible.length} customer${eligible.length == 1 ? '' : 's'}?',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final bill in eligible.take(5))
              Text('${bill.billNo} · ${bill.toName} · ${bill.toPhone}'),
            if (eligible.length > 5) Text('…and ${eligible.length - 5} more'),
            if (skipped > 0) ...[
              const SizedBox(height: 8),
              Text(
                '$skipped selected bill${skipped == 1 ? '' : 's'} will be skipped (no usable number or not a small bill).',
              ),
            ],
            const SizedBox(height: 8),
            const Text(
              'WhatsApp opens once per customer with the message ready to send.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Open WhatsApp'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final businessName = ref.read(setupControllerProvider).businessName;
    for (final bill in eligible) {
      final number = normalizeWhatsAppNumber(bill.toPhone);
      if (number == null) continue;
      await openWhatsApp(
        number,
        whatsappMessageForBill(bill, businessName: businessName),
      );
    }
  }

  void _batchCopyIds(List<Bill> bills) {
    final numbers = _selectedBills(bills).map((bill) => bill.billNo).join('\n');
    // Fire-and-forget: the clipboard reply is the platform's, and the
    // confirmation must not wait for it (in tests that reply never arrives).
    unawaited(Clipboard.setData(ClipboardData(text: numbers)));
    _snack('Copied ${_selected.length} bill numbers.');
  }

  Future<void> _batchDelete(List<Bill> bills) async {
    final selected = _selectedBills(bills);
    if (selected.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${selected.length} bills?'),
        content: const Text(
          'They will be removed from this device and every synced device, '
          'along with their payments. The activity history is kept as the '
          'audit trail.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete bills'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final controller = ref.read(billsProvider.notifier);
    for (final bill in selected) {
      controller.deleteBill(bill.id);
    }
    _clearSelection();
    if (mounted) _snack('${selected.length} bills deleted.');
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

/// Pure Bills filter behind [BillsDesktopWorkspace].
///
/// [haystacks] maps a bill id to its lowercased searchable text (precomputed
/// by the workspace because rebuilding it per keystroke over 10 000 bills is
/// the only expensive part). Kept top-level so the 10 000-row performance
/// budget is measured on the filter itself, not on debug-mode framework work.
List<Bill> filterDesktopBills(
  List<Bill> bills, {
  required BillKind kind,
  required Map<String, String> haystacks,
  String query = '',
  BillsDatePreset datePreset = BillsDatePreset.all,
  DateTimeRange? range,
  String? source,
  BookingFilter paymentFilter = BookingFilter.all,
  BulkFilter bulkFilter = BulkFilter.all,
  Map<String, int> doneByBill = const {},
  DateTime? now,
}) {
  final term = query.trim().toLowerCase();
  final clock = now ?? DateTime.now();
  final today = DateTime(clock.year, clock.month, clock.day);

  bool inRange(Bill bill) {
    final date = bill.bookingDate;
    return switch (datePreset) {
      BillsDatePreset.all => true,
      BillsDatePreset.today => !date.isBefore(today),
      BillsDatePreset.week => !date.isBefore(
        today.subtract(const Duration(days: 7)),
      ),
      BillsDatePreset.month =>
        date.year == clock.year && date.month == clock.month,
      BillsDatePreset.custom =>
        range == null ||
            (!date.isBefore(range.start) &&
                !date.isAfter(range.end.add(const Duration(days: 1)))),
    };
  }

  return bills.where((bill) {
    if (bill.kind != kind) return false;
    if (!inRange(bill)) return false;
    if (source != null && bill.source != source) return false;
    if (term.isNotEmpty) {
      if (!(haystacks[bill.id] ?? '').contains(term)) return false;
    }
    if (kind == BillKind.bulk) {
      final done = doneByBill[bill.id] ?? 0;
      return switch (bulkFilter) {
        BulkFilter.all => true,
        BulkFilter.inProgress => done < bill.quantity,
        BulkFilter.completed => done >= bill.quantity,
        BulkFilter.amountPending => !bill.actualKnown,
      };
    }
    return switch (paymentFilter) {
      BookingFilter.all => true,
      BookingFilter.unpaid => bill.paymentStatus == PaymentStatus.unpaid,
      BookingFilter.pending => bill.paymentStatus == PaymentStatus.pending,
      BookingFilter.paid => bill.paymentStatus == PaymentStatus.paid,
    };
  }).toList();
}

/// Saved-view menu: apply, save the current filters, manage.
class _ViewsButton extends StatelessWidget {
  const _ViewsButton({
    required this.views,
    required this.onApply,
    required this.onSave,
    required this.onManage,
  });

  final List<BillsSavedView> views;
  final ValueChanged<BillsSavedView> onApply;
  final VoidCallback onSave;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return PopupMenuButton<String>(
      tooltip: 'Saved views',
      onSelected: (value) {
        if (value == '__save__') {
          onSave();
          return;
        }
        if (value == '__manage__') {
          onManage();
          return;
        }
        for (final view in views) {
          if (view.id == value) onApply(view);
        }
      },
      itemBuilder: (context) => [
        for (final view in views)
          PopupMenuItem(value: view.id, child: Text(view.name)),
        if (views.isNotEmpty) const PopupMenuDivider(),
        const PopupMenuItem(
          value: '__save__',
          child: Text('Save current view…'),
        ),
        PopupMenuItem(
          value: '__manage__',
          enabled: views.isNotEmpty,
          child: const Text('Manage views…'),
        ),
      ],
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        decoration: BoxDecoration(
          color: context.palette.sunkenSurface,
          borderRadius: BorderRadius.circular(Radii.sm),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_border_rounded,
              size: 15,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text('Views', style: theme.textTheme.labelSmall),
            const Icon(Icons.arrow_drop_down_rounded, size: 16),
          ],
        ),
      ),
    );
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
