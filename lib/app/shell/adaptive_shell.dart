import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_providers.dart';
import '../../core/demo/models.dart';
import '../../core/utils/haptics.dart';
import '../theme/app_tokens.dart';
import 'brand_mark.dart';

/// One navigation shell for phone, tablet and future desktop.
///
/// - Compact: bottom navigation + floating New bill.
/// - Medium/expanded: navigation rail with the same five destinations so
///   state and muscle memory survive a rotation.
class AdaptiveShell extends ConsumerWidget {
  const AdaptiveShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _destinations = <_Destination>[
    _Destination(
      label: 'Home',
      icon: Icons.space_dashboard_outlined,
      selectedIcon: Icons.space_dashboard_rounded,
    ),
    _Destination(
      label: 'Bills',
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long_rounded,
    ),
    _Destination(
      label: 'Customers',
      icon: Icons.people_alt_outlined,
      selectedIcon: Icons.people_alt_rounded,
    ),
    _Destination(
      label: 'Money',
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet_rounded,
    ),
    _Destination(
      label: 'More',
      icon: Icons.grid_view_outlined,
      selectedIcon: Icons.grid_view_rounded,
    ),
  ];

  void _go(int index) {
    if (index == navigationShell.currentIndex) return;
    Haptics.light();
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  void _newBill(BuildContext context, BillKind kind) {
    Haptics.medium();
    context.push(kind == BillKind.bulk ? '/bills/new?kind=bulk' : '/bills/new');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= Sizes.compactBreakpoint;
    final extendedRail = width >= Sizes.expandedBreakpoint;
    // The extended New bill FAB lives on the Bills tab only — Home already
    // has hero + quick-action entry points, and a floating button there
    // reads as clutter (owner feedback).
    final showFab = navigationShell.currentIndex == 1;
    // On the Bills tab the FAB mirrors the visible tab (small/bulk).
    final fabKind =
        navigationShell.currentIndex == 1 &&
            ref.watch(billKindTabProvider) == BillKind.bulk
        ? BillKind.bulk
        : BillKind.small;
    final fabLabel = fabKind == BillKind.bulk ? 'New bulk bill' : 'New bill';

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              right: false,
              child: NavigationRail(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: _go,
                extended: extendedRail,
                labelType: extendedRail
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.selected,
                leading: Padding(
                  padding: EdgeInsets.fromLTRB(
                    extendedRail ? Space.md : Space.xs,
                    Space.md,
                    extendedRail ? Space.md : Space.xs,
                    Space.lg,
                  ),
                  child: extendedRail
                      ? Row(
                          children: [
                            const BrandMark(size: 34),
                            const SizedBox(width: Space.sm),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'CourierDesk',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.4,
                                        ),
                                  ),
                                  Text(
                                    'PC-4 · Namakkal',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : const BrandMark(size: 34),
                ),
                trailing: extendedRail
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: Space.sm),
                        child: IconButton(
                          tooltip: 'Appearance',
                          onPressed: () => context.push('/more/appearance'),
                          icon: const Icon(Icons.palette_outlined, size: 21),
                        ),
                      ),
                destinations: [
                  for (final destination in _destinations)
                    NavigationRailDestination(
                      icon: Icon(destination.icon),
                      selectedIcon: Icon(destination.selectedIcon),
                      label: Text(destination.label),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
        floatingActionButton: showFab
            ? FloatingActionButton.extended(
                onPressed: () => _newBill(context, fabKind),
                icon: const Icon(Icons.add_rounded),
                label: Text(fabLabel),
              )
            : null,
      );
    }

    return Scaffold(
      body: navigationShell,
      floatingActionButton: showFab
          ? FloatingActionButton.extended(
              onPressed: () => _newBill(context, fabKind),
              icon: const Icon(Icons.add_rounded),
              label: Text(fabLabel),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1),
          NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _go,
            destinations: [
              for (final destination in _destinations)
                NavigationDestination(
                  icon: Icon(destination.icon),
                  selectedIcon: Icon(destination.selectedIcon),
                  label: destination.label,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Destination {
  const _Destination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
