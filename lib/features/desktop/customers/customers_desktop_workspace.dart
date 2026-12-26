import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/desktop_theme.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/demo/models.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/phone.dart';
import '../../../core/utils/whatsapp.dart';
import '../../../core/widgets/desktop/data_grid/desktop_data_grid.dart';
import '../../../core/widgets/desktop/desktop_filter_menu_button.dart';
import '../../../core/widgets/desktop/desktop_search_field.dart';
import '../../../core/widgets/desktop/desktop_filter_chip.dart';
import '../../../core/widgets/desktop/desktop_workspace_header.dart';
import '../../../core/widgets/desktop/ledger_page.dart';
import '../../../core/widgets/desktop/master_detail_scaffold.dart';
import '../../../core/documents/invoice_issue.dart' show showIssueInvoiceSheet;
import '../../bills/presentation/bill_detail_screen.dart'
    show openSmsFor, openWhatsAppFor;
import '../../customers/presentation/customer_detail_screen.dart';
import '../../customers/presentation/customer_edit.dart'
    show
        CustomerDeleteMode,
        confirmDeleteCustomer,
        showAddCustomerSheet,
        showEditCustomerSheet;
import 'customers_stats_strip.dart';

/// Desktop Customers workspace: the customer grid with search, account and
/// dues filters, and the existing detail (analytics, date range, stages)
/// beside it.
class CustomersDesktopWorkspace extends ConsumerStatefulWidget {
  const CustomersDesktopWorkspace({super.key});

  @override
  ConsumerState<CustomersDesktopWorkspace> createState() =>
      _CustomersDesktopWorkspaceState();
}

class _CustomersDesktopWorkspaceState
    extends ConsumerState<CustomersDesktopWorkspace> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _account;
  bool _onlyDues = false;
  _BookedRange _rangePreset = _BookedRange.all;
  DateTimeRange? _customRange;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Account + dues + booked-in-range scope (search excluded — it narrows
  /// the grid only, matching the Bills strip rule).
  List<Customer> _scoped(List<Customer> customers, Set<String>? bookedIds) {
    return customers.where((customer) {
      if (_account != null && customer.account != _account) return false;
      if (_onlyDues && customer.outstandingPaise <= 0) return false;
      if (bookedIds != null && !bookedIds.contains(customer.id)) return false;
      return true;
    }).toList();
  }

  List<Customer> _filtered(List<Customer> scoped) {
    final term = _query.trim().toLowerCase();
    return scoped.where((customer) {
        if (term.isEmpty) return true;
        return [
          customer.name,
          customer.phone,
          customer.city,
        ].join(' ').toLowerCase().contains(term);
      }).toList()
      ..sort((a, b) => b.outstandingPaise.compareTo(a.outstandingPaise));
  }

  String get _rangeLabel => switch (_rangePreset) {
    _BookedRange.all => 'All dates',
    _BookedRange.month => 'This month',
    _BookedRange.last30 => 'Last 30 days',
    _BookedRange.custom =>
      _customRange == null
          ? 'Custom…'
          : '${Dates.date(_customRange!.start)} – ${Dates.date(_customRange!.end)}',
  };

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
      _rangePreset = _BookedRange.custom;
    });
  }

  bool _isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 1000;

  Future<void> _delete(BuildContext context, Customer customer) async {
    final mode = await confirmDeleteCustomer(context, ref, customer);
    if (mode == null || !mounted) return;
    await ref
        .read(customersProvider.notifier)
        .delete(customer.id, deleteBills: mode == CustomerDeleteMode.withBills);
  }

  Future<void> _copyPhone(Customer customer) async {
    await Clipboard.setData(ClipboardData(text: customer.phone));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${customer.phone} copied.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final all = ref.watch(customersProvider);
    final bills = ref.watch(billsProvider);
    final window = _bookedWindow(_rangePreset, _customRange, DateTime.now());
    final bookedIds = window == null
        ? null
        : _customerIdsBookedBetween(bills, window);
    final scoped = _scoped(all, bookedIds);
    final filtered = _filtered(scoped);
    final stats = CustomersStats.fromCustomers(scoped);
    final totalDue = all.fold<int>(0, (sum, c) => sum + c.outstandingPaise);
    final withDues = all.where((c) => c.outstandingPaise > 0).length;
    final selectedId = ref.watch(selectedCustomerIdProvider);
    final selected = selectedId == null
        ? null
        : all.where((customer) => customer.id == selectedId).firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesktopWorkspaceHeader(
          title: 'Customers',
          subtitle:
              '${all.length} customers · $withDues with dues · '
              '${Money.format(totalDue)} outstanding',
          actions: [
            FilledButton.icon(
              onPressed: () => showAddCustomerSheet(context, ref),
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
              label: const Text('New customer'),
            ),
          ],
          toolbar: Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DesktopSearchField(
                controller: _searchController,
                hintText: 'Search name, phone, city…',
                onChanged: (value) => setState(() => _query = value),
                onClear: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
              for (final (label, value) in [
                ('All accounts', null),
                ('Cash', 'CASH'),
                ('Credit', 'CREDIT'),
              ])
                DesktopFilterChip(
                  label: label,
                  selected: _account == value,
                  onTap: () => setState(() => _account = value),
                ),
              DesktopFilterChip(
                label: 'Only dues',
                selected: _onlyDues,
                onTap: () => setState(() => _onlyDues = !_onlyDues),
              ),
              DesktopFilterMenuButton(
                icon: Icons.calendar_today_outlined,
                label: _rangeLabel,
                active: _rangePreset != _BookedRange.all,
                onSelected: (value) {
                  if (value == _BookedRange.custom.name) {
                    _pickCustomRange();
                    return;
                  }
                  setState(() {
                    _rangePreset = _BookedRange.values.firstWhere(
                      (preset) => preset.name == value,
                    );
                  });
                },
                items: [
                  (_BookedRange.all.name, 'All dates', null),
                  (_BookedRange.month.name, 'This month', null),
                  (_BookedRange.last30.name, 'Last 30 days', null),
                  (_BookedRange.custom.name, 'Custom…', null),
                ],
                onClear: _rangePreset == _BookedRange.all
                    ? null
                    : () => setState(() => _rangePreset = _BookedRange.all),
              ),
            ],
          ),
        ),
        CustomersStatsStrip(stats: stats),
        Expanded(
          child: MasterDetailScaffold(
            storageKey: 'customers-workspace',
            masterMin: 580,
            masterMax: 860,
            masterInitial: 820,
            detailMin: 400,
            master: DesktopDataGrid<Customer>(
              storageKey: 'customers',
              rows: filtered,
              rowKey: (customer) => customer.id,
              selectedKeys: selectedId == null ? const {} : {selectedId},
              onSelectionChanged: (keys) {
                final id = keys.isEmpty ? null : keys.last;
                ref.read(selectedCustomerIdProvider.notifier).select(id);
                // No detail pane below the split breakpoint: open the page.
                if (id != null && _isCompact(context)) {
                  context.push('/customers/$id');
                }
              },
              actions: [
                DesktopGridAction(
                  id: 'whatsapp',
                  label: 'WhatsApp',
                  icon: Icons.chat_outlined,
                  available: (customer) => hasWhatsAppNumber(customer.phone),
                  onRun: (context, customer) => openWhatsAppFor(
                    context,
                    customer.phone,
                    customerGreetingMessage(
                      customer.name,
                      businessName: ref
                          .read(setupControllerProvider)
                          .businessName,
                    ),
                  ),
                ),
                DesktopGridAction(
                  id: 'sms',
                  label: 'SMS',
                  icon: Icons.sms_outlined,
                  available: (customer) => hasWhatsAppNumber(customer.phone),
                  onRun: (context, customer) => openSmsFor(
                    context,
                    customer.phone,
                    customerGreetingMessage(
                      customer.name,
                      businessName: ref
                          .read(setupControllerProvider)
                          .businessName,
                      bold: false,
                    ),
                  ),
                ),
                DesktopGridAction(
                  id: 'call',
                  label: 'Call',
                  icon: Icons.call_outlined,
                  available: (customer) => customer.phone.trim().isNotEmpty,
                  onRun: (context, customer) async {
                    final ok = await openPhoneDialer(customer.phone);
                    if (!context.mounted || ok) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Could not open the phone dialer.'),
                      ),
                    );
                  },
                ),
                DesktopGridAction(
                  id: 'invoice',
                  label: 'Invoice',
                  icon: Icons.description_outlined,
                  onRun: (context, customer) =>
                      showIssueInvoiceSheet(context, ref, customer),
                ),
                DesktopGridAction(
                  id: 'edit',
                  label: 'Edit',
                  icon: Icons.edit_outlined,
                  onRun: (context, customer) =>
                      showEditCustomerSheet(context, ref, customer),
                ),
                DesktopGridAction(
                  id: 'delete',
                  label: 'Delete',
                  icon: Icons.delete_outline_rounded,
                  onRun: (context, customer) => _delete(context, customer),
                ),
                DesktopGridAction(
                  id: 'copy',
                  label: 'Copy phone',
                  icon: Icons.copy_rounded,
                  onRun: (context, customer) => _copyPhone(customer),
                ),
              ],
              columns: [
                DesktopGridColumn(
                  id: 'name',
                  label: 'Name',
                  width: 170,
                  minWidth: 112,
                  sortKey: (customer) => displayUpper(customer.name),
                  cell: (context, customer) =>
                      Text(displayUpper(customer.name)),
                ),
                DesktopGridColumn(
                  id: 'phone',
                  label: 'Phone',
                  width: 130,
                  minWidth: 96,
                  sortKey: (customer) => customer.phone,
                  cell: (context, customer) => Text(customer.phone),
                ),
                DesktopGridColumn(
                  id: 'city',
                  label: 'City',
                  width: 120,
                  minWidth: 84,
                  sortKey: (customer) => displayUpper(customer.city),
                  cell: (context, customer) =>
                      Text(displayUpper(customer.city)),
                ),
                DesktopGridColumn(
                  id: 'account',
                  label: 'Account',
                  width: 90,
                  sortKey: (customer) => displayUpper(customer.account),
                  cell: (context, customer) =>
                      Text(displayUpper(customer.account)),
                ),
                DesktopGridColumn(
                  id: 'bookings',
                  label: 'Bookings',
                  width: 90,
                  numeric: true,
                  sortKey: (customer) => customer.billCount,
                  cell: (context, customer) => Text('${customer.billCount}'),
                ),
                DesktopGridColumn(
                  id: 'outstanding',
                  label: 'Due',
                  width: 120,
                  minWidth: 80,
                  numeric: true,
                  sortKey: (customer) => customer.outstandingPaise,
                  cell: (context, customer) => Text(
                    Money.format(customer.outstandingPaise),
                    style: TextStyle(
                      color: customer.outstandingPaise > 0
                          ? scheme.error
                          : scheme.onSurface,
                    ),
                  ),
                ),
                DesktopGridColumn(
                  id: 'lastBooking',
                  label: 'Last',
                  width: 120,
                  minWidth: 116,
                  sortKey: (customer) => customer.lastBooking,
                  cell: (context, customer) =>
                      Text(Dates.relative(customer.lastBooking)),
                ),
              ],
              emptyTitle:
                  _query.isEmpty &&
                      !_onlyDues &&
                      _account == null &&
                      _rangePreset == _BookedRange.all
                  ? 'No customers yet'
                  : 'No customers match these filters',
              emptyMessage:
                  _query.isEmpty &&
                      !_onlyDues &&
                      _account == null &&
                      _rangePreset == _BookedRange.all
                  ? 'Add the first customer or book a parcel for a new name.'
                  : 'Adjust the search or clear a filter to see more.',
              emptyIcon: Icons.people_alt_outlined,
              emptyAction:
                  _query.isEmpty &&
                      !_onlyDues &&
                      _account == null &&
                      _rangePreset == _BookedRange.all
                  ? FilledButton.tonalIcon(
                      onPressed: () => showAddCustomerSheet(context, ref),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('New customer'),
                    )
                  : TextButton(
                      onPressed: () => setState(() {
                        _searchController.clear();
                        _query = '';
                        _account = null;
                        _onlyDues = false;
                        _rangePreset = _BookedRange.all;
                        _customRange = null;
                      }),
                      child: const Text('Clear all filters'),
                    ),
            ),
            detail: selected == null
                ? null
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CustomerHeroHeader(customer: selected),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Space.md,
                            Space.sm,
                            Space.md,
                            Space.md,
                          ),
                          child: LedgerSheet(
                            padding: EdgeInsets.zero,
                            child: CustomerDetailView(customer: selected),
                          ),
                        ),
                      ),
                    ],
                  ),
            detailPlaceholder: _SelectCustomer(),
          ),
        ),
      ],
    );
  }
}

class _SelectCustomer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.people_alt_outlined,
            size: 32,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: Space.sm),
          Text('Select a customer', style: theme.textTheme.titleSmall),
          Text(
            'Pick a customer to see their bookings, dues and stages.',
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

/// Booked-in presets for the Customers date filter: customers are matched
/// by having at least one booking inside the window.
enum _BookedRange { all, month, last30, custom }

/// The inclusive-start/exclusive-end window for [preset], or null for all.
/// [now] is injectable so the presets stay testable.
({DateTime start, DateTime endExclusive})? _bookedWindow(
  _BookedRange preset,
  DateTimeRange? custom,
  DateTime now,
) {
  final today = DateTime(now.year, now.month, now.day);
  return switch (preset) {
    _BookedRange.all => null,
    _BookedRange.month => (
      start: DateTime(now.year, now.month, 1),
      endExclusive: DateTime(now.year, now.month + 1, 1),
    ),
    _BookedRange.last30 => (
      start: today.subtract(const Duration(days: 29)),
      endExclusive: today.add(const Duration(days: 1)),
    ),
    _BookedRange.custom =>
      custom == null
          ? null
          : (
              start: DateTime(
                custom.start.year,
                custom.start.month,
                custom.start.day,
              ),
              endExclusive: DateTime(
                custom.end.year,
                custom.end.month,
                custom.end.day,
              ).add(const Duration(days: 1)),
            ),
  };
}

/// Customer ids with at least one bill booked inside [window].
Set<String> _customerIdsBookedBetween(
  List<Bill> bills,
  ({DateTime start, DateTime endExclusive}) window,
) {
  return {
    for (final bill in bills)
      if (!bill.bookingDate.isBefore(window.start) &&
          bill.bookingDate.isBefore(window.endExclusive))
        bill.customerId,
  };
}

/// Concept-style hero header for the desktop customer pane: deep palette
/// gradient, initials avatar, name/city/account and the live due pill.
/// The shared [CustomerDetailView] below keeps all analytics and actions.
class _CustomerHeroHeader extends StatelessWidget {
  const _CustomerHeroHeader({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rail = DesktopTheme.of(context);
    final name = displayUpper(customer.name);
    final initials = name.trim().isEmpty
        ? '?'
        : name
              .trim()
              .split(RegExp(r'\s+'))
              .take(2)
              .map((w) => w.isEmpty ? '' : w[0])
              .join();
    return Container(
      margin: const EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, 0),
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [rail.railSelectedSurface, rail.railSurface],
        ),
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white.withValues(alpha: 0.18),
            foregroundColor: Colors.white,
            child: Text(
              initials,
              style: theme.textTheme.titleSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${displayUpper(customer.city)} · ${customer.account} account · ${customer.billCount} bill${customer.billCount == 1 ? '' : 's'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.sm,
              vertical: Space.xxs,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Text(
              customer.outstandingPaise > 0
                  ? 'Due: ${Money.format(customer.outstandingPaise)}'
                  : 'Settled',
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
