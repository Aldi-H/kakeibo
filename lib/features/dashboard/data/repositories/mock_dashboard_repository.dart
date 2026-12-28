import 'package:decimal/decimal.dart';
import 'package:kakeibo/core/utils/month_period.dart';
import 'package:kakeibo/features/dashboard/domain/models/account_balance_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/budget_progress_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/category_spending_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/credit_card_overview.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:kakeibo/features/dashboard/domain/models/investment_holding_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/monthly_cashflow_summary.dart';
import 'package:kakeibo/features/dashboard/domain/repositories/dashboard_repository.dart';

/// In-memory mockup [DashboardRepository] grounded in `PROJECT_CONTEXT.md` for
/// debug UI preview without mutating Supabase Cloud.
final class MockDashboardRepository implements DashboardRepository {
  const MockDashboardRepository({this.referenceMonth});

  /// Anchor month for generated cashflow, spending, and budget data.
  /// Defaults to [MonthPeriod.current] when omitted.
  final MonthPeriod? referenceMonth;

  static const String _baseCurrency = 'IDR';
  static final Decimal _usdToIdrRate = Decimal.parse('16200');
  static final Decimal _jpyToIdrRate = Decimal.parse('105');

  @override
  Future<DashboardRawData> fetchDashboardData({
    required MonthPeriod month,
  }) async {
    final m0 = referenceMonth ?? MonthPeriod.current();
    final m1 = m0.previous;
    final m2 = m1.previous;
    final rateTimestamp = DateTime.utc(m0.year, m0.month, 25, 9, 0);

    return DashboardRawData(
      userFullName: null,
      baseCurrency: _baseCurrency,
      accounts: _buildAccounts(rateTimestamp),
      creditCards: _buildCreditCards(),
      monthlyCashflows: _buildMonthlyCashflows(m0: m0, m1: m1, m2: m2),
      categorySpending: _buildCategorySpending(month: month, m0: m0, m1: m1, m2: m2),
      investmentHoldings: _buildInvestmentHoldings(rateTimestamp),
      budgetProgress: _buildBudgetProgress(month: month, m0: m0, m1: m1, m2: m2),
    );
  }

  List<AccountBalanceItem> _buildAccounts(DateTime rateTimestamp) {
    return [
      AccountBalanceItem(
        id: 'mock-acc-bca',
        name: 'BCA Main',
        accountType: AccountType.bank,
        currencyCode: 'IDR',
        baseCurrency: _baseCurrency,
        openingBalance: Decimal.parse('20000000'),
        currentBalance: Decimal.parse('28500000'),
        signedNetWorthBalance: Decimal.parse('28500000'),
        latestExchangeRate: Decimal.one,
        estimatedBaseBalance: Decimal.parse('28500000'),
        estimatedBaseNetWorthBalance: Decimal.parse('28500000'),
        isActive: true,
      ),
      AccountBalanceItem(
        id: 'mock-acc-jago',
        name: 'Bank Jago',
        accountType: AccountType.bank,
        currencyCode: 'IDR',
        baseCurrency: _baseCurrency,
        openingBalance: Decimal.parse('10000000'),
        currentBalance: Decimal.parse('14250000'),
        signedNetWorthBalance: Decimal.parse('14250000'),
        latestExchangeRate: Decimal.one,
        estimatedBaseBalance: Decimal.parse('14250000'),
        estimatedBaseNetWorthBalance: Decimal.parse('14250000'),
        isActive: true,
      ),
      AccountBalanceItem(
        id: 'mock-acc-bri',
        name: 'BRI Savings',
        accountType: AccountType.bank,
        currencyCode: 'IDR',
        baseCurrency: _baseCurrency,
        openingBalance: Decimal.parse('8000000'),
        currentBalance: Decimal.parse('9750000'),
        signedNetWorthBalance: Decimal.parse('9750000'),
        latestExchangeRate: Decimal.one,
        estimatedBaseBalance: Decimal.parse('9750000'),
        estimatedBaseNetWorthBalance: Decimal.parse('9750000'),
        isActive: true,
      ),
      AccountBalanceItem(
        id: 'mock-acc-bca-usd',
        name: 'BCA USD Account',
        accountType: AccountType.bank,
        currencyCode: 'USD',
        baseCurrency: _baseCurrency,
        openingBalance: Decimal.parse('300.00'),
        currentBalance: Decimal.parse('450.00'),
        signedNetWorthBalance: Decimal.parse('450.00'),
        latestExchangeRate: _usdToIdrRate,
        rateEffectiveAt: rateTimestamp,
        estimatedBaseBalance: Decimal.parse('7290000'),
        estimatedBaseNetWorthBalance: Decimal.parse('7290000'),
        isActive: true,
      ),
      AccountBalanceItem(
        id: 'mock-acc-cash-idr',
        name: 'Cash Wallet',
        accountType: AccountType.cash,
        currencyCode: 'IDR',
        baseCurrency: _baseCurrency,
        openingBalance: Decimal.parse('500000'),
        currentBalance: Decimal.parse('860000'),
        signedNetWorthBalance: Decimal.parse('860000'),
        latestExchangeRate: Decimal.one,
        estimatedBaseBalance: Decimal.parse('860000'),
        estimatedBaseNetWorthBalance: Decimal.parse('860000'),
        isActive: true,
      ),
      AccountBalanceItem(
        id: 'mock-acc-cash-jpy',
        name: 'JPY Cash (Travel)',
        accountType: AccountType.cash,
        currencyCode: 'JPY',
        baseCurrency: _baseCurrency,
        openingBalance: Decimal.parse('25000'),
        currentBalance: Decimal.parse('15000'),
        signedNetWorthBalance: Decimal.parse('15000'),
        latestExchangeRate: _jpyToIdrRate,
        rateEffectiveAt: rateTimestamp,
        estimatedBaseBalance: Decimal.parse('1575000'),
        estimatedBaseNetWorthBalance: Decimal.parse('1575000'),
        isActive: true,
      ),
      AccountBalanceItem(
        id: 'mock-acc-cc-bca',
        name: 'BCA Everyday Card',
        accountType: AccountType.creditCard,
        currencyCode: 'IDR',
        baseCurrency: _baseCurrency,
        openingBalance: Decimal.parse('1200000'),
        currentBalance: Decimal.parse('3450000'),
        signedNetWorthBalance: Decimal.parse('-3450000'),
        latestExchangeRate: Decimal.one,
        estimatedBaseBalance: Decimal.parse('3450000'),
        estimatedBaseNetWorthBalance: Decimal.parse('-3450000'),
        isActive: true,
      ),
      AccountBalanceItem(
        id: 'mock-acc-cc-bri',
        name: 'BRI Touch Visa',
        accountType: AccountType.creditCard,
        currencyCode: 'IDR',
        baseCurrency: _baseCurrency,
        openingBalance: Decimal.parse('2000000'),
        currentBalance: Decimal.parse('5920000'),
        signedNetWorthBalance: Decimal.parse('-5920000'),
        latestExchangeRate: Decimal.one,
        estimatedBaseBalance: Decimal.parse('5920000'),
        estimatedBaseNetWorthBalance: Decimal.parse('-5920000'),
        isActive: true,
      ),
    ];
  }

  List<CreditCardOverview> _buildCreditCards() {
    return [
      CreditCardOverview(
        creditCardId: 'mock-cc-bca',
        accountId: 'mock-acc-cc-bca',
        cardName: 'BCA Everyday Card',
        currencyCode: 'IDR',
        creditLimit: Decimal.parse('15000000'),
        initialOutstandingBalance: Decimal.parse('1200000'),
        currentOutstandingBalance: Decimal.parse('3450000'),
        availableCredit: Decimal.parse('11550000'),
        utilizationPercentage: Decimal.parse('23.0'),
        billingDay: 20,
        dueDay: 5,
        isActive: true,
      ),
      CreditCardOverview(
        creditCardId: 'mock-cc-bri',
        accountId: 'mock-acc-cc-bri',
        cardName: 'BRI Touch Visa',
        currencyCode: 'IDR',
        creditLimit: Decimal.parse('8000000'),
        initialOutstandingBalance: Decimal.parse('2000000'),
        currentOutstandingBalance: Decimal.parse('5920000'),
        availableCredit: Decimal.parse('2080000'),
        utilizationPercentage: Decimal.parse('74.0'),
        billingDay: 1,
        dueDay: 18,
        isActive: true,
      ),
    ];
  }

  List<InvestmentHoldingItem> _buildInvestmentHoldings(DateTime rateTimestamp) {
    return [
      InvestmentHoldingItem(
        holdingId: 'mock-hold-smmf',
        investmentId: 'mock-inv-smmf',
        name: 'Sucorinvest Money Market Fund',
        assetType: InvestmentAssetType.mutualFund,
        ticker: 'SMMF',
        quantity: Decimal.parse('18420.5'),
        currentValue: Decimal.parse('24500000'),
        currencyCode: 'IDR',
        baseCurrency: _baseCurrency,
        latestExchangeRate: Decimal.one,
        estimatedBaseValue: Decimal.parse('24500000'),
        updatedAt: rateTimestamp,
      ),
      InvestmentHoldingItem(
        holdingId: 'mock-hold-voo',
        investmentId: 'mock-inv-voo',
        name: 'S&P 500 Index ETF',
        assetType: InvestmentAssetType.stock,
        ticker: 'VOO',
        quantity: Decimal.parse('2.35'),
        currentValue: Decimal.parse('1250.00'),
        currencyCode: 'USD',
        baseCurrency: _baseCurrency,
        latestExchangeRate: _usdToIdrRate,
        rateEffectiveAt: rateTimestamp,
        estimatedBaseValue: Decimal.parse('20250000'),
        updatedAt: rateTimestamp,
      ),
      InvestmentHoldingItem(
        holdingId: 'mock-hold-ori027',
        investmentId: 'mock-inv-ori027',
        name: 'ORI027 Retail Bond',
        assetType: InvestmentAssetType.bond,
        ticker: 'ORI027',
        quantity: Decimal.parse('15'),
        currentValue: Decimal.parse('15000000'),
        currencyCode: 'IDR',
        baseCurrency: _baseCurrency,
        latestExchangeRate: Decimal.one,
        estimatedBaseValue: Decimal.parse('15000000'),
        updatedAt: rateTimestamp,
      ),
      InvestmentHoldingItem(
        holdingId: 'mock-hold-bbca',
        investmentId: 'mock-inv-bbca',
        name: 'Bank Central Asia',
        assetType: InvestmentAssetType.stock,
        ticker: 'BBCA',
        lots: Decimal.parse('12'),
        currentValue: Decimal.parse('12150000'),
        currencyCode: 'IDR',
        baseCurrency: _baseCurrency,
        latestExchangeRate: Decimal.one,
        estimatedBaseValue: Decimal.parse('12150000'),
        updatedAt: rateTimestamp,
      ),
      InvestmentHoldingItem(
        holdingId: 'mock-hold-bbri',
        investmentId: 'mock-inv-bbri',
        name: 'Bank Rakyat Indonesia',
        assetType: InvestmentAssetType.stock,
        ticker: 'BBRI',
        lots: Decimal.parse('15.5'),
        currentValue: Decimal.parse('7440000'),
        currencyCode: 'IDR',
        baseCurrency: _baseCurrency,
        latestExchangeRate: Decimal.one,
        estimatedBaseValue: Decimal.parse('7440000'),
        updatedAt: rateTimestamp,
      ),
    ];
  }

  List<MonthlyCashflowSummary> _buildMonthlyCashflows({
    required MonthPeriod m0,
    required MonthPeriod m1,
    required MonthPeriod m2,
  }) {
    final rows = <MonthlyCashflowSummary>[
      MonthlyCashflowSummary(
        periodMonth: m0,
        totalIncome: Decimal.parse('24500000'),
        totalExpense: Decimal.parse('10750000'),
        netCashflow: Decimal.parse('13750000'),
      ),
      MonthlyCashflowSummary(
        periodMonth: m1,
        totalIncome: Decimal.parse('19500000'),
        totalExpense: Decimal.parse('11400000'),
        netCashflow: Decimal.parse('8100000'),
      ),
      MonthlyCashflowSummary(
        periodMonth: m2,
        totalIncome: Decimal.parse('19500000'),
        totalExpense: Decimal.parse('9850000'),
        netCashflow: Decimal.parse('9650000'),
      ),
    ];

    if (m2.year == m0.year) {
      for (var monthNum = m2.month - 1; monthNum >= 1; monthNum--) {
        rows.add(
          MonthlyCashflowSummary(
            periodMonth: MonthPeriod(m0.year, monthNum),
            totalIncome: Decimal.parse('19000000'),
            totalExpense: Decimal.parse('9500000'),
            netCashflow: Decimal.parse('9500000'),
          ),
        );
      }
    }

    return rows;
  }

  List<CategorySpendingItem> _buildCategorySpending({
    required MonthPeriod month,
    required MonthPeriod m0,
    required MonthPeriod m1,
    required MonthPeriod m2,
  }) {
    if (month == m0) {
      return [
        _category('mock-cat-food', 'Food & Beverages', 24, '3450000'),
        _category('mock-cat-monthly', 'Monthly Expenses', 6, '2850000'),
        _category('mock-cat-shopping', 'Shopping', 5, '1650000'),
        _category('mock-cat-transport', 'Transportation', 14, '1120000'),
        _category('mock-cat-gunpla', 'Gundam / Gunpla', 2, '850000'),
        _category('mock-cat-books', 'Books', 3, '480000'),
        _category('mock-cat-parking', 'Parking', 18, '350000'),
      ];
    }

    if (month == m1) {
      return [
        _category('mock-cat-food', 'Food & Beverages', 26, '3800000'),
        _category('mock-cat-monthly', 'Monthly Expenses', 6, '2950000'),
        _category('mock-cat-shopping', 'Shopping', 6, '1850000'),
        _category('mock-cat-transport', 'Transportation', 15, '1250000'),
        _category('mock-cat-hobbies', 'Hobbies', 2, '780000'),
        _category('mock-cat-pubtrans', 'Public Transportation', 12, '420000'),
        _category('mock-cat-parking', 'Parking', 16, '350000'),
      ];
    }

    if (month == m2) {
      return [
        _category('mock-cat-food', 'Food & Beverages', 22, '3200000'),
        _category('mock-cat-monthly', 'Monthly Expenses', 5, '2850000'),
        _category('mock-cat-transport', 'Transportation', 14, '1350000'),
        _category('mock-cat-shopping', 'Shopping', 4, '1150000'),
        _category('mock-cat-education', 'Education', 2, '750000'),
        _category('mock-cat-books', 'Books', 2, '320000'),
        _category('mock-cat-parking', 'Parking', 11, '230000'),
      ];
    }

    return const [];
  }

  List<BudgetProgressItem> _buildBudgetProgress({
    required MonthPeriod month,
    required MonthPeriod m0,
    required MonthPeriod m1,
    required MonthPeriod m2,
  }) {
    if (month == m0) {
      return [
        _budget(
          id: 'mock-bud-m0-shopping',
          categoryId: 'mock-cat-shopping',
          categoryName: 'Shopping',
          month: month,
          budget: '1500000',
          spent: '1650000',
          remaining: '-150000',
          utilization: '110.0',
        ),
        _budget(
          id: 'mock-bud-m0-food',
          categoryId: 'mock-cat-food',
          categoryName: 'Food & Beverages',
          month: month,
          budget: '4000000',
          spent: '3450000',
          remaining: '550000',
          utilization: '86.3',
        ),
        _budget(
          id: 'mock-bud-m0-monthly',
          categoryId: 'mock-cat-monthly',
          categoryName: 'Monthly Expenses',
          month: month,
          budget: '3500000',
          spent: '2850000',
          remaining: '650000',
          utilization: '81.4',
        ),
        _budget(
          id: 'mock-bud-m0-transport',
          categoryId: 'mock-cat-transport',
          categoryName: 'Transportation',
          month: month,
          budget: '1600000',
          spent: '1120000',
          remaining: '480000',
          utilization: '70.0',
        ),
        _budget(
          id: 'mock-bud-m0-health',
          categoryId: 'mock-cat-health',
          categoryName: 'Healthcare',
          month: month,
          budget: '1000000',
          spent: '0',
          remaining: '1000000',
          utilization: '0.0',
        ),
      ];
    }

    if (month == m1) {
      return [
        _budget(
          id: 'mock-bud-m1-shopping',
          categoryId: 'mock-cat-shopping',
          categoryName: 'Shopping',
          month: month,
          budget: '1500000',
          spent: '1850000',
          remaining: '-350000',
          utilization: '123.3',
        ),
        _budget(
          id: 'mock-bud-m1-food',
          categoryId: 'mock-cat-food',
          categoryName: 'Food & Beverages',
          month: month,
          budget: '4000000',
          spent: '3800000',
          remaining: '200000',
          utilization: '95.0',
        ),
        _budget(
          id: 'mock-bud-m1-monthly',
          categoryId: 'mock-cat-monthly',
          categoryName: 'Monthly Expenses',
          month: month,
          budget: '3500000',
          spent: '2950000',
          remaining: '550000',
          utilization: '84.3',
        ),
        _budget(
          id: 'mock-bud-m1-transport',
          categoryId: 'mock-cat-transport',
          categoryName: 'Transportation',
          month: month,
          budget: '1600000',
          spent: '1250000',
          remaining: '350000',
          utilization: '78.1',
        ),
      ];
    }

    if (month == m2) {
      return [
        _budget(
          id: 'mock-bud-m2-transport',
          categoryId: 'mock-cat-transport',
          categoryName: 'Transportation',
          month: month,
          budget: '1600000',
          spent: '1350000',
          remaining: '250000',
          utilization: '84.4',
        ),
        _budget(
          id: 'mock-bud-m2-monthly',
          categoryId: 'mock-cat-monthly',
          categoryName: 'Monthly Expenses',
          month: month,
          budget: '3500000',
          spent: '2850000',
          remaining: '650000',
          utilization: '81.4',
        ),
        _budget(
          id: 'mock-bud-m2-food',
          categoryId: 'mock-cat-food',
          categoryName: 'Food & Beverages',
          month: month,
          budget: '4000000',
          spent: '3200000',
          remaining: '800000',
          utilization: '80.0',
        ),
        _budget(
          id: 'mock-bud-m2-shopping',
          categoryId: 'mock-cat-shopping',
          categoryName: 'Shopping',
          month: month,
          budget: '1500000',
          spent: '1150000',
          remaining: '350000',
          utilization: '76.7',
        ),
      ];
    }

    return const [];
  }

  CategorySpendingItem _category(
    String id,
    String name,
    int txCount,
    String totalSpent,
  ) {
    return CategorySpendingItem(
      categoryId: id,
      categoryName: name,
      transactionCount: txCount,
      totalSpent: Decimal.parse(totalSpent),
      sharePercentage: Decimal.zero,
    );
  }

  BudgetProgressItem _budget({
    required String id,
    required String categoryId,
    required String categoryName,
    required MonthPeriod month,
    required String budget,
    required String spent,
    required String remaining,
    required String utilization,
  }) {
    return BudgetProgressItem(
      budgetId: id,
      categoryId: categoryId,
      categoryName: categoryName,
      currencyCode: _baseCurrency,
      periodStart: month.firstDay,
      periodEnd: month.lastDay,
      budgetAmount: Decimal.parse(budget),
      spentAmount: Decimal.parse(spent),
      remainingAmount: Decimal.parse(remaining),
      utilizationPercentage: Decimal.parse(utilization),
    );
  }
}
