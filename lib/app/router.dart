import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/demo/models.dart';
import '../core/platform/platform_providers.dart';
import '../core/settings/setup_controller.dart';
import '../features/bills/presentation/bill_composer_screen.dart';
import '../features/bills/presentation/bill_detail_screen.dart';
import '../features/bills/presentation/bills_screen.dart';
import '../features/complaints/presentation/complaints_screen.dart';
import '../features/customers/presentation/customer_detail_screen.dart';
import '../features/customers/presentation/customers_screen.dart';
import '../features/dashboard/presentation/home_screen.dart';
import '../features/money/presentation/money_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/settings/presentation/about_screen.dart';
import '../features/settings/presentation/appearance_screen.dart';
import '../features/settings/presentation/business_screen.dart';
import '../features/settings/presentation/cloud_sync_screen.dart';
import '../features/settings/presentation/data_screen.dart';
import '../features/settings/presentation/more_screen.dart';
import '../features/settings/presentation/notifications_screen.dart';
import 'shell/adaptive_shell.dart';
import 'shell/desktop/desktop_destination.dart';
import 'shell/desktop/desktop_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// The router is a provider so onboarding completion can drive a redirect
/// without rebuilding and losing the navigation stack.
final routerProvider = Provider<GoRouter>((ref) {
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
        builder: (context, state, navigationShell) {
          if (ref.watch(appPlatformProvider).isDesktop) {
            return _buildDesktopShell(context, state, navigationShell);
          }
          return AdaptiveShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bills',
                builder: (context, state) => const BillsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customers',
                builder: (context, state) => const CustomersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/money',
                builder: (context, state) => const MoneyScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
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
});

/// D1.3 bridge between the desktop shell and the existing five mobile
/// branches. D1.4 replaces it with the desktop router's eight real branches;
/// until then only destinations that actually exist are shown, so the rail has
/// no dead items.
const Map<String, int> _desktopBranchByDestination = {
  'home': 0,
  'bills': 1,
  'customers': 2,
  'money': 3,
  'settings': 4,
};

Widget _buildDesktopShell(
  BuildContext context,
  GoRouterState state,
  StatefulNavigationShell navigationShell,
) {
  final destinations = [
    for (final destination in kDesktopDestinations)
      if (_desktopBranchByDestination.containsKey(destination.id)) destination,
  ];
  var selected = -1;
  for (var i = 0; i < destinations.length; i++) {
    if (_desktopBranchByDestination[destinations[i].id] ==
        navigationShell.currentIndex) {
      selected = i;
      break;
    }
  }
  return DesktopShell(
    destinations: destinations,
    selectedIndex: selected,
    location: state.uri.path,
    onSelected: (index) {
      final branch = _desktopBranchByDestination[destinations[index].id];
      if (branch == null) return;
      navigationShell.goBranch(
        branch,
        initialLocation: branch == navigationShell.currentIndex,
      );
    },
    onOpenLocation: (location) => context.push(location),
    child: navigationShell,
  );
}
