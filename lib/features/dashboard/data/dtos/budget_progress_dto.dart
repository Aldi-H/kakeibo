import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/utils/decimal_parser.dart';
import 'package:kakeibo/features/dashboard/domain/models/budget_progress_item.dart';

/// DTO mapping a row from `public.v_budget_progress`.
final class BudgetProgressDto {
  const BudgetProgressDto({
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

  factory BudgetProgressDto.fromJson(Map<String, dynamic> json) {
    return BudgetProgressDto(
      budgetId: json['budget_id'] as String,
      categoryId: json['category_id'] as String,
      categoryName: json['category_name'] as String,
      currencyCode: (json['currency_code'] as String).toUpperCase(),
      periodStart: DateTime.parse(json['period_start'] as String),
      periodEnd: DateTime.parse(json['period_end'] as String),
      budgetAmount: DecimalParser.parse(
        json['budget_amount'],
        fallback: Decimal.zero,
      ),
      spentAmount: DecimalParser.parse(
        json['spent_amount'],
        fallback: Decimal.zero,
      ),
      remainingAmount: DecimalParser.parse(
        json['remaining_amount'],
        fallback: Decimal.zero,
      ),
      utilizationPercentage: DecimalParser.parse(
        json['utilization_percentage'],
        fallback: Decimal.zero,
      ),
    );
  }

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

  BudgetProgressItem toDomain() {
    return BudgetProgressItem(
      budgetId: budgetId,
      categoryId: categoryId,
      categoryName: categoryName,
      currencyCode: currencyCode,
      periodStart: periodStart,
      periodEnd: periodEnd,
      budgetAmount: budgetAmount,
      spentAmount: spentAmount,
      remainingAmount: remainingAmount,
      utilizationPercentage: utilizationPercentage,
    );
  }
}
