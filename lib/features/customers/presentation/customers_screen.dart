import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/customer_avatar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/desktop/master_detail_scaffold.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../core/widgets/sync_status_strip.dart';
import '../../../core/widgets/view_mode_toggle.dart';
import 'customer_detail_screen.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _searchController = TextEditingController();
  var _query = '';
  var _onlyDues = false;
  String? _accountFilter;
  var _gridView = false;

  @override
  void initState() {
    super.initState();
    _gridView = ref.read(appPreferencesProvider).customersGridView;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Customer> _filtered(List<Customer> customers) {
    final term = _query.trim().toLowerCase();
    return customers.where((customer) {
        final matches =
            term.isEmpty ||
            customer.name.toLowerCase().contains(term) ||
            customer.phone.replaceAll(' ', '').contains(term) ||
            customer.city.toLowerCase().contains(term);
        if (!matches) return false;
        if (_accountFilter != null && customer.account != _accountFilter) {
          return false;
        }
        if (_onlyDues) return customer.outstandingPaise > 0;
        return true;
      }).toList()
      ..sort((a, b) => b.outstandingPaise.compareTo(a.outstandingPaise));
  }

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customersProvider);
    final filtered = _filtered(customers);

    return LayoutBuilder(
      builder: (context, constraints) => _buildBody(
        context,
        customers: customers,
        filtered: filtered,
        // Same width the MasterDetailScaffold sees (shell rail excluded).
        wide: constraints.maxWidth >= 1000,
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required List<Customer> customers,
    required List<Customer> filtered,
    required bool wide,
  }) {
    final pane = _CustomerListPane(
      queryController: _searchController,
      query: _query,
      onlyDues: _onlyDues,
      accountFilter: _accountFilter,
      customers: filtered,
      totalDue: customers.fold<int>(
        0,
        (sum, customer) => sum + customer.outstandingPaise,
      ),
      onQueryChanged: (value) => setState(() => _query = value),
      onClearQuery: () {
        _searchController.clear();
        setState(() => _query = '');
      },
      onToggleDues: () {
        Haptics.tap();
        setState(() => _onlyDues = !_onlyDues);
      },
      onAccountChanged: (value) {
        Haptics.tap();
        setState(() => _accountFilter = value);
      },
      onSelect: (customer) {
        if (wide) {
          ref.read(selectedCustomerIdProvider.notifier).select(customer.id);
        } else {
          context.push('/customers/${customer.id}');
        }
      },
      selectedId: wide ? ref.watch(selectedCustomerIdProvider) : null,
      onAdd: () => showAddCustomerSheet(context, ref),
      gridView: _gridView,
      onGridChanged: (value) {
        setState(() => _gridView = value);
        ref.read(appPreferencesProvider).setCustomersGridView(value);
      },
    );

    if (!wide) return SafeArea(bottom: false, child: pane);

    final selectedId = ref.watch(selectedCustomerIdProvider);
    final selected = selectedId == null
        ? null
        : customers.where((customer) => customer.id == selectedId).firstOrNull;

    return SafeArea(
      bottom: false,
      child: MasterDetailScaffold(
        storageKey: 'customers',
        compactBreakpoint: 1000,
        master: pane,
        detail: selected == null
            ? null
            : CustomerDetailView(customer: selected),
        detailPlaceholder: const EmptyState(
          title: 'Select a customer',
          message: 'Choose a customer to see their bills, dues and history.',
          icon: Icons.people_alt_outlined,
        ),
      ),
    );
  }
}

class _CustomerListPane extends StatelessWidget {
  const _CustomerListPane({
    required this.queryController,
    required this.query,
    required this.onlyDues,
    required this.accountFilter,
    required this.customers,
    required this.totalDue,
    required this.onQueryChanged,
    required this.onClearQuery,
    required this.onToggleDues,
    required this.onAccountChanged,
    required this.onSelect,
    required this.selectedId,
    required this.onAdd,
    required this.gridView,
    required this.onGridChanged,
  });

  final TextEditingController queryController;
  final String query;
  final bool onlyDues;
  final String? accountFilter;
  final List<Customer> customers;
  final int totalDue;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;
  final VoidCallback onToggleDues;
  final ValueChanged<String?> onAccountChanged;
  final ValueChanged<Customer> onSelect;
  final String? selectedId;
  final VoidCallback onAdd;
  final bool gridView;
  final ValueChanged<bool> onGridChanged;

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
                      'Customers',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                      ),
                    ),
                    Text(
                      '${customers.length} shown · '
                      '${Money.format(totalDue)} outstanding',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Add customer',
                onPressed: onAdd,
                style: IconButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                ),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
              ),
            ],
          ),
        ),
        SyncStatusStrip(horizontal: horizontal),
        const SizedBox(height: Space.sm),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontal),
          child: Row(
            children: [
              Expanded(
                child: AppSearchField(
                  hintText: 'Name, phone or city',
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
              const SizedBox(width: Space.xs),
              ViewModeToggle(grid: gridView, onChanged: onGridChanged),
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
              Padding(
                padding: const EdgeInsets.only(right: Space.xs),
                child: FilterChip(
                  label: const Text('Has dues'),
                  selected: onlyDues,
                  onSelected: (_) => onToggleDues(),
                  avatar: Icon(
                    onlyDues
                        ? Icons.check_circle_rounded
                        : Icons.account_balance_wallet_outlined,
                    size: 16,
                  ),
                ),
              ),
              for (final option in const [
                ('CASH', 'Cash account'),
                ('CREDIT', 'Credit account'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: Space.xs),
                  child: FilterChip(
                    label: Text(option.$2),
                    selected: accountFilter == option.$1,
                    onSelected: (selected) =>
                        onAccountChanged(selected ? option.$1 : null),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: Space.xxs),
        Expanded(
          child: customers.isEmpty
              ? EmptyState(
                  title: query.isEmpty
                      ? 'No customers yet'
                      : 'Nothing matches “$query”',
                  message: query.isEmpty
                      ? 'Customers appear automatically when you save a bill, or add one now.'
                      : 'Try a shorter name, phone number or city.',
                  icon: Icons.people_alt_outlined,
                  actionLabel: query.isEmpty ? 'Add customer' : null,
                  onAction: query.isEmpty ? onAdd : null,
                )
              : AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, animation) {
                    final slide =
                        Tween<Offset>(
                          begin: const Offset(0, 0.04),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOut,
                          ),
                        );
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(position: slide, child: child),
                    );
                  },
                  child: gridView
                      ? GridView.builder(
                          key: const ValueKey('customers-grid'),
                          padding: EdgeInsets.fromLTRB(
                            horizontal,
                            Space.xs,
                            horizontal,
                            120,
                          ),
                          gridDelegate:
                              SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 240,
                                mainAxisExtent: MediaQuery.textScalerOf(context)
                                    .scale(166),
                                crossAxisSpacing: Space.xs,
                                mainAxisSpacing: Space.xs,
                              ),
                          itemCount: customers.length,
                          itemBuilder: (context, index) {
                            final customer = customers[index];
                            return _CustomerGridTile(
                              customer: customer,
                              selected: selectedId == customer.id,
                              onTap: () => onSelect(customer),
                            );
                          },
                        )
                      : ListView.separated(
                          key: const ValueKey('customers-list'),
                          padding: EdgeInsets.fromLTRB(
                            horizontal,
                            Space.xs,
                            horizontal,
                            120,
                          ),
                          itemCount: customers.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: Space.xs),
                          itemBuilder: (context, index) {
                            final customer = customers[index];
                            return _CustomerTile(
                              customer: customer,
                              selected: selectedId == customer.id,
                              onTap: () => onSelect(customer),
                            );
                          },
                        ),
                ),
        ),
      ],
    );
  }
}

class _CustomerTile extends StatelessWidget {
  const _CustomerTile({
    required this.customer,
    required this.selected,
    required this.onTap,
  });

  final Customer customer;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final hasDues = customer.outstandingPaise > 0;

    return AppCard(
      onTap: onTap,
      borderColor: selected ? theme.colorScheme.primary : colors.outlineSoft,
      padding: const EdgeInsets.all(Space.sm + 2),
      child: Row(
        children: [
          CustomerAvatar(name: customer.name, customer: customer),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        customer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 4),
                    StatusPill(
                      label: customer.account,
                      tone: customer.account == 'CREDIT'
                          ? PillTone.warning
                          : PillTone.neutral,
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (customer.phone.isNotEmpty) customer.phone,
                    if (customer.city.isNotEmpty) customer.city,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${customer.billCount} bills · last '
                        '${Dates.relative(customer.lastBooking)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.xs),
                    if (hasDues)
                      MoneyText(
                        customer.outstandingPaise,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.danger,
                          fontWeight: FontWeight.w800,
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
          ),
        ],
      ),
    );
  }
}

/// Compact grid card for a customer: same facts as the list tile, laid
/// out for a narrow cell so 320 px / 200% text stays clean.
class _CustomerGridTile extends StatelessWidget {
  const _CustomerGridTile({
    required this.customer,
    required this.selected,
    required this.onTap,
  });

  final Customer customer;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final hasDues = customer.outstandingPaise > 0;
    return AppCard(
      onTap: onTap,
      borderColor: selected ? theme.colorScheme.primary : colors.outlineSoft,
      padding: const EdgeInsets.all(Space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomerAvatar(name: customer.name, customer: customer, size: 36),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Text(
                  customer.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          Text(
            [
              if (customer.phone.isNotEmpty) customer.phone,
              if (customer.city.isNotEmpty) customer.city,
            ].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Space.xs),
          Row(
            children: [
              StatusPill(
                label: customer.account,
                tone: customer.account == 'CREDIT'
                    ? PillTone.warning
                    : PillTone.neutral,
                dense: true,
              ),
              const SizedBox(width: Space.xxs),
              Expanded(
                child: Text(
                  '${customer.billCount} bills',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          if (hasDues)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: MoneyText(
                customer.outstandingPaise,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colors.danger,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          else
            Text(
              'Settled',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.success,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> showAddCustomerSheet(BuildContext context, WidgetRef ref) async {
  final name = TextEditingController();
  final phone = TextEditingController();
  final city = TextEditingController();
  final notes = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final messenger = ScaffoldMessenger.of(context);
  var account = 'CASH';

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (sheetContext, setState) {
          final theme = Theme.of(sheetContext);
          return Padding(
            padding: EdgeInsets.fromLTRB(
              Space.md,
              Space.xs,
              Space.md,
              MediaQuery.viewInsetsOf(sheetContext).bottom + Space.md,
            ),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('New customer', style: theme.textTheme.titleLarge),
                    const SizedBox(height: Space.md),
                    TextFormField(
                      controller: name,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Name *'),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Name is required'
                          : null,
                    ),
                    const SizedBox(height: Space.sm),
                    TextFormField(
                      controller: phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone',
                        hintText: 'Optional',
                      ),
                    ),
                    const SizedBox(height: Space.sm),
                    TextFormField(
                      controller: city,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'City',
                        hintText: 'Namakkal',
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    Text(
                      'Account type',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Space.xs),
                    AppSegmented<String>(
                      selected: account,
                      onChanged: (value) {
                        Haptics.tap();
                        setState(() => account = value);
                      },
                      segments: const [
                        AppSegment(
                          value: 'CASH',
                          label: 'Cash',
                          icon: Icons.payments_outlined,
                        ),
                        AppSegment(
                          value: 'CREDIT',
                          label: 'Credit',
                          icon: Icons.credit_card_outlined,
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.xs),
                    Text(
                      account == 'CREDIT'
                          ? 'Credit customers can book before the actual '
                                'amount is agreed; set it later from the bill.'
                          : 'Cash customers pay on booking; every bill needs '
                                'its actual amount up front.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Space.sm),
                    TextFormField(
                      controller: notes,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Notes',
                        hintText: 'Optional',
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    FilledButton(
                      onPressed: () {
                        if (!(formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        ref
                            .read(customersProvider.notifier)
                            .add(
                              name: name.text,
                              phone: phone.text,
                              city: city.text,
                              account: account,
                              notes: notes.text,
                            );
                        Haptics.success();
                        Navigator.of(sheetContext).pop();
                        messenger.showSnackBar(
                          SnackBar(content: Text('${name.text.trim()} added.')),
                        );
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 52),
                      ),
                      child: const Text('Add customer'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );

  name.dispose();
  phone.dispose();
  city.dispose();
  notes.dispose();
}
