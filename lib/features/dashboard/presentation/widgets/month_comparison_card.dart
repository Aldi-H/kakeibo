import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/extensions/build_context_extensions.dart';
import 'package:kakeibo/core/theme/app_theme.dart';
import 'package:kakeibo/core/utils/currency_formatter.dart';
import 'package:kakeibo/core/widgets/empty_state_view.dart';
import 'package:kakeibo/core/widgets/kakeibo_card.dart';
import 'package:kakeibo/core/widgets/section_header.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:material_ui/material_ui.dart';

/// Compares current month income, expenses, and net cashflow vs prior month.
class MonthComparisonCard extends StatelessWidget {
  const MonthComparisonCard({
    super.key,
    required this.summary,
  });

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final comparison = summary.monthComparison;
    final current = comparison.currentMonth;
    final previous = comparison.previousMonth;
    final baseCurrency = summary.baseCurrency;
    final colors = context.kakeiboColors;

    final maxMetric = [
      current.totalIncome,
      previous.totalIncome,
      current.totalExpense,
      previous.totalExpense,
    ].reduce((a, b) => a >= b ? a : b);

    final hasActivity = maxMetric > Decimal.zero;

    return KakeiboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Month-over-Month',
            subtitle:
                '${current.periodMonth.shortLabel} vs ${previous.periodMonth.shortLabel}',
          ),
          const SizedBox(height: 16),
          if (!hasActivity)
            const EmptyStateView(
              compact: true,
              icon: Icons.compare_arrows_rounded,
              title: 'No comparison data yet',
              message:
                  'Record income or expenses to compare month-over-month cashflow.',
            )
          else ...[
            _GroupedBarPair(
              label: 'Income',
              currentLabel: current.periodMonth.monthOnlyShort,
              previousLabel: previous.periodMonth.monthOnlyShort,
              currentValue: current.totalIncome,
              previousValue: previous.totalIncome,
              maxValue: maxMetric,
              currentColor: colors.income,
              baseCurrency: baseCurrency,
            ),
            const SizedBox(height: 14),
            _GroupedBarPair(
              label: 'Expenses',
              currentLabel: current.periodMonth.monthOnlyShort,
              previousLabel: previous.periodMonth.monthOnlyShort,
              currentValue: current.totalExpense,
              previousValue: previous.totalExpense,
              maxValue: maxMetric,
              currentColor: colors.expense,
              baseCurrency: baseCurrency,
            ),
            const SizedBox(height: 16),
            Divider(
              height: 1,
              color: Theme.of(context)
                  .colorScheme
                  .outlineVariant
                  .withValues(alpha: 0.5),
            ),
            const SizedBox(height: 12),
            _DeltaRow(
              label: 'Income',
              delta: comparison.incomeDelta,
              changePercent: comparison.incomeChangePercent,
              hasPrevious: previous.totalIncome > Decimal.zero,
              hasCurrent: current.totalIncome > Decimal.zero,
              positiveIsGood: true,
              baseCurrency: baseCurrency,
            ),
            const SizedBox(height: 8),
            _DeltaRow(
              label: 'Expenses',
              delta: comparison.expenseDelta,
              changePercent: comparison.expenseChangePercent,
              hasPrevious: previous.totalExpense > Decimal.zero,
              hasCurrent: current.totalExpense > Decimal.zero,
              positiveIsGood: false,
              baseCurrency: baseCurrency,
            ),
            const SizedBox(height: 8),
            _DeltaRow(
              label: 'Net Cashflow',
              delta: comparison.netCashflowDelta,
              changePercent: comparison.netCashflowChangePercent,
              hasPrevious: previous.netCashflow != Decimal.zero,
              hasCurrent: current.netCashflow != Decimal.zero,
              positiveIsGood: true,
              baseCurrency: baseCurrency,
            ),
          ],
        ],
      ),
    );
  }
}

class _GroupedBarPair extends StatelessWidget {
  const _GroupedBarPair({
    required this.label,
    required this.currentLabel,
    required this.previousLabel,
    required this.currentValue,
    required this.previousValue,
    required this.maxValue,
    required this.currentColor,
    required this.baseCurrency,
  });

  final String label;
  final String currentLabel;
  final String previousLabel;
  final Decimal currentValue;
  final Decimal previousValue;
  final Decimal maxValue;
  final Color currentColor;
  final String baseCurrency;

  double _ratio(Decimal value) {
    if (maxValue <= Decimal.zero || value <= Decimal.zero) {
      return 0;
    }
    final parsed = double.tryParse(
      (value / maxValue).toDecimal(scaleOnInfinitePrecision: 4).toString(),
    );
    return (parsed ?? 0).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final previousColor = theme.colorScheme.outlineVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        _BarLine(
          monthLabel: currentLabel,
          value: CurrencyFormatter.formatCompact(currentValue, baseCurrency),
          ratio: _ratio(currentValue),
          color: currentColor,
          emphasize: true,
        ),
        const SizedBox(height: 6),
        _BarLine(
          monthLabel: previousLabel,
          value: CurrencyFormatter.formatCompact(previousValue, baseCurrency),
          ratio: _ratio(previousValue),
          color: previousColor,
          emphasize: false,
        ),
      ],
    );
  }
}

class _BarLine extends StatelessWidget {
  const _BarLine({
    required this.monthLabel,
    required this.value,
    required this.ratio,
    required this.color,
    required this.emphasize,
  });

  final String monthLabel;
  final String value;
  final double ratio;
  final Color color;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 34,
          child: Text(
            monthLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: emphasize
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Stack(
              children: [
                Container(
                  height: 10,
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.6),
                ),
                FractionallySizedBox(
                  widthFactor: ratio,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 78,
          child: Text(
            value,
            style: tabularFigures(
              theme.textTheme.labelSmall?.copyWith(
                fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
                color: emphasize
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _DeltaRow extends StatelessWidget {
  const _DeltaRow({
    required this.label,
    required this.delta,
    required this.changePercent,
    required this.hasPrevious,
    required this.hasCurrent,
    required this.positiveIsGood,
    required this.baseCurrency,
  });

  final String label;
  final Decimal delta;
  final Decimal? changePercent;
  final bool hasPrevious;
  final bool hasCurrent;
  final bool positiveIsGood;
  final String baseCurrency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.kakeiboColors;

    final isNeutral = delta == Decimal.zero;
    final isFavorable =
        positiveIsGood ? delta > Decimal.zero : delta < Decimal.zero;

    final pillBg = isNeutral
        ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6)
        : (isFavorable ? colors.incomeContainer : colors.expenseContainer);
    final pillFg = isNeutral
        ? theme.colorScheme.onSurfaceVariant
        : (isFavorable ? colors.income : colors.expense);

    final String pillText;
    if (changePercent != null) {
      pillText = CurrencyFormatter.formatPercent(
        changePercent!,
        showPlusSign: true,
      );
    } else if (!hasPrevious && hasCurrent) {
      pillText = 'New';
    } else {
      pillText = '—';
    }

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          CurrencyFormatter.formatCompact(
            delta,
            baseCurrency,
            showPlusSign: true,
          ),
          style: tabularFigures(
            theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          constraints: const BoxConstraints(minWidth: 58),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: pillBg,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            pillText,
            style: tabularFigures(
              theme.textTheme.labelSmall?.copyWith(
                color: pillFg,
                fontWeight: FontWeight.w700,
              ),
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
