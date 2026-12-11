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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Bill> _filtered(List<Bill> bills) {
    final term = _query.trim().toLowerCase();
    return bills.where((bill) {
      if (term.isNotEmpty) {
        final matches =
            bill.fromName.toLowerCase().contains(term) ||
            bill.toName.toLowerCase().contains(term) ||
            bill.toCity.toLowerCase().contains(term) ||
            bill.billNo.toLowerCase().contains(term) ||
            (bill.awb ?? '').toLowerCase().contains(term) ||
            bill.fromPhone.replaceAll(' ', '').contains(term);
        if (!matches) return false;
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
    final filtered = _filtered(bills);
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
                      '${bills.length} ${view == BillsView.bookings ? 'bookings' : 'shipments'} · '
                      '${Money.format(totalDue)} due',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'New bill',
                onPressed: () {
                  Haptics.tap();
                  context.push('/bills/new');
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
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontal),
          child: AppSearchField(
            hintText: 'Name, phone, bill or AWB',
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
        const SizedBox(height: Space.xs),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            children: [
              if (view == BillsView.bookings)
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
                  actionLabel: query.isEmpty ? 'New bill' : null,
                  onAction: query.isEmpty
                      ? () => context.push('/bills/new')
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
                      showShipment: view == BillsView.shipments,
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

class _BillTile extends StatelessWidget {
  const _BillTile({
    required this.bill,
    required this.selected,
    required this.showShipment,
    required this.onTap,
  });

  final Bill bill;
  final bool selected;
  final bool showShipment;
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
                      '${bill.fromCity} → ${bill.toCity}',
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
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: MoneyText(
                        bill.actualPaise,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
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
              if (bill.duePaise > 0)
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
        ],
      ),
    );
  }
}
