import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/utils/decimal_parser.dart';
import 'package:kakeibo/core/utils/month_period.dart';
import 'package:kakeibo/features/dashboard/domain/models/account_balance_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/budget_progress_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/credit_card_overview.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:kakeibo/features/dashboard/domain/models/investment_holding_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/month_comparison.dart';
import 'package:kakeibo/features/dashboard/domain/models/monthly_cashflow_summary.dart';

/// Pure, testable financial calculation engine for the Kakeibo Dashboard.
///
/// Uses exact [Decimal] arithmetic throughout to avoid floating-point drift.
final class DashboardCalculator {
  const DashboardCalculator();

  DashboardSummary calculate({
    required DashboardRawData rawData,
    required MonthPeriod selectedMonth,
  }) {
    final baseCurrency = rawData.baseCurrency.trim().isEmpty
        ? 'IDR'
        : rawData.baseCurrency.trim().toUpperCase();

    var totalBankAssets = Decimal.zero;
    var totalCashAssets = Decimal.zero;
    var totalCreditCardLiabilities = Decimal.zero;
    var totalInvestmentValue = Decimal.zero;
    var unconvertedAccountCount = 0;
    var unconvertedHoldingCount = 0;
    final unconvertedCurrencies = <String>{};

    final bankAndCashAccounts = <AccountBalanceItem>[];

    for (final account in rawData.accounts) {
      if (!account.isActive) {
        continue;
      }

      if (account.accountType != AccountType.creditCard) {
        bankAndCashAccounts.add(account);
      }

      final converted = account.estimatedBaseBalance;
      if (converted == null) {
        unconvertedAccountCount += 1;
        unconvertedCurrencies.add(account.currencyCode.toUpperCase());
        continue;
      }

      switch (account.accountType) {
        case AccountType.bank:
          totalBankAssets += converted;
        case AccountType.cash:
          totalCashAssets += converted;
        case AccountType.creditCard:
          // Positive-debt convention: currentBalance >= 0 is owed liability.
          totalCreditCardLiabilities += converted;
      }
    }

    bankAndCashAccounts.sort((a, b) {
      final typeCompare = a.accountType.index.compareTo(b.accountType.index);
      if (typeCompare != 0) {
        return typeCompare;
      }
      final aValue = a.estimatedBaseBalance ?? Decimal.zero;
      final bValue = b.estimatedBaseBalance ?? Decimal.zero;
      final valueCompare = bValue.compareTo(aValue);
      return valueCompare != 0 ? valueCompare : a.name.compareTo(b.name);
    });

    final creditCards = List<CreditCardOverview>.of(
      rawData.creditCards.where((card) => card.isActive),
    )..sort((a, b) {
        final debtCompare = b.currentOutstandingBalance.compareTo(
          a.currentOutstandingBalance,
        );
        return debtCompare != 0
            ? debtCompare
            : a.cardName.compareTo(b.cardName);
      });

    final totalsByAssetType = <InvestmentAssetType, Decimal>{};
    final countsByAssetType = <InvestmentAssetType, int>{};

    for (final holding in rawData.investmentHoldings) {
      final converted = holding.estimatedBaseValue;
      if (converted == null) {
        unconvertedHoldingCount += 1;
        unconvertedCurrencies.add(holding.currencyCode.toUpperCase());
        continue;
      }

      totalInvestmentValue += converted;
      totalsByAssetType[holding.assetType] =
          (totalsByAssetType[holding.assetType] ?? Decimal.zero) + converted;
      countsByAssetType[holding.assetType] =
          (countsByAssetType[holding.assetType] ?? 0) + 1;
    }

    final investmentHoldings = List<InvestmentHoldingItem>.of(
      rawData.investmentHoldings,
    )..sort((a, b) {
        final aValue = a.estimatedBaseValue ?? Decimal.zero;
        final bValue = b.estimatedBaseValue ?? Decimal.zero;
        final valueCompare = bValue.compareTo(aValue);
        return valueCompare != 0 ? valueCompare : a.name.compareTo(b.name);
      });

    final investmentAssetBreakdown = totalsByAssetType.entries
        .map(
          (entry) => AssetTypeAllocation(
            assetType: entry.key,
            totalBaseValue: entry.value,
            holdingCount: countsByAssetType[entry.key] ?? 0,
            sharePercentage:
                DecimalParser.percentage(
                  numerator: entry.value,
                  denominator: totalInvestmentValue,
                ) ??
                Decimal.zero,
          ),
        )
        .toList()
      ..sort((a, b) {
        final valueCompare = b.totalBaseValue.compareTo(a.totalBaseValue);
        return valueCompare != 0
            ? valueCompare
            : a.assetType.index.compareTo(b.assetType.index);
      });

    final totalLiquidAssets = totalBankAssets + totalCashAssets;
    final netCashAndBank = totalLiquidAssets - totalCreditCardLiabilities;
    final totalNetWorth =
        totalBankAssets +
        totalCashAssets +
        totalInvestmentValue -
        totalCreditCardLiabilities;

    final cashflowByMonth = <MonthPeriod, MonthlyCashflowSummary>{};
    var yearToDateIncome = Decimal.zero;
    var yearToDateExpense = Decimal.zero;
    var allTimeIncome = Decimal.zero;
    var allTimeExpense = Decimal.zero;

    for (final entry in rawData.monthlyCashflows) {
      cashflowByMonth[entry.periodMonth] = entry;
      allTimeIncome += entry.totalIncome;
      allTimeExpense += entry.totalExpense;
      if (entry.periodMonth.year == selectedMonth.year &&
          entry.periodMonth <= selectedMonth) {
        yearToDateIncome += entry.totalIncome;
        yearToDateExpense += entry.totalExpense;
      }
    }

    final currentMonthCashflow =
        cashflowByMonth[selectedMonth] ??
        MonthlyCashflowSummary.zero(selectedMonth);
    final previousMonth = selectedMonth.previous;
    final previousMonthCashflow =
        cashflowByMonth[previousMonth] ??
        MonthlyCashflowSummary.zero(previousMonth);

    final incomeDelta =
        currentMonthCashflow.totalIncome - previousMonthCashflow.totalIncome;
    final expenseDelta =
        currentMonthCashflow.totalExpense - previousMonthCashflow.totalExpense;
    final netCashflowDelta =
        currentMonthCashflow.netCashflow - previousMonthCashflow.netCashflow;

    final monthComparison = MonthComparison(
      currentMonth: currentMonthCashflow,
      previousMonth: previousMonthCashflow,
      incomeDelta: incomeDelta,
      incomeChangePercent: DecimalParser.percentage(
        numerator: incomeDelta,
        denominator: previousMonthCashflow.totalIncome,
      ),
      expenseDelta: expenseDelta,
      expenseChangePercent: DecimalParser.percentage(
        numerator: expenseDelta,
        denominator: previousMonthCashflow.totalExpense,
      ),
      netCashflowDelta: netCashflowDelta,
      netCashflowChangePercent: DecimalParser.percentage(
        numerator: netCashflowDelta,
        denominator: previousMonthCashflow.netCashflow.abs(),
      ),
    );

    final savingsRatePercent = currentMonthCashflow.totalIncome > Decimal.zero
        ? DecimalParser.percentage(
            numerator: currentMonthCashflow.netCashflow,
            denominator: currentMonthCashflow.totalIncome,
          )
        : null;

    var totalCategorySpending = Decimal.zero;
    for (final item in rawData.categorySpending) {
      totalCategorySpending += item.totalSpent;
    }

    final categorySpending = rawData.categorySpending
        .map(
          (item) => item.copyWith(
            sharePercentage:
                DecimalParser.percentage(
                  numerator: item.totalSpent,
                  denominator: totalCategorySpending,
                ) ??
                Decimal.zero,
          ),
        )
        .toList()
      ..sort((a, b) {
        final spentCompare = b.totalSpent.compareTo(a.totalSpent);
        return spentCompare != 0
            ? spentCompare
            : a.categoryName.compareTo(b.categoryName);
      });

    final budgetProgress = List<BudgetProgressItem>.of(rawData.budgetProgress)
      ..sort((a, b) {
        final utilCompare = b.utilizationPercentage.compareTo(
          a.utilizationPercentage,
        );
        return utilCompare != 0
            ? utilCompare
            : a.categoryName.compareTo(b.categoryName);
      });

    final overBudgetCount =
        budgetProgress.where((budget) => budget.isOverBudget).length;

    return DashboardSummary(
      userFullName: rawData.userFullName,
      baseCurrency: baseCurrency,
      selectedMonth: selectedMonth,
      totalNetWorth: totalNetWorth,
      totalBankAssets: totalBankAssets,
      totalCashAssets: totalCashAssets,
      totalLiquidAssets: totalLiquidAssets,
      totalCreditCardLiabilities: totalCreditCardLiabilities,
      netCashAndBank: netCashAndBank,
      totalInvestmentValue: totalInvestmentValue,
      unconvertedAccountCount: unconvertedAccountCount,
      unconvertedHoldingCount: unconvertedHoldingCount,
      unconvertedCurrencies: Set.unmodifiable(unconvertedCurrencies),
      currentMonthCashflow: currentMonthCashflow,
      previousMonthCashflow: previousMonthCashflow,
      monthComparison: monthComparison,
      savingsRatePercent: savingsRatePercent,
      yearToDateIncome: yearToDateIncome,
      yearToDateExpense: yearToDateExpense,
      allTimeIncome: allTimeIncome,
      allTimeExpense: allTimeExpense,
      bankAndCashAccounts: List.unmodifiable(bankAndCashAccounts),
      creditCards: List.unmodifiable(creditCards),
      categorySpending: List.unmodifiable(categorySpending),
      totalCategorySpending: totalCategorySpending,
      investmentHoldings: List.unmodifiable(investmentHoldings),
      investmentAssetBreakdown: List.unmodifiable(investmentAssetBreakdown),
      budgetProgress: List.unmodifiable(budgetProgress),
      overBudgetCount: overBudgetCount,
    );
  }
}
