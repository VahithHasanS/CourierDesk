import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/whatsapp.dart';
import '../../../core/widgets/desktop/data_grid/desktop_data_grid.dart';
import '../../../core/widgets/desktop/master_detail_scaffold.dart';
import '../../bills/presentation/bill_detail_screen.dart' show openWhatsAppFor;
import '../../customers/presentation/customer_detail_screen.dart';
import '../../customers/presentation/customers_screen.dart'
    show showAddCustomerSheet;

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Customer> _filtered(List<Customer> customers) {
    final term = _query.trim().toLowerCase();
    return customers.where((customer) {
        if (_account != null && customer.account != _account) return false;
        if (_onlyDues && customer.outstandingPaise <= 0) return false;
        if (term.isEmpty) return true;
        return [
          customer.name,
          customer.phone,
          customer.city,
        ].join(' ').toLowerCase().contains(term);
      }).toList()
      ..sort((a, b) => b.outstandingPaise.compareTo(a.outstandingPaise));
  }

  bool _isCompact(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 1000;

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
    final filtered = _filtered(all);
    final totalDue = all.fold<int>(0, (sum, c) => sum + c.outstandingPaise);
    final withDues = all.where((c) => c.outstandingPaise > 0).length;
    final selectedId = ref.watch(selectedCustomerIdProvider);
    final selected = selectedId == null
        ? null
        : all.where((customer) => customer.id == selectedId).firstOrNull;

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
                          'Customers',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          '${all.length} customers · $withDues with dues · '
                          '${Money.format(totalDue)} outstanding',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => showAddCustomerSheet(context, ref),
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                    label: const Text('New customer'),
                  ),
                ],
              ),
              const SizedBox(height: Space.sm),
              Wrap(
                spacing: Space.xs,
                runSpacing: Space.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 240,
                    height: 36,
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      style: theme.textTheme.bodySmall,
                      decoration: InputDecoration(
                        hintText: 'Search name, phone, city…',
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
                  for (final (label, value) in [
                    ('All accounts', null),
                    ('Cash', 'CASH'),
                    ('Credit', 'CREDIT'),
                  ])
                    _Chip(
                      label: label,
                      selected: _account == value,
                      onTap: () => setState(() => _account = value),
                    ),
                  _Chip(
                    label: 'Only dues',
                    selected: _onlyDues,
                    onTap: () => setState(() => _onlyDues = !_onlyDues),
                  ),
                ],
              ),
            ],
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
        Expanded(
          child: MasterDetailScaffold(
            storageKey: 'customers-workspace',
            masterMin: 420,
            masterMax: 620,
            masterInitial: 500,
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
                    'Hello ${customer.name},',
                  ),
                ),
                DesktopGridAction(
                  id: 'copy',
                  label: 'Copy phone',
                  icon: Icons.copy_rounded,
                  onRun: (context, customer) => _copyPhone(customer),
                ),
                DesktopGridAction(
                  id: 'bills',
                  label: 'Bills',
                  icon: Icons.receipt_long_outlined,
                  onRun: (context, customer) => ref
                      .read(selectedCustomerIdProvider.notifier)
                      .select(customer.id),
                ),
              ],
              columns: [
                DesktopGridColumn(
                  id: 'name',
                  label: 'Name',
                  width: 170,
                  sortKey: (customer) => customer.name,
                  cell: (context, customer) => Text(customer.name),
                ),
                DesktopGridColumn(
                  id: 'phone',
                  label: 'Phone',
                  width: 130,
                  sortKey: (customer) => customer.phone,
                  cell: (context, customer) => Text(customer.phone),
                ),
                DesktopGridColumn(
                  id: 'city',
                  label: 'City',
                  width: 120,
                  sortKey: (customer) => customer.city,
                  cell: (context, customer) => Text(customer.city),
                ),
                DesktopGridColumn(
                  id: 'account',
                  label: 'Account',
                  width: 90,
                  sortKey: (customer) => customer.account,
                  cell: (context, customer) => Text(customer.account),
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
                  label: 'Outstanding',
                  width: 120,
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
                  label: 'Last booking',
                  width: 120,
                  sortKey: (customer) => customer.lastBooking,
                  cell: (context, customer) =>
                      Text(Dates.relative(customer.lastBooking)),
                ),
              ],
              emptyTitle: _query.isEmpty && !_onlyDues && _account == null
                  ? 'No customers yet'
                  : 'No customers match these filters',
              emptyMessage: _query.isEmpty && !_onlyDues && _account == null
                  ? 'Add the first customer or book a parcel for a new name.'
                  : 'Adjust the search or clear a filter to see more.',
              emptyIcon: Icons.people_alt_outlined,
              emptyAction: _query.isEmpty && !_onlyDues && _account == null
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
                      }),
                      child: const Text('Clear all filters'),
                    ),
            ),
            detail: selected == null
                ? null
                : CustomerDetailView(customer: selected),
            detailPlaceholder: _SelectCustomer(),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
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
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        alignment: Alignment.center,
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
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
          ),
        ),
      ),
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
