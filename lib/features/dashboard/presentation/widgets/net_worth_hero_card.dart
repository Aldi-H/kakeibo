import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/theme/app_theme.dart';
import 'package:kakeibo/core/utils/currency_formatter.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:material_ui/material_ui.dart';

/// Hero card presenting total net worth and asset/liability composition.
class NetWorthHeroCard extends StatelessWidget {
  const NetWorthHeroCard({
    super.key,
    required this.summary,
  });

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final gradientColors = isDark
        ? const [Color(0xFF0F4C46), Color(0xFF0B2F2C)]
        : const [Color(0xFF0F766E), Color(0xFF115E59)];

    final liabilityDisplay = summary.totalCreditCardLiabilities > Decimal.zero
        ? CurrencyFormatter.format(
            -summary.totalCreditCardLiabilities,
            summary.baseCurrency,
          )
        : CurrencyFormatter.format(Decimal.zero, summary.baseCurrency);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF0F766E).withValues(alpha: 0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total Financial Balance',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.86),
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
                  summary.baseCurrency,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.format(
                summary.totalNetWorth,
                summary.baseCurrency,
              ),
              style: tabularFigures(
                theme.textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Net worth = Cash & Bank + Investments − Credit Card Debt',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final metrics = [
                _HeroMetricTile(
                  label: 'Cash & Bank',
                  value: CurrencyFormatter.format(
                    summary.totalLiquidAssets,
                    summary.baseCurrency,
                  ),
                  icon: Icons.account_balance_rounded,
                ),
                _HeroMetricTile(
                  label: 'Investments',
                  value: CurrencyFormatter.format(
                    summary.totalInvestmentValue,
                    summary.baseCurrency,
                  ),
                  icon: Icons.trending_up_rounded,
                ),
                _HeroMetricTile(
                  label: 'Credit Cards',
                  value: liabilityDisplay,
                  icon: Icons.credit_card_rounded,
                  valueTint: summary.totalCreditCardLiabilities > Decimal.zero
                      ? const Color(0xFFFDE68A)
                      : Colors.white,
                ),
              ];

              if (constraints.maxWidth < 520) {
                return Column(
                  children: [
                    for (var i = 0; i < metrics.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      metrics[i],
                    ],
                  ],
                );
              }

              return Row(
                children: [
                  for (var i = 0; i < metrics.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(child: metrics[i]),
                  ],
                ],
              );
            },
          ),
          if (summary.hasUnconvertedBalances) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFFCD34D).withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFFDE68A),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Excludes ${summary.unconvertedAccountCount + summary.unconvertedHoldingCount} '
                      'foreign balance(s) missing FX rates: '
                      '${(summary.unconvertedCurrencies.toList()..sort()).join(', ')}.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFFFEF3C7),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroMetricTile extends StatelessWidget {
  const _HeroMetricTile({
    required this.label,
    required this.value,
    required this.icon,
    this.valueTint = Colors.white,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color valueTint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.white.withValues(alpha: 0.9),
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: tabularFigures(
                      theme.textTheme.titleSmall?.copyWith(
                        color: valueTint,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
