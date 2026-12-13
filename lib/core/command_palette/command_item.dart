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
    this.keywords = const [],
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

  /// Extra searchable text that is not displayed: phone numbers, tracking ids,
  /// AWB numbers, account numbers. Matched with a small score bonus.
  final List<String> keywords;
}
