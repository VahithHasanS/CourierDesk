import 'package:flutter/material.dart';

/// Sections of the command palette, in display order.
///
/// Data groups (bills, customers, …) are empty until D1.6 indexes the records;
/// the palette renders only non-empty groups, so adding them later needs no
/// layout change.
enum CommandGroup {
  recent('Recent'),
  bills('Bills'),
  customers('Customers'),
  complaints('Complaints'),
  expenses('Expenses'),
  goTo('Go to'),
  actions('Actions');

  const CommandGroup(this.label);

  final String label;
}

/// One runnable command or search result.
@immutable
class CommandItem {
  const CommandItem({
    required this.id,
    required this.label,
    required this.icon,
    required this.group,
    required this.onRun,
    this.subtitle,
    this.shortcut,
  });

  final String id;
  final String label;
  final String? subtitle;
  final IconData icon;
  final CommandGroup group;

  /// Executed when the row is activated (Enter or click).
  final VoidCallback onRun;

  /// Shortcut hint shown on the right of the row.
  final String? shortcut;
}

/// Simple case-insensitive filter used until D1.6 adds the fuzzy matcher.
///
/// Prefix matches rank before substring matches and the original group order
/// is preserved inside each rank, so "bil" offers Bills before "New bill".
List<CommandItem> filterCommands(List<CommandItem> items, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return List.of(items);

  bool matches(CommandItem item, String haystack) => haystack.contains(needle);

  final prefix = <CommandItem>[];
  final contains = <CommandItem>[];
  for (final item in items) {
    final label = item.label.toLowerCase();
    final subtitle = item.subtitle?.toLowerCase() ?? '';
    if (label.startsWith(needle)) {
      prefix.add(item);
    } else if (matches(item, label) || matches(item, subtitle)) {
      contains.add(item);
    }
  }
  return [...prefix, ...contains];
}
