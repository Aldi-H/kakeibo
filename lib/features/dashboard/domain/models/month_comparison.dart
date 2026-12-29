import 'package:decimal/decimal.dart';
import 'package:kakeibo/features/dashboard/domain/models/monthly_cashflow_summary.dart';

/// Month-over-month comparison between the selected month and the prior month.
final class MonthComparison {
  const MonthComparison({
    required this.currentMonth,
    required this.previousMonth,
    required this.incomeDelta,
    required this.incomeChangePercent,
    required this.expenseDelta,
    required this.expenseChangePercent,
    required this.netCashflowDelta,
    required this.netCashflowChangePercent,
  });

  final MonthlyCashflowSummary currentMonth;
  final MonthlyCashflowSummary previousMonth;
  final Decimal incomeDelta;
  final Decimal? incomeChangePercent;
  final Decimal expenseDelta;
  final Decimal? expenseChangePercent;
  final Decimal netCashflowDelta;
  final Decimal? netCashflowChangePercent;
}
