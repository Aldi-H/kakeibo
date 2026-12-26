import 'package:decimal/decimal.dart';

/// Optional category budget progress sourced from `public.v_budget_progress`.
final class BudgetProgressItem {
  const BudgetProgressItem({
    required this.budgetId,
    required this.categoryId,
    required this.categoryName,
    required this.currencyCode,
    required this.periodStart,
    required this.periodEnd,
    required this.budgetAmount,
    required this.spentAmount,
    required this.remainingAmount,
    required this.utilizationPercentage,
  });

  final String budgetId;
  final String categoryId;
  final String categoryName;
  final String currencyCode;
  final DateTime periodStart;
  final DateTime periodEnd;
  final Decimal budgetAmount;
  final Decimal spentAmount;
  final Decimal remainingAmount;
  final Decimal utilizationPercentage;

  bool get isOverBudget => spentAmount > budgetAmount;
}
