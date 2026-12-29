import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/core/utils/month_period.dart';
import 'package:kakeibo/features/dashboard/data/repositories/mock_dashboard_repository.dart';
import 'package:kakeibo/features/dashboard/domain/logic/dashboard_calculator.dart';

void main() {
  const fixedMonth = MonthPeriod(2026, 12);
  const repository = MockDashboardRepository(referenceMonth: fixedMonth);
  const calculator = DashboardCalculator();

  group('MockDashboardRepository', () {
    test('produces exact balanced PROJECT_CONTEXT.md totals for current month', () async {
      final raw = await repository.fetchDashboardData(month: fixedMonth);
      final summary = calculator.calculate(
        rawData: raw,
        selectedMonth: fixedMonth,
      );

      expect(summary.totalLiquidAssets, Decimal.parse('62225000'));
      expect(summary.totalInvestmentValue, Decimal.parse('79340000'));
      expect(summary.totalCreditCardLiabilities, Decimal.parse('9370000'));
      expect(summary.totalNetWorth, Decimal.parse('132195000'));
      expect(summary.hasUnconvertedBalances, isFalse);

      expect(
        summary.currentMonthCashflow.totalExpense,
        Decimal.parse('10750000'),
      );
      expect(summary.totalCategorySpending, Decimal.parse('10750000'));
      expect(
        summary.currentMonthCashflow.netCashflow,
        Decimal.parse('13750000'),
      );

      final spendingNames =
          summary.categorySpending.map((e) => e.categoryName).toSet();
      final budgetNames =
          summary.budgetProgress.map((e) => e.categoryName).toSet();

      expect(spendingNames, containsAll(['Gundam / Gunpla', 'Books', 'Parking']));
      expect(
        budgetNames.intersection({
          'Gundam / Gunpla',
          'Books',
          'Parking',
          'Public Transportation',
        }),
        isEmpty,
      );
      expect(summary.overBudgetCount, 1);
    });

    test('produces consistent category and cashflow totals for previous months', () async {
      final m1 = fixedMonth.previous;
      final rawM1 = await repository.fetchDashboardData(month: m1);
      final summaryM1 = calculator.calculate(rawData: rawM1, selectedMonth: m1);
      expect(summaryM1.currentMonthCashflow.totalExpense, Decimal.parse('11400000'));
      expect(summaryM1.totalCategorySpending, Decimal.parse('11400000'));

      final m2 = m1.previous;
      final rawM2 = await repository.fetchDashboardData(month: m2);
      final summaryM2 = calculator.calculate(rawData: rawM2, selectedMonth: m2);
      expect(summaryM2.currentMonthCashflow.totalExpense, Decimal.parse('9850000'));
      expect(summaryM2.totalCategorySpending, Decimal.parse('9850000'));
    });
  });
}
