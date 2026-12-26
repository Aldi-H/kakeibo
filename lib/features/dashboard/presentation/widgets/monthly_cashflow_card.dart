import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/extensions/build_context_extensions.dart';
import 'package:kakeibo/core/theme/app_theme.dart';
import 'package:kakeibo/core/utils/currency_formatter.dart';
import 'package:kakeibo/core/widgets/kakeibo_card.dart';
import 'package:kakeibo/core/widgets/section_header.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:material_ui/material_ui.dart';

/// Monthly income, expense, net cashflow, and cumulative totals card.
class MonthlyCashflowCard extends StatelessWidget {
  const MonthlyCashflowCard({
    super.key,
    required this.summary,
  });

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.kakeiboColors;
    final current = summary.currentMonthCashflow;
    final isPositiveNet = current.netCashflow >= Decimal.zero;

    return KakeiboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Monthly Summary',
            subtitle: 'Excludes transfers & balance adjustments',
            trailing: Chip(
              label: Text(summary.selectedMonth.shortLabel),
              visualDensity: VisualDensity.compact,
              labelStyle: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              padding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final incomeTile = _CashflowMetricTile(
                label: 'Income',
                amount: CurrencyFormatter.format(
                  current.totalIncome,
                  summary.baseCurrency,
                ),
                icon: Icons.south_west_rounded,
                foreground: colors.income,
                background: colors.incomeContainer,
              );
              final expenseTile = _CashflowMetricTile(
                label: 'Expenses',
                amount: CurrencyFormatter.format(
                  current.totalExpense,
                  summary.baseCurrency,
                ),
                icon: Icons.north_east_rounded,
                foreground: colors.expense,
                background: colors.expenseContainer,
              );

              if (constraints.maxWidth < 340) {
                return Column(
                  children: [
                    incomeTile,
                    const SizedBox(height: 10),
                    expenseTile,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: incomeTile),
                  const SizedBox(width: 10),
                  Expanded(child: expenseTile),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Net Cashflow',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          CurrencyFormatter.format(
                            current.netCashflow,
                            summary.baseCurrency,
                            showPlusSign: true,
                          ),
                          style: tabularFigures(
                            theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: isPositiveNet
                                  ? colors.income
                                  : colors.expense,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (summary.savingsRatePercent != null) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isPositiveNet
                          ? colors.incomeContainer
                          : colors.expenseContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Savings ${CurrencyFormatter.formatPercent(summary.savingsRatePercent!)}',
                      style: tabularFigures(
                        theme.textTheme.labelSmall?.copyWith(
                          color: isPositiveNet ? colors.income : colors.expense,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _FooterTotal(
                  label: 'YTD Income (${summary.selectedMonth.year})',
                  value: CurrencyFormatter.formatCompact(
                    summary.yearToDateIncome,
                    summary.baseCurrency,
                  ),
                  color: colors.income,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FooterTotal(
                  label: 'YTD Expense (${summary.selectedMonth.year})',
                  value: CurrencyFormatter.formatCompact(
                    summary.yearToDateExpense,
                    summary.baseCurrency,
                  ),
                  color: colors.expense,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CashflowMetricTile extends StatelessWidget {
  const _CashflowMetricTile({
    required this.label,
    required this.amount,
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final String label;
  final String amount;
  final IconData icon;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: tabularFigures(
                theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterTotal extends StatelessWidget {
  const _FooterTotal({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: tabularFigures(
            theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
