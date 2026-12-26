import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/extensions/build_context_extensions.dart';
import 'package:kakeibo/core/theme/app_theme.dart';
import 'package:kakeibo/core/utils/currency_formatter.dart';
import 'package:kakeibo/core/widgets/empty_state_view.dart';
import 'package:kakeibo/core/widgets/kakeibo_card.dart';
import 'package:kakeibo/core/widgets/section_header.dart';
import 'package:kakeibo/features/dashboard/domain/models/budget_progress_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:material_ui/material_ui.dart';

/// Compact snapshot of active optional category budgets for the selected month.
class BudgetSnapshotCard extends StatelessWidget {
  const BudgetSnapshotCard({
    super.key,
    required this.summary,
    this.onManage,
  });

  final DashboardSummary summary;
  final VoidCallback? onManage;

  static const int _maxVisibleBudgets = 4;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final budgets = summary.budgetProgress;
    final visible = budgets.take(_maxVisibleBudgets).toList();
    final remainingCount = budgets.length - visible.length;

    return KakeiboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Monthly Budgets',
            subtitle: budgets.isEmpty
                ? 'Optional per-category limits'
                : summary.overBudgetCount > 0
                    ? '${summary.overBudgetCount} over budget'
                    : '${budgets.length} active budget${budgets.length == 1 ? '' : 's'}',
            trailing: onManage == null
                ? null
                : TextButton(
                    onPressed: onManage,
                    child: const Text('Manage'),
                  ),
          ),
          const SizedBox(height: 12),
          if (budgets.isEmpty)
            EmptyStateView(
              compact: true,
              icon: Icons.pie_chart_outline_rounded,
              title: 'No budgets set for ${summary.selectedMonth.monthOnlyShort}',
              message:
                  'Budgeting is optional per category. Set limits only for categories you want to track.',
            )
          else ...[
            for (var i = 0; i < visible.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _BudgetRow(budget: visible[i]),
            ],
            if (remainingCount > 0) ...[
              const SizedBox(height: 10),
              Text(
                '+$remainingCount more budget${remainingCount == 1 ? '' : 's'}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({required this.budget});

  final BudgetProgressItem budget;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.kakeiboColors;
    final eighty = Decimal.fromInt(80);
    final progressDouble =
        (double.tryParse(budget.utilizationPercentage.toString()) ?? 0.0) /
        100.0;

    final Color barColor;
    if (budget.isOverBudget) {
      barColor = colors.expense;
    } else if (budget.utilizationPercentage >= eighty) {
      barColor = colors.warning;
    } else {
      barColor = colors.income;
    }

    final statusLabel = budget.isOverBudget
        ? 'Over by ${CurrencyFormatter.format(budget.remainingAmount.abs(), budget.currencyCode)}'
        : '${CurrencyFormatter.format(budget.remainingAmount, budget.currencyCode)} left';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                budget.categoryName,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              CurrencyFormatter.formatPercent(budget.utilizationPercentage),
              style: tabularFigures(
                theme.textTheme.labelSmall?.copyWith(
                  color: barColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progressDouble.clamp(0.0, 1.0),
            minHeight: 7,
            backgroundColor: theme.colorScheme.outlineVariant
                .withValues(alpha: 0.35),
            color: barColor,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: Text(
                '${CurrencyFormatter.format(budget.spentAmount, budget.currencyCode)} '
                '/ ${CurrencyFormatter.format(budget.budgetAmount, budget.currencyCode)}',
                style: tabularFigures(
                  theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              statusLabel,
              style: tabularFigures(
                theme.textTheme.labelSmall?.copyWith(
                  color: budget.isOverBudget
                      ? colors.expense
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
