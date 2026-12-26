import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/core/utils/month_period.dart';
import 'package:kakeibo/features/dashboard/domain/logic/dashboard_calculator.dart';
import 'package:kakeibo/features/dashboard/domain/models/account_balance_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/budget_progress_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/category_spending_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:kakeibo/features/dashboard/domain/models/investment_holding_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/monthly_cashflow_summary.dart';

void main() {
  const calculator = DashboardCalculator();
  const dec2026 = MonthPeriod(2026, 12);
  const nov2026 = MonthPeriod(2026, 11);

  group('DashboardCalculator', () {
    test('computes net worth subtracting positive-debt credit card liabilities', () {
      final raw = DashboardRawData(
        userFullName: 'Aldi',
        baseCurrency: 'IDR',
        accounts: [
          AccountBalanceItem(
            id: 'bank-1',
            name: 'BCA Main',
            accountType: AccountType.bank,
            currencyCode: 'IDR',
            baseCurrency: 'IDR',
            openingBalance: Decimal.zero,
            currentBalance: Decimal.parse('10000000'),
            signedNetWorthBalance: Decimal.parse('10000000'),
            estimatedBaseBalance: Decimal.parse('10000000'),
            estimatedBaseNetWorthBalance: Decimal.parse('10000000'),
            isActive: true,
          ),
          AccountBalanceItem(
            id: 'cash-1',
            name: 'Wallet Cash',
            accountType: AccountType.cash,
            currencyCode: 'IDR',
            baseCurrency: 'IDR',
            openingBalance: Decimal.zero,
            currentBalance: Decimal.parse('500000'),
            signedNetWorthBalance: Decimal.parse('500000'),
            estimatedBaseBalance: Decimal.parse('500000'),
            estimatedBaseNetWorthBalance: Decimal.parse('500000'),
            isActive: true,
          ),
          AccountBalanceItem(
            id: 'cc-1',
            name: 'BCA Credit Card',
            accountType: AccountType.creditCard,
            currencyCode: 'IDR',
            baseCurrency: 'IDR',
            openingBalance: Decimal.zero,
            currentBalance: Decimal.parse('1500000'),
            signedNetWorthBalance: Decimal.parse('-1500000'),
            estimatedBaseBalance: Decimal.parse('1500000'),
            estimatedBaseNetWorthBalance: Decimal.parse('-1500000'),
            isActive: true,
          ),
        ],
        creditCards: const [],
        monthlyCashflows: const [],
        categorySpending: const [],
        investmentHoldings: [
          InvestmentHoldingItem(
            holdingId: 'h-1',
            investmentId: 'i-1',
            name: 'BBCA',
            assetType: InvestmentAssetType.stock,
            ticker: 'BBCA',
            lots: Decimal.parse('2.5000'),
            currentValue: Decimal.parse('2500000'),
            currencyCode: 'IDR',
            baseCurrency: 'IDR',
            estimatedBaseValue: Decimal.parse('2500000'),
            updatedAt: DateTime.utc(2026, 12, 20),
          ),
        ],
        budgetProgress: const [],
      );

      final summary = calculator.calculate(
        rawData: raw,
        selectedMonth: dec2026,
      );

      expect(summary.totalBankAssets, Decimal.parse('10000000'));
      expect(summary.totalCashAssets, Decimal.parse('500000'));
      expect(summary.totalLiquidAssets, Decimal.parse('10500000'));
      expect(summary.totalCreditCardLiabilities, Decimal.parse('1500000'));
      expect(summary.netCashAndBank, Decimal.parse('9000000'));
      expect(summary.totalInvestmentValue, Decimal.parse('2500000'));
      // 10,000,000 + 500,000 + 2,500,000 - 1,500,000 = 11,500,000
      expect(summary.totalNetWorth, Decimal.parse('11500000'));
      expect(summary.hasUnconvertedBalances, isFalse);
    });

    test('tracks unconverted foreign accounts and holdings with missing FX rates', () {
      final raw = DashboardRawData(
        baseCurrency: 'IDR',
        accounts: [
          AccountBalanceItem(
            id: 'usd-1',
            name: 'USD Account',
            accountType: AccountType.bank,
            currencyCode: 'USD',
            baseCurrency: 'IDR',
            openingBalance: Decimal.zero,
            currentBalance: Decimal.parse('1000'),
            signedNetWorthBalance: Decimal.parse('1000'),
            estimatedBaseBalance: null,
            estimatedBaseNetWorthBalance: null,
            isActive: true,
          ),
        ],
        creditCards: const [],
        monthlyCashflows: const [],
        categorySpending: const [],
        investmentHoldings: [
          InvestmentHoldingItem(
            holdingId: 'h-jpy',
            investmentId: 'i-jpy',
            name: 'JP Bond',
            assetType: InvestmentAssetType.bond,
            currentValue: Decimal.parse('50000'),
            currencyCode: 'JPY',
            baseCurrency: 'IDR',
            estimatedBaseValue: null,
            updatedAt: DateTime.utc(2026, 12, 1),
          ),
        ],
        budgetProgress: const [],
      );

      final summary = calculator.calculate(
        rawData: raw,
        selectedMonth: dec2026,
      );

      expect(summary.hasUnconvertedBalances, isTrue);
      expect(summary.unconvertedAccountCount, 1);
      expect(summary.unconvertedHoldingCount, 1);
      expect(summary.unconvertedCurrencies, {'USD', 'JPY'});
      expect(summary.totalNetWorth, Decimal.zero);
    });

    test('computes month-over-month deltas, negative recovery, and savings rate', () {
      final raw = DashboardRawData(
        baseCurrency: 'IDR',
        accounts: const [],
        creditCards: const [],
        monthlyCashflows: [
          MonthlyCashflowSummary(
            periodMonth: const MonthPeriod(2026, 1),
            totalIncome: Decimal.parse('10000000'),
            totalExpense: Decimal.parse('5000000'),
            netCashflow: Decimal.parse('5000000'),
          ),
          MonthlyCashflowSummary(
            periodMonth: nov2026,
            totalIncome: Decimal.zero,
            totalExpense: Decimal.parse('2000000'),
            netCashflow: Decimal.parse('-2000000'),
          ),
          MonthlyCashflowSummary(
            periodMonth: dec2026,
            totalIncome: Decimal.parse('3000000'),
            totalExpense: Decimal.parse('2000000'),
            netCashflow: Decimal.parse('1000000'),
          ),
        ],
        categorySpending: const [],
        investmentHoldings: const [],
        budgetProgress: const [],
      );

      final summary = calculator.calculate(
        rawData: raw,
        selectedMonth: dec2026,
      );

      expect(summary.monthComparison.incomeDelta, Decimal.parse('3000000'));
      expect(summary.monthComparison.incomeChangePercent, isNull);
      expect(summary.monthComparison.expenseDelta, Decimal.zero);
      expect(
        summary.monthComparison.expenseChangePercent,
        Decimal.parse('0.0'),
      );
      expect(
        summary.monthComparison.netCashflowDelta,
        Decimal.parse('3000000'),
      );
      // 3,000,000 / |-2,000,000| * 100 = +150.0%
      expect(
        summary.monthComparison.netCashflowChangePercent,
        Decimal.parse('150.0'),
      );
      // 1,000,000 / 3,000,000 * 100 = 33.3% (repeating fraction handled safely)
      expect(summary.savingsRatePercent, Decimal.parse('33.3'));
      expect(summary.yearToDateIncome, Decimal.parse('13000000'));
      expect(summary.yearToDateExpense, Decimal.parse('9000000'));
    });

    test('computes category spending shares, asset breakdown, and over-budget count', () {
      final raw = DashboardRawData(
        baseCurrency: 'IDR',
        accounts: const [],
        creditCards: const [],
        monthlyCashflows: const [],
        categorySpending: [
          CategorySpendingItem(
            categoryId: 'c1',
            categoryName: 'Transport',
            transactionCount: 2,
            totalSpent: Decimal.parse('100000'),
            sharePercentage: Decimal.zero,
          ),
          CategorySpendingItem(
            categoryId: 'c2',
            categoryName: 'Food',
            transactionCount: 5,
            totalSpent: Decimal.parse('200000'),
            sharePercentage: Decimal.zero,
          ),
        ],
        investmentHoldings: [
          InvestmentHoldingItem(
            holdingId: 'h1',
            investmentId: 'i1',
            name: 'Stock A',
            assetType: InvestmentAssetType.stock,
            lots: Decimal.parse('12.5000'),
            currentValue: Decimal.parse('1000000'),
            currencyCode: 'IDR',
            baseCurrency: 'IDR',
            estimatedBaseValue: Decimal.parse('1000000'),
            updatedAt: DateTime.utc(2026, 12, 1),
          ),
          InvestmentHoldingItem(
            holdingId: 'h2',
            investmentId: 'i2',
            name: 'Mutual Fund B',
            assetType: InvestmentAssetType.mutualFund,
            quantity: Decimal.parse('0.00452100'),
            currentValue: Decimal.parse('2000000'),
            currencyCode: 'IDR',
            baseCurrency: 'IDR',
            estimatedBaseValue: Decimal.parse('2000000'),
            updatedAt: DateTime.utc(2026, 12, 2),
          ),
        ],
        budgetProgress: [
          BudgetProgressItem(
            budgetId: 'b1',
            categoryId: 'c1',
            categoryName: 'Transport',
            currencyCode: 'IDR',
            periodStart: DateTime(2026, 12, 1),
            periodEnd: DateTime(2026, 12, 31),
            budgetAmount: Decimal.parse('500000'),
            spentAmount: Decimal.parse('250000'),
            remainingAmount: Decimal.parse('250000'),
            utilizationPercentage: Decimal.parse('50'),
          ),
          BudgetProgressItem(
            budgetId: 'b2',
            categoryId: 'c2',
            categoryName: 'Food',
            currencyCode: 'IDR',
            periodStart: DateTime(2026, 12, 1),
            periodEnd: DateTime(2026, 12, 31),
            budgetAmount: Decimal.parse('1000000'),
            spentAmount: Decimal.parse('1200000'),
            remainingAmount: Decimal.parse('-200000'),
            utilizationPercentage: Decimal.parse('120'),
          ),
        ],
      );

      final summary = calculator.calculate(
        rawData: raw,
        selectedMonth: dec2026,
      );

      expect(summary.totalCategorySpending, Decimal.parse('300000'));
      expect(summary.categorySpending.first.categoryName, 'Food');
      expect(
        summary.categorySpending.first.sharePercentage,
        Decimal.parse('66.7'),
      );
      expect(
        summary.categorySpending.last.sharePercentage,
        Decimal.parse('33.3'),
      );

      expect(
        summary.investmentAssetBreakdown.first.assetType,
        InvestmentAssetType.mutualFund,
      );
      expect(
        summary.investmentAssetBreakdown.first.sharePercentage,
        Decimal.parse('66.7'),
      );
      expect(
        summary.investmentHoldings
            .firstWhere((h) => h.holdingId == 'h1')
            .lots,
        Decimal.parse('12.5000'),
      );

      expect(summary.budgetProgress.first.categoryName, 'Food');
      expect(summary.overBudgetCount, 1);
    });

    test('handles a brand-new empty user payload cleanly', () {
      const raw = DashboardRawData(
        accounts: [],
        creditCards: [],
        monthlyCashflows: [],
        categorySpending: [],
        investmentHoldings: [],
        budgetProgress: [],
      );

      final summary = calculator.calculate(
        rawData: raw,
        selectedMonth: dec2026,
      );

      expect(summary.totalNetWorth, Decimal.zero);
      expect(summary.savingsRatePercent, isNull);
      expect(summary.monthComparison.incomeChangePercent, isNull);
      expect(summary.overBudgetCount, 0);
      expect(summary.hasUnconvertedBalances, isFalse);
    });
  });
}
