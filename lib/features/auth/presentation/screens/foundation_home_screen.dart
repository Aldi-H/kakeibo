import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakeibo/core/constants/app_routes.dart';
import 'package:kakeibo/core/extensions/build_context_extensions.dart';
import 'package:kakeibo/core/widgets/currency_amount_text.dart';
import 'package:kakeibo/core/widgets/error_state_view.dart';
import 'package:kakeibo/core/widgets/kakeibo_card.dart';
import 'package:kakeibo/core/widgets/loading_state_view.dart';
import 'package:kakeibo/core/widgets/section_header.dart';
import 'package:kakeibo/features/auth/presentation/providers/auth_providers.dart';
import 'package:kakeibo/features/currencies/domain/models/currency.dart';
import 'package:kakeibo/features/currencies/presentation/providers/currency_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Authenticated Phase 4 home screen verifying Riverpod, GoRouter, Auth,
/// Profile & Currency repositories, RLS, theming, and reusable UI widgets.
class FoundationHomeScreen extends ConsumerWidget {
  const FoundationHomeScreen({super.key});

  static final Decimal _sampleAmount = Decimal.parse('1234567.89');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(currentAuthUserProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final currenciesAsync = ref.watch(supportedCurrenciesProvider);

    final profile = profileAsync.value;
    final displayName = profile?.fullName ?? authUser?.fullName;
    final baseCurrency = profile?.baseCurrency ?? 'IDR';

    Future<void> refresh() async {
      ref.invalidate(userProfileProvider);
      ref.invalidate(supportedCurrenciesProvider);
      try {
        await Future.wait([
          ref.read(userProfileProvider.future),
          ref.read(supportedCurrenciesProvider.future),
        ]);
      } catch (_) {
        // Error state is rendered inline by the AsyncValue builders below.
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
                  ? 'Welcome, $displayName'
                  : 'Application Foundation',
              style: context.textTheme.labelMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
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
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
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
              constraints: const BoxConstraints(maxWidth: 840),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _WelcomeFoundationCard(
                    displayName: displayName,
                    email: authUser?.email,
                    baseCurrency: baseCurrency,
                  ),
                  const SizedBox(height: 16),
                  _FoundationStatusCard(
                    currenciesAsync: currenciesAsync,
                    baseCurrency: baseCurrency,
                    sampleAmount: _sampleAmount,
                    onRetry: () => ref.invalidate(supportedCurrenciesProvider),
                  ),
                  const SizedBox(height: 16),
                  _UpcomingModulesCard(
                    onOpenAccounts: () => context.go(AppRoutes.accounts),
                    onOpenTransactions: () =>
                        context.go(AppRoutes.transactions),
                    onOpenBudgets: () => context.go(AppRoutes.budgets),
                    onOpenMore: () => context.go(AppRoutes.more),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeFoundationCard extends StatelessWidget {
  const _WelcomeFoundationCard({
    required this.displayName,
    required this.email,
    required this.baseCurrency,
  });

  final String? displayName;
  final String? email;
  final String baseCurrency;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradientColors = isDark
        ? const [Color(0xFF0F4C46), Color(0xFF0B2F2C)]
        : const [Color(0xFF0F766E), Color(0xFF115E59)];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Phase 4 Foundation Ready',
                  style: textTheme.labelLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  baseCurrency,
                  style: textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            displayName != null && displayName!.isNotEmpty
                ? 'Hello, $displayName'
                : 'Authenticated Session Active',
            style: textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (email != null && email!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              email!,
              style: textTheme.bodySmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: const [
              _StackBadge(label: 'Riverpod 3'),
              _StackBadge(label: 'GoRouter'),
              _StackBadge(label: 'Supabase Auth'),
              _StackBadge(label: 'RLS Repositories'),
              _StackBadge(label: 'Decimal Precision'),
            ],
          ),
          if (colorScheme.brightness == Brightness.light)
            const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class _StackBadge extends StatelessWidget {
  const _StackBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: context.textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _FoundationStatusCard extends StatelessWidget {
  const _FoundationStatusCard({
    required this.currenciesAsync,
    required this.baseCurrency,
    required this.sampleAmount,
    required this.onRetry,
  });

  final AsyncValue<List<Currency>> currenciesAsync;
  final String baseCurrency;
  final Decimal sampleAmount;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.kakeiboColors;
    return KakeiboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Database & Currency Layer',
            subtitle: 'Live read from public.currencies under RLS',
            trailing: Icon(
              Icons.verified_user_outlined,
              color: colors.income,
              size: 20,
            ),
          ),
          const SizedBox(height: 14),
          switch (currenciesAsync) {
            AsyncData(:final value) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (value.isEmpty)
                    Text(
                      'No currencies returned from Supabase.',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final currency in value)
                          Chip(
                            label: Text('${currency.symbol} ${currency.code}'),
                            visualDensity: VisualDensity.compact,
                            labelStyle: context.textTheme.labelMedium?.copyWith(
                              fontWeight: currency.code == baseCurrency
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  Divider(
                    height: 1,
                    color: context.colorScheme.outlineVariant
                        .withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Exact Decimal Formatting ($baseCurrency)',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      CurrencyAmountText(
                        amount: sampleAmount,
                        currencyCode: baseCurrency,
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            AsyncError(:final error) => ErrorStateView(
                title: 'Could not load currencies',
                message: error.toString(),
                onRetry: onRetry,
              ),
            _ => const LoadingStateView(message: 'Loading currencies...'),
          },
        ],
      ),
    );
  }
}

class _UpcomingModulesCard extends StatelessWidget {
  const _UpcomingModulesCard({
    required this.onOpenAccounts,
    required this.onOpenTransactions,
    required this.onOpenBudgets,
    required this.onOpenMore,
  });

  final VoidCallback onOpenAccounts;
  final VoidCallback onOpenTransactions;
  final VoidCallback onOpenBudgets;
  final VoidCallback onOpenMore;

  @override
  Widget build(BuildContext context) {
    final shortcuts = [
      (
        title: 'Accounts',
        subtitle: 'Bank, cash, and credit card accounts',
        icon: Icons.account_balance_rounded,
        onTap: onOpenAccounts,
      ),
      (
        title: 'Transactions',
        subtitle: 'Income, expense, transfers, adjustments',
        icon: Icons.receipt_long_rounded,
        onTap: onOpenTransactions,
      ),
      (
        title: 'Budgets',
        subtitle: 'Optional category-based monthly budgets',
        icon: Icons.pie_chart_rounded,
        onTap: onOpenBudgets,
      ),
      (
        title: 'More Modules',
        subtitle: 'Credit cards, investments, currencies & reports',
        icon: Icons.grid_view_rounded,
        onTap: onOpenMore,
      ),
    ];

    return KakeiboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Phase 5 Modules',
            subtitle: 'Dashboard lives on feat/dashboard; other modules next',
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < shortcuts.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                color: context.colorScheme.outlineVariant
                    .withValues(alpha: 0.45),
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: context.colorScheme.primaryContainer
                      .withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  shortcuts[i].icon,
                  size: 20,
                  color: context.colorScheme.primary,
                ),
              ),
              title: Text(
                shortcuts[i].title,
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                shortcuts[i].subtitle,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: shortcuts[i].onTap,
            ),
          ],
        ],
      ),
    );
  }
}
