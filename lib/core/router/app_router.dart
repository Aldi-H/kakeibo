import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakeibo/core/constants/app_routes.dart';
import 'package:kakeibo/core/router/app_shell_scaffold.dart';
import 'package:kakeibo/core/router/more_hub_screen.dart';
import 'package:kakeibo/core/router/route_error_screen.dart';
import 'package:kakeibo/core/widgets/module_placeholder_screen.dart';
import 'package:kakeibo/features/auth/domain/models/auth_user.dart';
import 'package:kakeibo/features/auth/presentation/providers/auth_providers.dart';
import 'package:kakeibo/features/auth/presentation/screens/auth_screen.dart';
import 'package:kakeibo/features/auth/presentation/screens/foundation_home_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Bridges a [Stream] into a Flutter [Listenable] for
/// [GoRouter.refreshListenable] without using `ChangeNotifier`.
final class _StreamListenable implements Listenable {
  _StreamListenable(Stream<AuthUser?> stream) {
    _subscription = stream.listen((_) {
      for (final listener in List<VoidCallback>.of(_listeners)) {
        listener();
      }
    });
  }

  late final StreamSubscription<AuthUser?> _subscription;
  final Set<VoidCallback> _listeners = <VoidCallback>{};

  @override
  void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  void dispose() {
    _listeners.clear();
    _subscription.cancel();
  }
}

/// Application [GoRouter] configured with authentication redirects, error
/// fallback, and an adaptive nested navigation shell.
final appRouterProvider = Provider<GoRouter>((ref) {
  final authRepository = ref.read(authRepositoryProvider);
  final refreshListenable = _StreamListenable(
    authRepository.authStateChanges(),
  );

  final router = GoRouter(
    initialLocation: AppRoutes.dashboard,
    refreshListenable: refreshListenable,
    errorBuilder: (context, state) => RouteErrorScreen(error: state.error),
    redirect: (context, state) {
      final isAuthenticated = authRepository.currentUser != null;
      final isOnAuthRoute = state.matchedLocation == AppRoutes.auth;

      if (!isAuthenticated && !isOnAuthRoute) {
        return AppRoutes.auth;
      }
      if (isAuthenticated && isOnAuthRoute) {
        return AppRoutes.dashboard;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.auth,
        name: AppRoutes.authName,
        builder: (context, state) => const AuthScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                name: AppRoutes.dashboardName,
                builder: (context, state) => const FoundationHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.accounts,
                name: AppRoutes.accountsName,
                builder: (context, state) => const ModulePlaceholderScreen(
                  title: 'Accounts',
                  subtitle:
                      'Manage bank accounts, physical cash accounts, and credit card accounts with opening balances and auditable adjustments.',
                  icon: Icons.account_balance_rounded,
                  plannedHighlights: [
                    'Track bank accounts (BRI, BCA, Bank Jago, etc.) at account level',
                    'Manage physical cash accounts for daily expenses',
                    'Create credit card accounts using positive-debt convention',
                    'Adjust account balances via atomic adjust_account_balance RPC',
                  ],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.transactions,
                name: AppRoutes.transactionsName,
                builder: (context, state) => const ModulePlaceholderScreen(
                  title: 'Transactions',
                  subtitle:
                      'Record income, expenses, cross-currency transfers, and balance adjustments while preserving original amounts and FX rates.',
                  icon: Icons.receipt_long_rounded,
                  plannedHighlights: [
                    'Support income, expense, transfer, and adjustment types',
                    'Prevent double-counting transfers and credit card repayments',
                    'Filter history by date, category, and account',
                    'Preserve original currency and historical exchange rates',
                  ],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.budgets,
                name: AppRoutes.budgetsName,
                builder: (context, state) => const ModulePlaceholderScreen(
                  title: 'Budgets',
                  subtitle:
                      'Set optional non-overlapping budgets for budget-enabled expense categories and monitor spending utilization.',
                  icon: Icons.pie_chart_rounded,
                  plannedHighlights: [
                    'Optional per-category budgeting controlled by budget_enabled',
                    'Track actual spending, remaining amount, and utilization %',
                    'Non-overlapping date ranges enforced by PostgreSQL constraints',
                    'Compare monthly category spending over time',
                  ],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                name: AppRoutes.moreName,
                builder: (context, state) => const MoreHubScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    refreshListenable.dispose();
    router.dispose();
  });

  return router;
});
