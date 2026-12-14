import 'package:flutter/material.dart';

/// Sections of the desktop rail.
///
/// The rail groups destinations by what the branch is doing, not by screen
/// order: day-to-day work first, money second, operations third, the system
/// last. Group labels only render in the extended rail.
enum DesktopDestinationGroup {
  workspace('Workspace'),
  finance('Finance'),
  operations('Operations'),
  system('System');

  const DesktopDestinationGroup(this.label);

  final String label;
}

/// One rail destination.
///
/// [branchIndex] is set when the destination is hosted by a
/// `StatefulShellRoute` branch; the app wiring passes only the destinations
/// that exist, so no rail item is ever a dead end.
@immutable
class DesktopDestination {
  const DesktopDestination({
    required this.id,
    required this.label,
    required this.location,
    required this.icon,
    required this.selectedIcon,
    required this.group,
    this.branchIndex,
  });

  final String id;
  final String label;
  final String location;
  final IconData icon;
  final IconData selectedIcon;
  final DesktopDestinationGroup group;
  final int? branchIndex;

  @override
  bool operator ==(Object other) =>
      other is DesktopDestination && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// The ten desktop destinations (DESKTOP.md §5.1, +Invoices/Remittance).
///
/// Kept as data so the shell renders whatever the router hosts; the mobile
/// shell keeps its own five.
const List<DesktopDestination> kDesktopDestinations = [
  DesktopDestination(
    id: 'home',
    label: 'Home',
    location: '/home',
    icon: Icons.space_dashboard_outlined,
    selectedIcon: Icons.space_dashboard_rounded,
    group: DesktopDestinationGroup.workspace,
  ),
  DesktopDestination(
    id: 'bills',
    label: 'Bills',
    location: '/bills',
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long_rounded,
    group: DesktopDestinationGroup.workspace,
  ),
  DesktopDestination(
    id: 'invoices',
    label: 'Invoices',
    location: '/invoices',
    icon: Icons.description_outlined,
    selectedIcon: Icons.description_rounded,
    group: DesktopDestinationGroup.workspace,
  ),
  DesktopDestination(
    id: 'customers',
    label: 'Customers',
    location: '/customers',
    icon: Icons.people_alt_outlined,
    selectedIcon: Icons.people_alt_rounded,
    group: DesktopDestinationGroup.workspace,
  ),
  DesktopDestination(
    id: 'money',
    label: 'Money',
    location: '/money',
    icon: Icons.account_balance_wallet_outlined,
    selectedIcon: Icons.account_balance_wallet_rounded,
    group: DesktopDestinationGroup.finance,
  ),
  DesktopDestination(
    id: 'remittance',
    label: 'Remittance',
    location: '/remittance',
    icon: Icons.price_check_outlined,
    selectedIcon: Icons.price_check_rounded,
    group: DesktopDestinationGroup.finance,
  ),
  DesktopDestination(
    id: 'reports',
    label: 'Reports',
    location: '/reports',
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights_rounded,
    group: DesktopDestinationGroup.finance,
  ),
  DesktopDestination(
    id: 'shipments',
    label: 'Shipments',
    location: '/shipments',
    icon: Icons.local_shipping_outlined,
    selectedIcon: Icons.local_shipping_rounded,
    group: DesktopDestinationGroup.operations,
  ),
  DesktopDestination(
    id: 'complaints',
    label: 'Complaints',
    location: '/complaints',
    icon: Icons.support_agent_outlined,
    selectedIcon: Icons.support_agent_rounded,
    group: DesktopDestinationGroup.operations,
  ),
  DesktopDestination(
    id: 'settings',
    label: 'Settings',
    location: '/settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings_rounded,
    group: DesktopDestinationGroup.system,
  ),
];
