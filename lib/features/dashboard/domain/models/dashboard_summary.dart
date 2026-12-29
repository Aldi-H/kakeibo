import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/utils/month_period.dart';
import 'package:kakeibo/features/dashboard/domain/models/account_balance_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/budget_progress_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/category_spending_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/credit_card_overview.dart';
import 'package:kakeibo/features/dashboard/domain/models/investment_holding_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/month_comparison.dart';
import 'package:kakeibo/features/dashboard/domain/models/monthly_cashflow_summary.dart';

/// Raw dashboard data returned by the repository before domain aggregation.
final class DashboardRawData {
  const DashboardRawData({
    this.userFullName,
    this.baseCurrency = 'IDR',
    required this.accounts,
    required this.creditCards,
    required this.monthlyCashflows,
    required this.categorySpending,
    required this.investmentHoldings,
    required this.budgetProgress,
  });

  final String? userFullName;
  final String baseCurrency;
  final List<AccountBalanceItem> accounts;
  final List<CreditCardOverview> creditCards;
  final List<MonthlyCashflowSummary> monthlyCashflows;
  final List<CategorySpendingItem> categorySpending;
  final List<InvestmentHoldingItem> investmentHoldings;
  final List<BudgetProgressItem> budgetProgress;
}

/// Fully computed immutable view model for the Kakeibo Dashboard screen.
final class DashboardSummary {
  const DashboardSummary({
    required this.userFullName,
    required this.baseCurrency,
    required this.selectedMonth,
    required this.totalNetWorth,
    required this.totalBankAssets,
    required this.totalCashAssets,
    required this.totalLiquidAssets,
    required this.totalCreditCardLiabilities,
    required this.netCashAndBank,
    required this.totalInvestmentValue,
    required this.unconvertedAccountCount,
    required this.unconvertedHoldingCount,
    required this.unconvertedCurrencies,
    required this.currentMonthCashflow,
    required this.previousMonthCashflow,
    required this.monthComparison,
    required this.savingsRatePercent,
    required this.yearToDateIncome,
    required this.yearToDateExpense,
    required this.allTimeIncome,
    required this.allTimeExpense,
    required this.bankAndCashAccounts,
    required this.creditCards,
    required this.categorySpending,
    required this.totalCategorySpending,
    required this.investmentHoldings,
    required this.investmentAssetBreakdown,
    required this.budgetProgress,
    required this.overBudgetCount,
  });

  final String? userFullName;
  final String baseCurrency;
  final MonthPeriod selectedMonth;
  final Decimal totalNetWorth;
  final Decimal totalBankAssets;
  final Decimal totalCashAssets;
  final Decimal totalLiquidAssets;
  final Decimal totalCreditCardLiabilities;
  final Decimal netCashAndBank;
  final Decimal totalInvestmentValue;
  final int unconvertedAccountCount;
  final int unconvertedHoldingCount;
  final Set<String> unconvertedCurrencies;
  final MonthlyCashflowSummary currentMonthCashflow;
  final MonthlyCashflowSummary previousMonthCashflow;
  final MonthComparison monthComparison;
  final Decimal? savingsRatePercent;
  final Decimal yearToDateIncome;
  final Decimal yearToDateExpense;
  final Decimal allTimeIncome;
  final Decimal allTimeExpense;
  final List<AccountBalanceItem> bankAndCashAccounts;
  final List<CreditCardOverview> creditCards;
  final List<CategorySpendingItem> categorySpending;
  final Decimal totalCategorySpending;
  final List<InvestmentHoldingItem> investmentHoldings;
  final List<AssetTypeAllocation> investmentAssetBreakdown;
  final List<BudgetProgressItem> budgetProgress;
  final int overBudgetCount;

  bool get hasUnconvertedBalances =>
      unconvertedAccountCount > 0 || unconvertedHoldingCount > 0;
}
