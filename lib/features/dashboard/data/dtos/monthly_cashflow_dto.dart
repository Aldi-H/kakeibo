import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/utils/decimal_parser.dart';
import 'package:kakeibo/core/utils/month_period.dart';
import 'package:kakeibo/features/dashboard/domain/models/monthly_cashflow_summary.dart';

/// DTO mapping a row from `public.v_monthly_cashflow`.
final class MonthlyCashflowDto {
  const MonthlyCashflowDto({
    required this.periodMonth,
    required this.totalIncome,
    required this.totalExpense,
    required this.netCashflow,
  });

  factory MonthlyCashflowDto.fromJson(Map<String, dynamic> json) {
    return MonthlyCashflowDto(
      periodMonth: MonthPeriod.parseIsoDate(json['period_month'] as String),
      totalIncome: DecimalParser.parse(
        json['total_income'],
        fallback: Decimal.zero,
      ),
      totalExpense: DecimalParser.parse(
        json['total_expense'],
        fallback: Decimal.zero,
      ),
      netCashflow: DecimalParser.parse(
        json['net_cashflow'],
        fallback: Decimal.zero,
      ),
    );
  }

  final MonthPeriod periodMonth;
  final Decimal totalIncome;
  final Decimal totalExpense;
  final Decimal netCashflow;

  MonthlyCashflowSummary toDomain() {
    return MonthlyCashflowSummary(
      periodMonth: periodMonth,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      netCashflow: netCashflow,
    );
  }
}
