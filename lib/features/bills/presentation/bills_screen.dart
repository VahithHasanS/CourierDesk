import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/customer_avatar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/status_pill.dart';
import 'bill_detail_screen.dart';

enum BillsView { bookings, shipments }

enum BookingFilter { all, unpaid, pending, paid }

enum ShipmentFilter { all, moving, delivered, issue }

enum BulkFilter { all, inProgress, completed, amountPending }

class BillsScreen extends ConsumerStatefulWidget {
  const BillsScreen({super.key});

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
    final kindScoped = bills.where((bill) => bill.kind == billKind).toList();
    final doneByBill = <String, int>{};
    for (final document in documents) {
      doneByBill[document.billId] = (doneByBill[document.billId] ?? 0) + 1;
    }
    final wide = MediaQuery.sizeOf(context).width >= 1000;

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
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
            statsBills: kindScoped,
            doneByBill: doneByBill,
          );

          if (!wide) return listPane;

          final selectedId = ref.watch(selectedBillIdProvider);
          final selected = selectedId == null
              ? null
              : bills.where((bill) => bill.id == selectedId).firstOrNull;

          return Row(
            children: [
              SizedBox(
                width: constraints.maxWidth.clamp(0, 460).toDouble(),
                child: listPane,
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: selected == null
                    ? const BillDetailPlaceholder()
                    : selected.isBulk
                    ? BulkBillDetailView(bill: selected)
                    : BillDetailView(bill: selected),
              ),
            ],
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
                          ? '${bills.length} bulk bills · '
                                '${bills.fold<int>(0, (sum, bill) => sum + bill.bookingCount)} documents · '
                                '${Money.format(totalDue)} due'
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
        _BillsStatsStrip(bills: statsBills, horizontal: horizontal),
        const SizedBox(height: Space.sm),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontal),
          child: AppSearchField(
            hintText: 'Name, phone, bill, AWB or Tracking ID',
            controller: queryController,
            onChanged: onQueryChanged,
            trailing: query.isEmpty
                ? null
                : IconButton(
                    onPressed: onClearQuery,
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
          ),
        ),
        const SizedBox(height: Space.sm),
        // Small/Bulk segment tabs
        AppSegmented<BillKind>(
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
        if (billKind == BillKind.small)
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
              ],
            ),
          ),
        if (billKind == BillKind.bulk)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: Space.md),
            child: Text(
              'Bulk bills cover many documents per bill',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11),
            ),
          ),
        const SizedBox(height: Space.xs),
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
        Expanded(
          child: bills.isEmpty
              ? EmptyState(
                  title: query.isEmpty
                      ? 'No bills here yet'
                      : 'Nothing matches “$query”',
                  message: query.isEmpty
                      ? 'Book the first parcel and it will appear here with live dues and tracking.'
                      : 'Try a shorter name, a phone number, a bill number or an AWB.',
                  icon: Icons.receipt_long_outlined,
                  actionLabel: query.isEmpty
                      ? (billKind == BillKind.bulk
                            ? 'New bulk bill'
                            : 'New bill')
                      : null,
                  onAction: query.isEmpty
                      ? () => context.push(
                          billKind == BillKind.bulk
                              ? '/bills/new?kind=bulk'
                              : '/bills/new',
                        )
                      : null,
                )
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    horizontal,
                    Space.xs,
                    horizontal,
                    120,
                  ),
                  itemCount: bills.length,
                  separatorBuilder: (_, _) => const SizedBox(height: Space.xs),
                  itemBuilder: (context, index) {
                    final bill = bills[index];
                    return _BillTile(
                      bill: bill,
                      selected: selectedId == bill.id,
                      showShipment:
                          billKind == BillKind.small &&
                          view == BillsView.shipments,
                      completedDocuments: doneByBill[bill.id] ?? 0,
                      onTap: () => onSelect(bill),
                    );
                  },
                ),
        ),
        if (query.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.xs),
            child: Text(
              'Searching “$query”',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

/// Summary statistics for the bills currently in view (one kind at a time).
///
/// A horizontally scrollable strip of tinted stat pills — Bills, Bookings
/// (documents), Gross, Collected and Due — so the figures are always one
/// glance away without crowding out the list at 320 px / 200% text.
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
    return Padding(
      padding: EdgeInsets.fromLTRB(horizontal, Space.sm, horizontal, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _StatPill(
              icon: Icons.receipt_long_outlined,
              label: 'Bills',
              value: '${bills.length}',
              background: colors.sunkenSurface,
              foreground: Theme.of(context).colorScheme.onSurface,
            ),
            const SizedBox(width: Space.xxs),
            _StatPill(
              icon: Icons.receipt_rounded,
              label: 'Bookings',
              value: '$bookings',
              background: colors.infoSurface,
              foreground: colors.info,
            ),
            const SizedBox(width: Space.xxs),
            _StatPill(
              icon: Icons.toll_outlined,
              label: 'Gross',
              value: Money.format(gross, compact: true),
              background: colors.sunkenSurface,
              foreground: Theme.of(context).colorScheme.onSurface,
            ),
            const SizedBox(width: Space.xxs),
            _StatPill(
              icon: Icons.payments_outlined,
              label: 'Collected',
              value: Money.format(collected, compact: true),
              background: colors.successSurface,
              foreground: colors.success,
            ),
            const SizedBox(width: Space.xxs),
            _StatPill(
              icon: Icons.schedule_rounded,
              label: 'Due',
              value: Money.format(due, compact: true),
              background: due > 0 ? colors.dangerSurface : colors.sunkenSurface,
              foreground: due > 0
                  ? colors.danger
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 5),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: foreground.withValues(alpha: 0.75),
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
              Text(
                value,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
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
