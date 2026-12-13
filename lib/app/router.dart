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
import 'router_desktop.dart';
import 'shell/adaptive_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Selects the router for the current platform (ADR-026).
///
/// Desktop (Linux/Windows) gets `router_desktop.dart`; Android/iOS keep this
/// file's mobile router unchanged. The provider stays the single entry point
/// watched by the app.
final routerProvider = Provider<GoRouter>((ref) {
  return ref.watch(appPlatformProvider).isDesktop
      ? buildDesktopRouter(ref)
      : buildMobileRouter(ref);
});

/// The mobile router: five-destination AdaptiveShell, unchanged since v1.2.0.
GoRouter buildMobileRouter(Ref ref) {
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
        builder: (context, state, navigationShell) =>
            AdaptiveShell(navigationShell: navigationShell),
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
}
