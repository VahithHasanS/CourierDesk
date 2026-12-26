import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/shell/desktop/desktop_destination.dart';
import '../demo/demo_providers.dart';
import '../utils/display_case.dart';
import '../demo/models.dart';
import '../providers/app_providers.dart';
import '../settings/theme_controller.dart';
import '../settings/theme_settings.dart';
import '../utils/date_formatters.dart';
import '../utils/money.dart';
import 'command_item.dart';
import 'matcher.dart';

/// Builds everything the palette can find or run.
///
/// Navigation, bills, customers, complaints, expenses and actions all come
/// from the app's existing providers, so the palette never has its own copy of
/// the data and never touches the network. Pure record construction lives in
/// [buildCommandItems] so it can be unit-tested with plain lists.
class CommandIndex {
  CommandIndex(this._ref);

  final Ref _ref;

  /// Every command for the current data, already recent-first when
  /// [includeRecents] is true and the caller shows the empty query.
  List<CommandItem> build({
    required ValueChanged<String> onOpenLocation,
    required ValueChanged<int> onSelectDestination,
    bool includeRecents = true,
  }) {
    final items = buildCommandItems(
      destinations: kDesktopDestinations,
      bills: _ref.read(billsProvider),
      customers: _ref.read(customersProvider),
      complaints: _ref.read(complaintsProvider),
      expenses: _ref.read(expensesProvider),
      onOpenLocation: onOpenLocation,
      onSelectDestination: onSelectDestination,
      onNewBill: () => onOpenLocation('/bills/new'),
      onNewBulkBill: () => onOpenLocation('/bills/new?kind=bulk'),
      onToggleTheme: () {
        final controller = _ref.read(themeControllerProvider.notifier);
        final mode = _ref.read(themeControllerProvider).mode;
        controller.setMode(
          mode == AppThemeMode.dark ? AppThemeMode.light : AppThemeMode.dark,
        );
      },
      onOpenSync: () => onOpenLocation('/more/cloud-sync'),
    );
    if (!includeRecents) return items;
    return applyRecents(
      items,
      _ref.read(uiPreferencesProvider).recentCommandIds,
    );
  }

  /// Remembers a run command for the next palette opening.
  void markDone(String id) {
    _ref.read(uiPreferencesProvider).addRecentCommand(id);
  }
}

final commandIndexProvider = Provider<CommandIndex>((ref) => CommandIndex(ref));

/// Wraps a run callback so running it also records it as recent.
CommandItem withRecent(CommandIndex index, CommandItem item) => CommandItem(
  id: item.id,
  label: item.label,
  subtitle: item.subtitle,
  icon: item.icon,
  group: item.group,
  shortcut: item.shortcut,
  keywords: item.keywords,
  onRun: () {
    index.markDone(item.id);
    item.onRun();
  },
);

/// Pure construction of the palette contents (unit-tested, no widgets).
///
/// Bill/customer/complaint/expense entries are capped per group: a palette is
/// for jumping to one thing, and the list screens are the place to browse.
List<CommandItem> buildCommandItems({
  required List<DesktopDestination> destinations,
  required List<Bill> bills,
  required List<Customer> customers,
  required List<Complaint> complaints,
  required List<Expense> expenses,
  required ValueChanged<String> onOpenLocation,
  required ValueChanged<int> onSelectDestination,
  required VoidCallback onNewBill,
  required VoidCallback onNewBulkBill,
  required VoidCallback onToggleTheme,
  required VoidCallback onOpenSync,
  int perGroupLimit = 6,
}) {
  final items = <CommandItem>[
    for (var i = 0; i < destinations.length; i++)
      CommandItem(
        id: 'go-${destinations[i].id}',
        label: destinations[i].label,
        subtitle: 'Go to ${destinations[i].label.toLowerCase()}',
        icon: destinations[i].selectedIcon,
        group: CommandGroup.goTo,
        onRun: () => onSelectDestination(i),
        keywords: [destinations[i].location],
      ),
    for (final bill in _recent(bills, (bill) => bill.bookingDate))
      CommandItem(
        id: 'bill-${bill.id}',
        label: bill.billNo,
        subtitle: [
          displayUpper(bill.fromName),
          if (bill.toCity.isNotEmpty) 'to ${displayUpper(bill.toCity)}',
          Money.format(bill.actualPaise),
        ].join(' · '),
        icon: bill.isBulk
            ? Icons.library_add_outlined
            : Icons.receipt_long_outlined,
        group: CommandGroup.bills,
        keywords: [
          bill.toName,
          bill.fromName,
          bill.toPhone,
          bill.fromPhone,
          bill.awb ?? '',
          bill.trackingId ?? '',
          bill.toCity,
        ].where((value) => value.trim().isNotEmpty).toList(),
        onRun: () => onOpenLocation('/bills/${bill.id}'),
      ),
    for (final customer in _recent(customers, (c) => c.lastBooking))
      CommandItem(
        id: 'customer-${customer.id}',
        label: displayUpper(customer.name),
        subtitle: [customer.phone, displayUpper(customer.city)].join(' · '),
        icon: Icons.people_alt_outlined,
        group: CommandGroup.customers,
        keywords: [customer.phone, customer.city, customer.account],
        onRun: () => onOpenLocation('/customers/${customer.id}'),
      ),
    for (final complaint in _recent(complaints, (c) => c.createdAt))
      CommandItem(
        id: 'complaint-${complaint.id}',
        label: displayUpper(complaint.customerName),
        subtitle:
            '${complaint.category} · ${complaint.status.name} · ${complaint.description}',
        icon: Icons.support_agent_outlined,
        group: CommandGroup.complaints,
        keywords: [
          complaint.billNo ?? '',
          complaint.priority.name,
          complaint.description,
        ].where((value) => value.trim().isNotEmpty).toList(),
        onRun: () => onOpenLocation('/more/complaints'),
      ),
    for (final expense in _recent(expenses, (e) => e.spentAt))
      CommandItem(
        id: 'expense-${expense.id}',
        label:
            '${expense.category.name} expense · ${Money.format(expense.amountPaise)}',
        subtitle: [
          Dates.date(expense.spentAt),
          expense.method,
          if (expense.note.isNotEmpty) expense.note,
        ].join(' · '),
        icon: Icons.payments_outlined,
        group: CommandGroup.expenses,
        keywords: [expense.note, expense.method, expense.category.name],
        onRun: () => onOpenLocation('/money'),
      ),
    CommandItem(
      id: 'new-bill',
      label: 'New bill',
      subtitle: 'Book a parcel',
      icon: Icons.add_rounded,
      group: CommandGroup.actions,
      onRun: onNewBill,
    ),
    CommandItem(
      id: 'new-bulk-bill',
      label: 'New bulk bill',
      subtitle: 'Many documents in one booking',
      icon: Icons.library_add_outlined,
      group: CommandGroup.actions,
      onRun: onNewBulkBill,
    ),
    CommandItem(
      id: 'cloud-sync',
      label: 'Cloud sync',
      subtitle: 'Status, conflicts and account',
      icon: Icons.cloud_sync_outlined,
      group: CommandGroup.actions,
      onRun: onOpenSync,
    ),
    CommandItem(
      id: 'toggle-theme',
      label: 'Toggle light / dark',
      icon: Icons.contrast_rounded,
      group: CommandGroup.actions,
      onRun: onToggleTheme,
    ),
  ];

  // Cap each data group, keeping the newest entries.
  final counts = <CommandGroup, int>{};
  return [
    for (final item in items)
      if (item.group == CommandGroup.goTo ||
          item.group == CommandGroup.actions ||
          (counts[item.group] = (counts[item.group] ?? 0) + 1) <= perGroupLimit)
        item,
  ];
}

List<T> _recent<T>(List<T> items, DateTime Function(T) date) {
  final sorted = [...items]..sort((a, b) => date(b).compareTo(date(a)));
  return sorted;
}
