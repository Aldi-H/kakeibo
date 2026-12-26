import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakeibo/core/constants/app_routes.dart';
import 'package:kakeibo/core/widgets/error_state_view.dart';
import 'package:kakeibo/core/widgets/loading_state_view.dart';
import 'package:kakeibo/features/auth/presentation/providers/auth_providers.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:kakeibo/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:kakeibo/features/dashboard/presentation/widgets/accounts_overview_card.dart';
import 'package:kakeibo/features/dashboard/presentation/widgets/budget_snapshot_card.dart';
import 'package:kakeibo/features/dashboard/presentation/widgets/category_spending_card.dart';
import 'package:kakeibo/features/dashboard/presentation/widgets/investment_overview_card.dart';
import 'package:kakeibo/features/dashboard/presentation/widgets/month_comparison_card.dart';
import 'package:kakeibo/features/dashboard/presentation/widgets/month_selector_bar.dart';
import 'package:kakeibo/features/dashboard/presentation/widgets/monthly_cashflow_card.dart';
import 'package:kakeibo/features/dashboard/presentation/widgets/net_worth_hero_card.dart';
import 'package:material_ui/material_ui.dart';

const double _wideDashboardBreakpoint = 760.0;

/// Primary Kakeibo Dashboard displaying net worth, cashflow, month comparison,
/// accounts & credit cards, investments, category spending, and optional budgets.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedMonth = ref.watch(selectedDashboardMonthProvider);
    final currentMonth = ref.watch(dashboardCurrentMonthProvider);
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final authUser = ref.watch(currentAuthUserProvider);
    final displayName = summaryAsync.value?.userFullName ?? authUser?.fullName;

    Future<void> refresh() async {
      ref.invalidate(dashboardSummaryProvider);
      try {
        await ref.read(dashboardSummaryProvider.future);
      } catch (_) {
        // Error state is rendered cleanly by the provider AsyncValue.
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kakeibo',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            Text(
              displayName != null && displayName.isNotEmpty
                  ? 'Welcome back, $displayName'
                  : 'Financial Dashboard',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh dashboard',
            onPressed: refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
          PopupMenuButton<String>(
            tooltip: 'Account',
            icon: const Icon(Icons.account_circle_outlined),
            onSelected: (value) {
              if (value == 'sign_out') {
                ref.read(authControllerProvider.notifier).signOut();
              }
            },
            itemBuilder: (context) => [
              if (authUser?.email != null && authUser!.email.isNotEmpty)
                PopupMenuItem<String>(
                  enabled: false,
                  child: Text(
                    authUser.email,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              const PopupMenuItem<String>(
                value: 'sign_out',
                child: Row(
                  children: [
                    Icon(Icons.logout_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Sign Out'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MonthSelectorBar(
                    selectedMonth: selectedMonth,
                    currentMonth: currentMonth,
                    onPreviousMonth: () => ref
                        .read(selectedDashboardMonthProvider.notifier)
                        .previousMonth(),
                    onNextMonth: () => ref
                        .read(selectedDashboardMonthProvider.notifier)
                        .nextMonth(),
                    onSelectCurrentMonth: () => ref
                        .read(selectedDashboardMonthProvider.notifier)
                        .selectCurrentMonth(),
                  ),
                  const SizedBox(height: 16),
                  switch (summaryAsync) {
                    AsyncData(:final value) => _DashboardContent(
                        summary: value,
                      ),
                    AsyncError(:final error) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48),
                        child: ErrorStateView(
                          title: 'Could not load dashboard',
                          message: error.toString(),
                          onRetry: () =>
                              ref.invalidate(dashboardSummaryProvider),
                        ),
                      ),
                    _ => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 64),
                        child: LoadingStateView(message: 'Loading dashboard...'),
                      ),
                  },
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final hasRouter = GoRouter.maybeOf(context) != null;

    void goToAccounts() {
      if (hasRouter) {
        context.go(AppRoutes.accounts);
      }
    }

    void goToBudgets() {
      if (hasRouter) {
        context.go(AppRoutes.budgets);
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _wideDashboardBreakpoint;

        final heroCard = NetWorthHeroCard(summary: summary);
        final cashflowCard = MonthlyCashflowCard(summary: summary);
        final comparisonCard = MonthComparisonCard(summary: summary);
        final accountsCard = AccountsOverviewCard(
          summary: summary,
          onViewAll: hasRouter ? goToAccounts : null,
        );
        final investmentCard = InvestmentOverviewCard(summary: summary);
        final categoryCard = CategorySpendingCard(summary: summary);
        final budgetCard = BudgetSnapshotCard(
          summary: summary,
          onManage: hasRouter ? goToBudgets : null,
        );

        if (!isWide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heroCard,
              const SizedBox(height: 16),
              cashflowCard,
              const SizedBox(height: 16),
              comparisonCard,
              const SizedBox(height: 16),
              accountsCard,
              const SizedBox(height: 16),
              categoryCard,
              const SizedBox(height: 16),
              investmentCard,
              const SizedBox(height: 16),
              budgetCard,
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heroCard,
            const SizedBox(height: 16),
            _PairedRow(left: cashflowCard, right: comparisonCard),
            const SizedBox(height: 16),
            _PairedRow(left: accountsCard, right: investmentCard),
            const SizedBox(height: 16),
            _PairedRow(left: categoryCard, right: budgetCard),
          ],
        );
      },
    );
  }
}

class _PairedRow extends StatelessWidget {
  const _PairedRow({
    required this.left,
    required this.right,
  });

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 16),
        Expanded(child: right),
      ],
    );
  }
}
