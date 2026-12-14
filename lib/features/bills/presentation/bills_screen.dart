import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/insights.dart';
import '../../../core/demo/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/desktop/master_detail_scaffold.dart';
import '../../../core/widgets/customer_avatar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../core/widgets/sync_status_strip.dart';
import '../../../core/widgets/view_mode_toggle.dart';
import 'bill_detail_screen.dart';
import 'invoices_view.dart';

enum BillsView { bookings, shipments, invoices }

enum BookingFilter { all, unpaid, pending, paid }

enum ShipmentFilter { all, moving, delivered, issue }

enum BulkFilter { all, inProgress, completed, amountPending }

/// Date-range presets for the bills filter (plus a custom calendar range).
enum _BillsDatePreset { all, today, week, month, last30, custom }

/// Booked-by sources offered as filter chips (same set as the composer).
const _billSources = ['Branch', 'Route', 'CCC', 'PC-4', 'Other'];

class BillsScreen extends ConsumerStatefulWidget {
  const BillsScreen({super.key, this.initialView = BillsView.bookings});

  /// Which segment opens first. The desktop "Shipments" destination passes
  /// [BillsView.shipments]; mobile always uses the default.
  final BillsView initialView;

  @override
  ConsumerState<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends ConsumerState<BillsScreen> {
  final _searchController = TextEditingController();
  var _query = '';
  var _view = BillsView.bookings;
  var _bookingFilter = BookingFilter.all;
  var _shipmentFilter = ShipmentFilter.all;
  var _bulkFilter = BulkFilter.all;
  var _datePreset = _BillsDatePreset.all;
  DateTimeRange? _customRange;
  String? _sourceFilter;
  var _gridView = false;

  @override
  void initState() {
    super.initState();
    _view = widget.initialView;
    _gridView = ref.read(appPreferencesProvider).billsGridView;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Inclusive booking-date window for the active preset, or null for
  /// All time. Custom ranges cover whole days.
  ({DateTime from, DateTime to})? get _activeRange {
    final now = DateTime.now();
    return switch (_datePreset) {
      _BillsDatePreset.all => null,
      _BillsDatePreset.today => (
        from: Insights.startOfDay(now),
        to: Insights.startOfDay(now).add(const Duration(days: 1)),
      ),
      _BillsDatePreset.week => (
        from: Insights.startOfWeek(now),
        to: Insights.startOfWeek(now).add(const Duration(days: 7)),
      ),
      _BillsDatePreset.month => (
        from: Insights.startOfMonth(now),
        to: Insights.startOfMonth(DateTime(now.year, now.month + 1)),
      ),
      _BillsDatePreset.last30 => (
        from: Insights.startOfDay(now.subtract(const Duration(days: 29))),
        to: Insights.startOfDay(now).add(const Duration(days: 1)),
      ),
      _BillsDatePreset.custom =>
        _customRange == null
            ? null
            : (
                from: Insights.startOfDay(_customRange!.start),
                to: Insights.startOfDay(_customRange!.end)
                    .add(const Duration(days: 1)),
              ),
    };
  }

  bool _inDateRange(Bill bill) {
    final range = _activeRange;
    if (range == null) return true;
    return !bill.bookingDate.isBefore(range.from) &&
        bill.bookingDate.isBefore(range.to);
  }

  bool _matchesSource(Bill bill) =>
      _sourceFilter == null || bill.source == _sourceFilter;

  Future<void> _pickCustomRange() async {
    Haptics.tap();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _customRange,
      helpText: 'Filter bookings by date',
    );
    if (picked != null && mounted) {
      setState(() {
        _datePreset = _BillsDatePreset.custom;
        _customRange = picked;
      });
    }
  }

  String get _dateFilterLabel {
    return switch (_datePreset) {
      _BillsDatePreset.all => 'All time',
      _BillsDatePreset.today => 'Today',
      _BillsDatePreset.week => 'Week',
      _BillsDatePreset.month => 'Month',
      _BillsDatePreset.last30 => '30 days',
      _BillsDatePreset.custom =>
        _customRange == null
            ? 'Custom'
            : '${DateFormat('dd MMM').format(_customRange!.start)} \u2013 '
                  '${DateFormat('dd MMM').format(_customRange!.end)}',
    };
  }

  Future<void> _showDateFilterSheet() async {
    Haptics.tap();
    final preset = await showModalBottomSheet<_BillsDatePreset>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) =>
          _DateFilterSheet(selected: _datePreset, customRange: _customRange),
    );
    if (!mounted || preset == null) return;
    if (preset == _BillsDatePreset.custom) {
      await _pickCustomRange();
      return;
    }
    setState(() => _datePreset = preset);
  }

  Future<void> _showSourceFilterSheet() async {
    Haptics.tap();
    // '' means "All", null means dismissed without choosing.
    final kind = ref.read(billKindTabProvider);
    final counts = <String, int>{};
    for (final bill in ref.read(billsProvider)) {
      if (bill.kind == kind && _inDateRange(bill)) {
        counts[bill.source] = (counts[bill.source] ?? 0) + bill.bookingCount;
      }
    }
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) =>
          _SourceFilterSheet(selected: _sourceFilter, counts: counts),
    );
    if (!mounted || picked == null) return;
    setState(() => _sourceFilter = picked.isEmpty ? null : picked);
  }

  List<Bill> _filtered(
    List<Bill> bills,
    List<BulkDocument> documents,
    BillKind billKind,
  ) {
    final term = _query.trim().toLowerCase();
    final doneByBill = <String, int>{};
    final docSearchByBill = <String, String>{};
    for (final document in documents) {
      doneByBill[document.billId] = (doneByBill[document.billId] ?? 0) + 1;
      final haystack =
          '${document.toName} ${document.toCity} '
                  '${document.toPhone} ${document.trackingId ?? ''}'
              .toLowerCase();
      docSearchByBill[document.billId] =
          '${docSearchByBill[document.billId] ?? ''} $haystack';
    }
    return bills.where((bill) {
      if (term.isNotEmpty) {
        final matches =
            bill.fromName.toLowerCase().contains(term) ||
            bill.toName.toLowerCase().contains(term) ||
            bill.toCity.toLowerCase().contains(term) ||
            bill.billNo.toLowerCase().contains(term) ||
            (bill.awb ?? '').toLowerCase().contains(term) ||
            (bill.trackingId ?? '').toLowerCase().contains(term) ||
            (docSearchByBill[bill.id] ?? '').contains(term) ||
            bill.fromPhone.replaceAll(' ', '').contains(term);
        if (!matches) return false;
      }
      if (billKind == BillKind.small && bill.kind != BillKind.small) {
        return false;
      }
      if (billKind == BillKind.bulk && bill.kind != BillKind.bulk) {
        return false;
      }
      if (!_inDateRange(bill) || !_matchesSource(bill)) return false;
      if (billKind == BillKind.bulk) {
        final done = doneByBill[bill.id] ?? 0;
        return switch (_bulkFilter) {
          BulkFilter.all => true,
          BulkFilter.inProgress => done < bill.quantity,
          BulkFilter.completed => done >= bill.quantity,
          BulkFilter.amountPending => !bill.actualKnown,
        };
      }
      if (_view == BillsView.bookings) {
        return switch (_bookingFilter) {
          BookingFilter.all => true,
          BookingFilter.unpaid => bill.paymentStatus == PaymentStatus.unpaid,
          BookingFilter.pending => bill.paymentStatus == PaymentStatus.pending,
          BookingFilter.paid => bill.paymentStatus == PaymentStatus.paid,
        };
      }
      return switch (_shipmentFilter) {
        ShipmentFilter.all => true,
        ShipmentFilter.moving =>
          !bill.trackingStatus.isTerminal &&
              bill.trackingStatus != ShipmentStatus.rto,
        ShipmentFilter.delivered =>
          bill.trackingStatus == ShipmentStatus.delivered,
        ShipmentFilter.issue =>
          bill.trackingStatus == ShipmentStatus.rto ||
              bill.trackingStatus == ShipmentStatus.cancelled,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final bills = ref.watch(billsProvider);
    final documents = ref.watch(bulkDocumentsProvider);
    final billKind = ref.watch(billKindTabProvider);
    final filtered = _filtered(bills, documents, billKind);
    // Analytics scope (owner-confirmed): kind + date range + booked-by.
    // Search text and payment chips do not change the headline figures.
    final kindScoped = bills
        .where(
          (bill) =>
              bill.kind == billKind &&
              _inDateRange(bill) &&
              _matchesSource(bill),
        )
        .toList();
    final doneByBill = <String, int>{};
    for (final document in documents) {
      doneByBill[document.billId] = (doneByBill[document.billId] ?? 0) + 1;
    }
    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Same width the MasterDetailScaffold sees, so selection and the
          // visible panes can never disagree (the shell's rail is excluded).
          final wide = constraints.maxWidth >= 1000;
          final listPane = _ListPane(
            queryController: _searchController,
            query: _query,
            view: _view,
            bookingFilter: _bookingFilter,
            shipmentFilter: _shipmentFilter,
            bills: filtered,
            totalDue: filtered.fold<int>(0, (sum, bill) => sum + bill.duePaise),
            onQueryChanged: (value) => setState(() => _query = value),
            onClearQuery: () {
              _searchController.clear();
              setState(() => _query = '');
            },
            onViewChanged: (value) => setState(() => _view = value),
            onBookingFilterChanged: (value) =>
                setState(() => _bookingFilter = value),
            onShipmentFilterChanged: (value) =>
                setState(() => _shipmentFilter = value),
            onSelect: (bill) => openBill(context, ref, bill.id, wide),
            selectedId: wide ? ref.watch(selectedBillIdProvider) : null,
            billKind: billKind,
            bulkFilter: _bulkFilter,
            onBillKindChanged: (value) {
              ref.read(billKindTabProvider.notifier).select(value);
              setState(() => _bulkFilter = BulkFilter.all);
            },
            onBulkFilterChanged: (value) => setState(() => _bulkFilter = value),
            dateLabel: _dateFilterLabel,
            dateActive: _datePreset != _BillsDatePreset.all,
            sourceFilter: _sourceFilter,
            gridView: _gridView,
            onDateTap: _showDateFilterSheet,
            onSourceTap: _showSourceFilterSheet,
            onGridChanged: (value) {
              setState(() => _gridView = value);
              ref.read(appPreferencesProvider).setBillsGridView(value);
            },
            statsBills: kindScoped,
            doneByBill: doneByBill,
          );

          if (!wide) return listPane;

          final selectedId = ref.watch(selectedBillIdProvider);
          final selected = selectedId == null
              ? null
              : bills.where((bill) => bill.id == selectedId).firstOrNull;

          return MasterDetailScaffold(
            storageKey: 'bills',
            compactBreakpoint: 1000,
            master: listPane,
            detail: selected == null
                ? null
                : selected.isBulk
                ? BulkBillDetailView(bill: selected)
                : BillDetailView(bill: selected),
            detailPlaceholder: const BillDetailPlaceholder(),
          );
        },
      ),
    );
  }
}

class _ListPane extends StatelessWidget {
  const _ListPane({
    required this.queryController,
    required this.query,
    required this.view,
    required this.bookingFilter,
    required this.shipmentFilter,
    required this.bills,
    required this.totalDue,
    required this.onQueryChanged,
    required this.onClearQuery,
    required this.onViewChanged,
    required this.onBookingFilterChanged,
    required this.onShipmentFilterChanged,
    required this.onSelect,
    required this.selectedId,
    required this.billKind,
    required this.bulkFilter,
    required this.onBillKindChanged,
    required this.onBulkFilterChanged,
    required this.dateLabel,
    required this.dateActive,
    required this.sourceFilter,
    required this.gridView,
    required this.onDateTap,
    required this.onSourceTap,
    required this.onGridChanged,
    required this.statsBills,
    required this.doneByBill,
  });

  final TextEditingController queryController;
  final String query;
  final BillsView view;
  final BookingFilter bookingFilter;
  final ShipmentFilter shipmentFilter;
  final List<Bill> bills;
  final int totalDue;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;
  final ValueChanged<BillsView> onViewChanged;
  final ValueChanged<BookingFilter> onBookingFilterChanged;
  final ValueChanged<ShipmentFilter> onShipmentFilterChanged;
  final ValueChanged<Bill> onSelect;
  final String? selectedId;
  final BillKind billKind;
  final BulkFilter bulkFilter;
  final ValueChanged<BillKind> onBillKindChanged;
  final ValueChanged<BulkFilter> onBulkFilterChanged;
  final String dateLabel;
  final bool dateActive;
  final String? sourceFilter;
  final bool gridView;
  final VoidCallback onDateTap;
  final VoidCallback onSourceTap;
  final ValueChanged<bool> onGridChanged;

  /// Bills of the current kind, used for the summary statistics strip.
  final List<Bill> statsBills;

  /// Completed-document count per bulk bill id.
  final Map<String, int> doneByBill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final horizontal = MediaQuery.sizeOf(context).width >= 600
        ? Space.xl
        : Space.md;

    // The whole pane scrolls as one surface: header blocks and the bill
    // list are slivers of a single CustomScrollView, so the list is not
    // confined to a small fixed viewport. Visual order/spacing unchanged.
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontal,
                  Space.md,
                  horizontal,
                  Space.xs,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bills',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                            ),
                          ),
                          Text(
                            billKind == BillKind.bulk
                                ? '${bills.length} bulk bill${bills.length == 1 ? '' : 's'} · '
                                      '${bills.fold<int>(0, (sum, bill) => sum + bill.bookingCount)} documents · '
                                      '${Money.format(totalDue)} due'
                                : view == BillsView.invoices
                                ? 'Issued customer invoices'
                                : '${bills.length} ${view == BillsView.bookings ? (bills.length == 1 ? 'booking' : 'bookings') : (bills.length == 1 ? 'shipment' : 'shipments')} · '
                                      '${Money.format(totalDue)} due',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: billKind == BillKind.bulk
                          ? 'New bulk bill'
                          : 'New bill',
                      onPressed: () {
                        Haptics.tap();
                        context.push(
                          billKind == BillKind.bulk
                              ? '/bills/new?kind=bulk'
                              : '/bills/new',
                        );
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                      ),
                      icon: const Icon(Icons.add_rounded, size: 20),
                    ),
                  ],
                ),
              ),
              if (view != BillsView.invoices)
                _BillsStatsStrip(bills: statsBills, horizontal: horizontal),
              SyncStatusStrip(horizontal: horizontal),
              const SizedBox(height: Space.sm),
              if (view != BillsView.invoices)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontal),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppSearchField(
                          hintText: 'Name, phone, bill or AWB',
                          controller: queryController,
                          onChanged: onQueryChanged,
                          trailing: query.isEmpty
                              ? null
                              : IconButton(
                                  onPressed: onClearQuery,
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: Space.xs),
                      ViewModeToggle(grid: gridView, onChanged: onGridChanged),
                    ],
                  ),
                ),
              const SizedBox(height: Space.sm),
              // Small/Bulk segment tabs — padded like every other container.
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: AppSegmented<BillKind>(
                  selected: billKind,
                  onChanged: onBillKindChanged,
                  segments: const [
                    AppSegment(
                      value: BillKind.small,
                      label: 'Small bills',
                      icon: Icons.receipt_long_outlined,
                    ),
                    AppSegment(
                      value: BillKind.bulk,
                      label: 'Bulk bills',
                      icon: Icons.stacked_line_chart,
                    ),
                  ],
                ),
              ),
              if (billKind == BillKind.small) ...[
                const SizedBox(height: Space.xs),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontal),
                  child: AppSegmented<BillsView>(
                    selected: view,
                    onChanged: onViewChanged,
                    segments: const [
                      AppSegment(
                        value: BillsView.bookings,
                        label: 'Bookings',
                        icon: Icons.receipt_long_outlined,
                      ),
                      AppSegment(
                        value: BillsView.shipments,
                        label: 'Shipments',
                        icon: Icons.local_shipping_outlined,
                      ),
                      AppSegment(
                        value: BillsView.invoices,
                        label: 'Invoices',
                        icon: Icons.description_outlined,
                      ),
                    ],
                  ),
                ),
              ],
              if (billKind == BillKind.bulk) ...[
                const SizedBox(height: Space.xs),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: Space.md),
                  child: Text(
                    'Bulk bills cover many documents per bill',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ],
              const SizedBox(height: Space.xs),
              // Date + Booked-by filters as two aligned buttons in one row.
              // Each opens a bottom-sheet picker; active filters tint primary.
              // Hidden on the Invoices segment (it has its own period picker).
              if (view != BillsView.invoices)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontal),
                  child: Row(
                    children: [
                      Expanded(
                        child: _FilterButton(
                          icon: Icons.calendar_month_rounded,
                          label: 'Date',
                          value: dateLabel,
                          active: dateActive,
                          onTap: onDateTap,
                        ),
                      ),
                      const SizedBox(width: Space.xs),
                      Expanded(
                        child: _FilterButton(
                          icon: Icons.badge_outlined,
                          label: 'Booked by',
                          value: sourceFilter ?? 'All',
                          active: sourceFilter != null,
                          onTap: onSourceTap,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: Space.xs),
              if (view != BillsView.invoices)
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: horizontal),
                    children: [
                      if (billKind == BillKind.bulk)
                        for (final filter in BulkFilter.values)
                          Padding(
                            padding: const EdgeInsets.only(right: Space.xs),
                            child: ChoiceChip(
                              label: Text(switch (filter) {
                                BulkFilter.all => 'All',
                                BulkFilter.inProgress => 'In progress',
                                BulkFilter.completed => 'Completed',
                                BulkFilter.amountPending => 'Amount Pending',
                              }),
                              selected: bulkFilter == filter,
                              onSelected: (_) {
                                Haptics.tap();
                                onBulkFilterChanged(filter);
                              },
                            ),
                          )
                      else if (view == BillsView.bookings)
                        for (final filter in BookingFilter.values)
                          Padding(
                            padding: const EdgeInsets.only(right: Space.xs),
                            child: ChoiceChip(
                              label: Text(switch (filter) {
                                BookingFilter.all => 'All',
                                BookingFilter.unpaid => 'Unpaid',
                                BookingFilter.pending => 'Pending',
                                BookingFilter.paid => 'Paid',
                              }),
                              selected: bookingFilter == filter,
                              onSelected: (_) {
                                Haptics.tap();
                                onBookingFilterChanged(filter);
                              },
                            ),
                          )
                      else
                        for (final filter in ShipmentFilter.values)
                          Padding(
                            padding: const EdgeInsets.only(right: Space.xs),
                            child: ChoiceChip(
                              label: Text(switch (filter) {
                                ShipmentFilter.all => 'All',
                                ShipmentFilter.moving => 'Moving',
                                ShipmentFilter.delivered => 'Delivered',
                                ShipmentFilter.issue => 'RTO / Cancelled',
                              }),
                              selected: shipmentFilter == filter,
                              onSelected: (_) {
                                Haptics.tap();
                                onShipmentFilterChanged(filter);
                              },
                            ),
                          ),
                    ],
                  ),
                ),
              const SizedBox(height: Space.xxs),
            ],
          ),
        ),
        if (view == BillsView.invoices)
          const SliverFillRemaining(child: InvoicesMobileView())
        else if (bills.isEmpty)
          SliverFillRemaining(
            child: EmptyState(
              title: query.isEmpty
                  ? 'No bills here yet'
                  : 'Nothing matches “$query”',
              message: query.isEmpty
                  ? 'Book the first parcel and it will appear here with live dues and tracking.'
                  : 'Try a shorter name, a phone number, a bill number or an AWB.',
              icon: Icons.receipt_long_outlined,
              actionLabel: query.isEmpty
                  ? (billKind == BillKind.bulk ? 'New bulk bill' : 'New bill')
                  : null,
              onAction: query.isEmpty
                  ? () => context.push(
                      billKind == BillKind.bulk
                          ? '/bills/new?kind=bulk'
                          : '/bills/new',
                    )
                  : null,
            ),
          )
        else if (gridView)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, Space.xs, horizontal, 120),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                mainAxisExtent: MediaQuery.textScalerOf(context).scale(176),
                crossAxisSpacing: Space.xs,
                mainAxisSpacing: Space.xs,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final bill = bills[index];
                return _BillGridTile(
                  bill: bill,
                  selected: selectedId == bill.id,
                  showShipment:
                      billKind == BillKind.small && view == BillsView.shipments,
                  completedDocuments: doneByBill[bill.id] ?? 0,
                  onTap: () => onSelect(bill),
                );
              }, childCount: bills.length),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, Space.xs, horizontal, 120),
            sliver: SliverList.separated(
              itemCount: bills.length,
              separatorBuilder: (_, _) => const SizedBox(height: Space.xs),
              itemBuilder: (context, index) {
                final bill = bills[index];
                return _BillTile(
                  bill: bill,
                  selected: selectedId == bill.id,
                  showShipment:
                      billKind == BillKind.small && view == BillsView.shipments,
                  completedDocuments: doneByBill[bill.id] ?? 0,
                  onTap: () => onSelect(bill),
                );
              },
            ),
          ),
        if (query.isNotEmpty && view != BillsView.invoices)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: Space.xs),
              child: Text(
                'Searching “$query”',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Summary statistics for the bills of the current kind, in one neat card
/// that matches every other container on this screen: Bills, Bookings
/// (documents), Gross, Collected and Due as divided columns. Values scale
/// down inside their column, so nothing overflows at 320 px / 200% text.
/// Amount-pending bills count towards bookings but never towards money.
class _BillsStatsStrip extends StatelessWidget {
  const _BillsStatsStrip({required this.bills, required this.horizontal});

  final List<Bill> bills;
  final double horizontal;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    var bookings = 0;
    var gross = 0;
    var collected = 0;
    var due = 0;
    for (final bill in bills) {
      bookings += bill.bookingCount;
      collected += bill.paidPaise;
      if (bill.actualKnown) {
        gross += bill.actualPaise;
        due += bill.duePaise;
      }
    }

    Widget divider() =>
        Container(width: 1, height: 34, color: colors.outlineSoft);

    return Padding(
      padding: EdgeInsets.fromLTRB(horizontal, Space.sm, horizontal, 0),
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.xs,
          vertical: Space.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: _StatItem(label: 'Bills', value: '${bills.length}'),
            ),
            divider(),
            Expanded(
              child: _StatItem(
                label: 'Bookings',
                value: '$bookings',
                color: colors.info,
              ),
            ),
            divider(),
            Expanded(
              child: _StatItem(
                label: 'Gross',
                value: Money.format(gross, compact: true),
              ),
            ),
            divider(),
            Expanded(
              child: _StatItem(
                label: 'Collected',
                value: Money.format(collected, compact: true),
                color: colors.success,
              ),
            ),
            divider(),
            Expanded(
              child: _StatItem(
                label: 'Due',
                value: Money.format(due, compact: true),
                color: due > 0 ? colors.danger : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = color ?? theme.colorScheme.onSurface;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            maxLines: 1,
            style: theme.textTheme.titleMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label.toUpperCase(),
            maxLines: 1,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}

class _BillTile extends StatelessWidget {
  const _BillTile({
    required this.bill,
    required this.selected,
    required this.showShipment,
    required this.completedDocuments,
    required this.onTap,
  });

  final Bill bill;
  final bool selected;
  final bool showShipment;
  final int completedDocuments;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;

    return AppCard(
      onTap: onTap,
      borderColor: selected ? theme.colorScheme.primary : colors.outlineSoft,
      padding: const EdgeInsets.all(Space.sm + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomerAvatar(name: bill.fromName, size: 40),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bill.fromName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      bill.isBulk
                          ? 'Bulk bill • ${bill.quantity} documents'
                          : '${bill.fromCity} → ${bill.toCity}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.xs),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (bill.actualKnown)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: MoneyText(
                          bill.actualPaise,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      )
                    else
                      Text(
                        'Amount pending',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.warning,
                        ),
                      ),
                    Text(
                      bill.billNo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          Wrap(
            spacing: Space.xxs,
            runSpacing: Space.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (showShipment)
                StatusPill.shipment(bill.trackingStatus, dense: true)
              else
                StatusPill.payment(bill.paymentStatus, dense: true),
              if (bill.isCredit)
                const StatusPill(
                  label: 'Credit',
                  tone: PillTone.warning,
                  dense: true,
                  icon: Icons.credit_card_rounded,
                ),
              if (bill.awb != null)
                StatusPill(
                  label: bill.awb!,
                  tone: PillTone.neutral,
                  dense: true,
                  icon: Icons.qr_code_2_rounded,
                ),
              if (bill.trackingId != null)
                StatusPill(
                  label: bill.trackingId!,
                  tone: PillTone.info,
                  dense: true,
                  icon: Icons.qr_code_2_rounded,
                ),
              if (!bill.actualKnown)
                Text(
                  'Amount pending',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.warning,
                    fontWeight: FontWeight.w700,
                  ),
                )
              else if (bill.duePaise > 0)
                Text(
                  '${Money.format(bill.duePaise)} due',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.danger,
                    fontWeight: FontWeight.w700,
                  ),
                )
              else if (bill.excessPaise > 0)
                Text(
                  '${Money.format(bill.excessPaise)} excess',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.info,
                    fontWeight: FontWeight.w700,
                  ),
                )
              else
                Text(
                  'Settled',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          if (bill.isBulk) ...[
            const SizedBox(height: Space.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(Radii.pill),
              child: LinearProgressIndicator(
                value: bill.quantity == 0
                    ? 0
                    : (completedDocuments / bill.quantity).clamp(0.0, 1.0),
                minHeight: 5,
                backgroundColor: colors.sunkenSurface,
                valueColor: AlwaysStoppedAnimation(
                  completedDocuments >= bill.quantity
                      ? colors.success
                      : theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              completedDocuments >= bill.quantity
                  ? 'All $completedDocuments documents completed'
                  : '$completedDocuments of ${bill.quantity} documents completed',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact grid card for a bill: same facts as the list tile, laid out for
/// a narrow cell. Text ellipsises and money scales down, so cells stay
/// clean from 320 px phones to 200% text.
class _BillGridTile extends StatelessWidget {
  const _BillGridTile({
    required this.bill,
    required this.selected,
    required this.showShipment,
    required this.completedDocuments,
    required this.onTap,
  });

  final Bill bill;
  final bool selected;
  final bool showShipment;
  final int completedDocuments;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    return AppCard(
      onTap: onTap,
      borderColor: selected ? theme.colorScheme.primary : colors.outlineSoft,
      padding: const EdgeInsets.all(Space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomerAvatar(name: bill.fromName, size: 34),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bill.fromName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      bill.isBulk ? '${bill.quantity} documents' : bill.toCity,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          Row(
            children: [
              Expanded(
                child: bill.actualKnown
                    ? FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: MoneyText(
                          bill.actualPaise,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      )
                    : Text(
                        'Amount pending',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.warning,
                        ),
                      ),
              ),
              const SizedBox(width: Space.xxs),
              Text(
                bill.billNo,
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          Wrap(
            spacing: Space.xxs,
            runSpacing: Space.xxs,
            children: [
              if (showShipment)
                StatusPill.shipment(bill.trackingStatus, dense: true)
              else
                StatusPill.payment(bill.paymentStatus, dense: true),
              if (bill.isCredit)
                const StatusPill(
                  label: 'Credit',
                  tone: PillTone.warning,
                  dense: true,
                  icon: Icons.credit_card_rounded,
                ),
              if (bill.trackingId != null)
                StatusPill(
                  label: bill.trackingId!,
                  tone: PillTone.info,
                  dense: true,
                  icon: Icons.qr_code_2_rounded,
                )
              else if (bill.awb != null)
                StatusPill(
                  label: bill.awb!,
                  tone: PillTone.neutral,
                  dense: true,
                  icon: Icons.qr_code_2_rounded,
                ),
              if (bill.actualKnown && bill.duePaise > 0)
                Text(
                  '${Money.format(bill.duePaise)} due',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          if (bill.isBulk) ...[
            const SizedBox(height: Space.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(Radii.pill),
              child: LinearProgressIndicator(
                value: bill.quantity == 0
                    ? 0
                    : (completedDocuments / bill.quantity).clamp(0.0, 1.0),
                minHeight: 5,
                backgroundColor: colors.sunkenSurface,
                valueColor: AlwaysStoppedAnimation(
                  completedDocuments >= bill.quantity
                      ? colors.success
                      : theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$completedDocuments/${bill.quantity} completed',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One filter button (Date / Booked by): icon, tiny label above the chosen
/// value, dropdown arrow. Active filters tint with the primary colour so
/// the current filtering is readable at a glance.
class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.icon,
    required this.label,
    required this.value,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final accent = theme.colorScheme.primary;
    return Material(
      color: active ? accent.withValues(alpha: 0.12) : colors.sunkenSurface,
      borderRadius: BorderRadius.circular(Radii.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.md),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.sm,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.md),
            border: Border.all(
              color: active
                  ? accent.withValues(alpha: 0.5)
                  : colors.outlineSoft,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 17,
                color: active ? accent : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: Space.xxs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label.toUpperCase(),
                      maxLines: 1,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: active
                            ? accent.withValues(alpha: 0.85)
                            : theme.colorScheme.onSurfaceVariant,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                      ),
                    ),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: active ? accent : theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_drop_down_rounded,
                size: 20,
                color: active ? accent : theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared option row inside the filter sheets: icon, title (+ optional
/// subtitle), and a check on the selected option.
class _FilterOptionTile extends StatelessWidget {
  const _FilterOptionTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    return Material(
      color: selected ? accent.withValues(alpha: 0.10) : Colors.transparent,
      borderRadius: BorderRadius.circular(Radii.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.sm,
            vertical: Space.sm,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? accent : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected ? accent : theme.colorScheme.onSurface,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (selected) Icon(Icons.check_rounded, size: 19, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom-sheet shell shared by the two filter pickers.
class _FilterSheetShell extends StatelessWidget {
  const _FilterSheetShell({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          Space.md,
          Space.xs,
          Space.md,
          Space.md + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Space.sm),
            Flexible(child: SingleChildScrollView(child: child)),
          ],
        ),
      ),
    );
  }
}

/// Date filter picker: presets plus a custom calendar range. Pops with the
/// chosen preset (Custom included — the caller then opens the picker).
class _DateFilterSheet extends StatelessWidget {
  const _DateFilterSheet({required this.selected, required this.customRange});

  final _BillsDatePreset selected;
  final DateTimeRange? customRange;

  @override
  Widget build(BuildContext context) {
    final options = <(IconData, _BillsDatePreset, String, String?)>[
      (
        Icons.date_range_rounded,
        _BillsDatePreset.all,
        'All time',
        'Every booking',
      ),
      (Icons.today_rounded, _BillsDatePreset.today, 'Today', null),
      (
        Icons.view_week_rounded,
        _BillsDatePreset.week,
        'This week',
        'Monday to Sunday',
      ),
      (
        Icons.calendar_month_rounded,
        _BillsDatePreset.month,
        'This month',
        null,
      ),
      (
        Icons.history_rounded,
        _BillsDatePreset.last30,
        'Last 30 days',
        'Including today',
      ),
      (
        Icons.edit_calendar_rounded,
        _BillsDatePreset.custom,
        'Custom range…',
        customRange == null
            ? 'Pick start and end dates'
            : '${Dates.date(customRange!.start)} \\u2013 ${Dates.date(customRange!.end)}',
      ),
    ];
    return _FilterSheetShell(
      title: 'Filter by date',
      subtitle: 'Applies to the list and the summary above',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            _FilterOptionTile(
              icon: option.$1,
              title: option.$3,
              subtitle: option.$4,
              selected: selected == option.$2,
              onTap: () => Navigator.of(context).pop(option.$2),
            ),
        ],
      ),
    );
  }
}

/// Booked-by picker: All sources plus each source with its booking count
/// for the current tab and date range. Pops '' for All.
class _SourceFilterSheet extends StatelessWidget {
  const _SourceFilterSheet({required this.selected, required this.counts});

  final String? selected;
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    return _FilterSheetShell(
      title: 'Booked by',
      subtitle: 'Branch, route, CCC and other sources',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FilterOptionTile(
            icon: Icons.people_outline_rounded,
            title: 'All sources',
            subtitle: 'Every booking',
            selected: selected == null,
            onTap: () => Navigator.of(context).pop(''),
          ),
          for (final source in _billSources)
            _FilterOptionTile(
              icon: Icons.badge_outlined,
              title: source,
              subtitle: counts[source] == null
                  ? 'No bookings in this view'
                  : '${counts[source]} booking${counts[source] == 1 ? '' : 's'}',
              selected: selected == source,
              onTap: () => Navigator.of(context).pop(source),
            ),
        ],
      ),
    );
  }
}
