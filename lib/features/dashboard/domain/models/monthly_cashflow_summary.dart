import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/utils/month_period.dart';

/// Aggregated monthly income, expense, and net cashflow in base currency,
/// sourced from `public.v_monthly_cashflow`.
///
/// Transfers and balance adjustments are strictly excluded by the database view.
final class MonthlyCashflowSummary {
  const MonthlyCashflowSummary({
    required this.periodMonth,
    required this.totalIncome,
    required this.totalExpense,
    required this.netCashflow,
  });

  factory MonthlyCashflowSummary.zero(MonthPeriod periodMonth) {
    return MonthlyCashflowSummary(
      periodMonth: periodMonth,
      totalIncome: Decimal.zero,
      totalExpense: Decimal.zero,
      netCashflow: Decimal.zero,
    );
  }

  final MonthPeriod periodMonth;
  final Decimal totalIncome;
  final Decimal totalExpense;
  final Decimal netCashflow;
}
