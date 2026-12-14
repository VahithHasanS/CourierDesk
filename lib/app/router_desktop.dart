import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/demo/models.dart';
import '../core/settings/setup_controller.dart';
import '../features/bills/presentation/bill_composer_screen.dart';
import '../features/bills/presentation/bill_detail_screen.dart';
import '../features/complaints/presentation/complaints_screen.dart';
import '../features/customers/presentation/customer_detail_screen.dart';
import '../features/desktop/bills/bills_desktop_workspace.dart';
import '../features/desktop/complaints/complaints_desktop_workspace.dart';
import '../features/desktop/dashboard/dashboard_desktop_workspace.dart';
import '../features/desktop/customers/customers_desktop_workspace.dart';
import '../features/desktop/invoices/invoices_desktop_workspace.dart';
import '../features/desktop/money/money_desktop_workspace.dart';
import '../features/desktop/remittance/remittances_desktop_workspace.dart';
import '../features/desktop/reports/reports_desktop_workspace.dart';
import '../features/desktop/settings/settings_desktop_workspace.dart';
import '../features/desktop/shipments/shipments_desktop_workspace.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/settings/presentation/about_screen.dart';
import '../features/settings/presentation/appearance_screen.dart';
import '../features/settings/presentation/business_screen.dart';
import '../features/settings/presentation/cloud_sync_screen.dart';
import '../features/settings/presentation/data_screen.dart';
import '../features/settings/presentation/notifications_screen.dart';
import 'shell/desktop/desktop_destination.dart';
import 'shell/desktop/desktop_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Desktop router (ADR-026).
///
/// The mobile router in `router.dart` is untouched: this file registers the
/// same screens on an eight-destination desktop shell and keeps every existing
/// pushed route working, so deep links and in-screen `context.push('/more/…')`
/// calls behave the same on Linux and Windows.
GoRouter buildDesktopRouter(Ref ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(setupControllerProvider, (_, _) {
    refresh.value = refresh.value + 1;
  });
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) {
      final setup = ref.read(setupControllerProvider);
      final onOnboarding = state.matchedLocation == '/onboarding';
      if (!setup.onboardingCompleted && !onOnboarding) return '/onboarding';
      if (setup.onboardingCompleted && onOnboarding) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => DesktopShell(
          destinations: kDesktopDestinations,
          selectedIndex: navigationShell.currentIndex,
          location: state.uri.path,
          onSelected: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          onOpenLocation: (location) => context.push(location),
          child: navigationShell,
        ),
        // Branch order must match kDesktopDestinations: home, bills,
        // invoices, customers, money, remittance, reports, shipments,
        // complaints, settings.
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                // Desktop dashboard; mobile keeps HomeScreen.
                builder: (context, state) => const DashboardDesktopWorkspace(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bills',
                // Desktop composition (grid + detail pane); mobile keeps its
                // own BillsScreen.
                builder: (context, state) => const BillsDesktopWorkspace(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/invoices',
                builder: (context, state) => const InvoicesDesktopWorkspace(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customers',
                // Desktop composition; mobile keeps CustomersScreen.
                builder: (context, state) => const CustomersDesktopWorkspace(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/money',
                builder: (context, state) => const MoneyDesktopWorkspace(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/remittance',
                builder: (context, state) =>
                    const RemittancesDesktopWorkspace(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reports',
                builder: (context, state) => const ReportsDesktopWorkspace(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/shipments',
                // Desktop tracking workspace (mobile keeps its Bills segment).
                builder: (context, state) => const ShipmentsDesktopWorkspace(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/complaints',
                builder: (context, state) => const ComplaintsDesktopWorkspace(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsDesktopWorkspace(),
              ),
            ],
          ),
        ],
      ),
      // Same pushed routes and paths as the mobile router: composers, detail
      // pages and every settings sub-page (screens push '/more/...').
      GoRoute(
        path: '/bills/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => BillComposerScreen(
          kind: state.uri.queryParameters['kind'] == 'bulk'
              ? BillKind.bulk
              : BillKind.small,
        ),
      ),
      GoRoute(
        path: '/bills/:billId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            BillDetailScreen(billId: state.pathParameters['billId'] ?? ''),
      ),
      GoRoute(
        path: '/customers/:customerId',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => CustomerDetailScreen(
          customerId: state.pathParameters['customerId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/more/reports',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/more/complaints',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ComplaintsScreen(),
      ),
      GoRoute(
        path: '/more/appearance',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AppearanceScreen(),
      ),
      GoRoute(
        path: '/more/business',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BusinessProfileScreen(),
      ),
      GoRoute(
        path: '/more/cloud-sync',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CloudSyncScreen(),
      ),
      GoRoute(
        path: '/more/data',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const DataScreen(),
      ),
      GoRoute(
        path: '/more/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/more/about',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AboutScreen(),
      ),
    ],
  );
}
