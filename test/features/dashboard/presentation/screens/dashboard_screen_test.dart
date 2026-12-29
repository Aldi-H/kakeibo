import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/core/exceptions/app_exception.dart';
import 'package:kakeibo/core/theme/app_theme.dart';
import 'package:kakeibo/core/utils/month_period.dart';
import 'package:kakeibo/features/auth/domain/models/auth_user.dart';
import 'package:kakeibo/features/auth/domain/repositories/auth_repository.dart';
import 'package:kakeibo/features/auth/presentation/providers/auth_providers.dart';
import 'package:kakeibo/features/dashboard/domain/models/account_balance_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/budget_progress_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/category_spending_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/credit_card_overview.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:kakeibo/features/dashboard/domain/models/investment_holding_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/monthly_cashflow_summary.dart';
import 'package:kakeibo/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:kakeibo/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:kakeibo/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this._user);

  final AuthUser? _user;
  final _controller = StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> authStateChanges() => _controller.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {}

  @override
  Future<AuthSignUpOutcome> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    return AuthSignUpOutcome.signedIn;
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {}

  @override
  Future<void> signOut() async {}

  Future<void> dispose() => _controller.close();
}

class _FakeDashboardRepository implements DashboardRepository {
  _FakeDashboardRepository(this._handler);

  final Future<DashboardRawData> Function(MonthPeriod month) _handler;
  final List<MonthPeriod> requestedMonths = [];

  @override
  Future<DashboardRawData> fetchDashboardData({required MonthPeriod month}) {
    requestedMonths.add(month);
    return _handler(month);
  }
}

DashboardRawData _sampleRawData() {
  return DashboardRawData(
    userFullName: 'Aldi',
    baseCurrency: 'IDR',
    accounts: [
      AccountBalanceItem(
        id: 'acc-bca',
        name: 'BCA Main',
        accountType: AccountType.bank,
        currencyCode: 'IDR',
        baseCurrency: 'IDR',
        openingBalance: Decimal.zero,
        currentBalance: Decimal.parse('15000000'),
        signedNetWorthBalance: Decimal.parse('15000000'),
        estimatedBaseBalance: Decimal.parse('15000000'),
        estimatedBaseNetWorthBalance: Decimal.parse('15000000'),
        isActive: true,
      ),
      AccountBalanceItem(
        id: 'acc-cash',
        name: 'Cash Wallet',
        accountType: AccountType.cash,
        currencyCode: 'IDR',
        baseCurrency: 'IDR',
        openingBalance: Decimal.zero,
        currentBalance: Decimal.parse('750000'),
        signedNetWorthBalance: Decimal.parse('750000'),
        estimatedBaseBalance: Decimal.parse('750000'),
        estimatedBaseNetWorthBalance: Decimal.parse('750000'),
        isActive: true,
      ),
      AccountBalanceItem(
        id: 'acc-cc',
        name: 'BCA Everyday Card',
        accountType: AccountType.creditCard,
        currencyCode: 'IDR',
        baseCurrency: 'IDR',
        openingBalance: Decimal.zero,
        currentBalance: Decimal.parse('1750000'),
        signedNetWorthBalance: Decimal.parse('-1750000'),
        estimatedBaseBalance: Decimal.parse('1750000'),
        estimatedBaseNetWorthBalance: Decimal.parse('-1750000'),
        isActive: true,
      ),
    ],
    creditCards: [
      CreditCardOverview(
        creditCardId: 'cc-1',
        accountId: 'acc-cc',
        cardName: 'BCA Everyday Card',
        currencyCode: 'IDR',
        creditLimit: Decimal.parse('10000000'),
        initialOutstandingBalance: Decimal.zero,
        currentOutstandingBalance: Decimal.parse('1750000'),
        availableCredit: Decimal.parse('8250000'),
        utilizationPercentage: Decimal.parse('17.5'),
        dueDay: 15,
        isActive: true,
      ),
    ],
    monthlyCashflows: [
      MonthlyCashflowSummary(
        periodMonth: const MonthPeriod(2026, 12),
        totalIncome: Decimal.parse('22000000'),
        totalExpense: Decimal.parse('8000000'),
        netCashflow: Decimal.parse('14000000'),
      ),
      MonthlyCashflowSummary(
        periodMonth: const MonthPeriod(2026, 11),
        totalIncome: Decimal.parse('18000000'),
        totalExpense: Decimal.parse('9000000'),
        netCashflow: Decimal.parse('9000000'),
      ),
    ],
    categorySpending: [
      CategorySpendingItem(
        categoryId: 'cat-food',
        categoryName: 'Food & Beverages',
        transactionCount: 8,
        totalSpent: Decimal.parse('5000000'),
        sharePercentage: Decimal.zero,
      ),
      CategorySpendingItem(
        categoryId: 'cat-trans',
        categoryName: 'Transportation',
        transactionCount: 4,
        totalSpent: Decimal.parse('3000000'),
        sharePercentage: Decimal.zero,
      ),
    ],
    investmentHoldings: [
      InvestmentHoldingItem(
        holdingId: 'hold-1',
        investmentId: 'inv-1',
        name: 'Bank Central Asia',
        assetType: InvestmentAssetType.stock,
        ticker: 'BBCA',
        lots: Decimal.parse('5.5'),
        currentValue: Decimal.parse('6000000'),
        currencyCode: 'IDR',
        baseCurrency: 'IDR',
        estimatedBaseValue: Decimal.parse('6000000'),
        updatedAt: DateTime.utc(2026, 12, 20),
      ),
    ],
    budgetProgress: [
      BudgetProgressItem(
        budgetId: 'bud-1',
        categoryId: 'cat-food',
        categoryName: 'Food & Beverages',
        currencyCode: 'IDR',
        periodStart: DateTime(2026, 12, 1),
        periodEnd: DateTime(2026, 12, 31),
        budgetAmount: Decimal.parse('6000000'),
        spentAmount: Decimal.parse('5000000'),
        remainingAmount: Decimal.parse('1000000'),
        utilizationPercentage: Decimal.parse('83.3'),
      ),
    ],
  );
}

DashboardRawData _emptyRawData() {
  return const DashboardRawData(
    userFullName: 'New User',
    baseCurrency: 'IDR',
    accounts: [],
    creditCards: [],
    monthlyCashflows: [],
    categorySpending: [],
    investmentHoldings: [],
    budgetProgress: [],
  );
}

Widget _buildTestApp({
  required AuthRepository authRepo,
  required DashboardRepository dashboardRepo,
  required MonthPeriod currentMonth,
  bool mockPreviewDefault = false,
  DashboardRepository? liveDashboardRepo,
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(authRepo),
      dashboardMockPreviewDefaultProvider.overrideWithValue(mockPreviewDefault),
      dashboardRepositoryProvider.overrideWithValue(dashboardRepo),
      if (liveDashboardRepo != null)
        liveDashboardRepositoryProvider.overrideWithValue(liveDashboardRepo),
      dashboardCurrentMonthProvider.overrideWithValue(currentMonth),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      home: const DashboardScreen(),
    ),
  );
}

void main() {
  const fixedMonth = MonthPeriod(2026, 12);

  testWidgets('renders populated dashboard sections on mobile viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final authRepo = _FakeAuthRepository(
      const AuthUser(id: 'u1', email: 'aldi@example.com', fullName: 'Aldi'),
    );
    addTearDown(authRepo.dispose);

    final dashboardRepo = _FakeDashboardRepository(
      (_) async => _sampleRawData(),
    );

    await tester.pumpWidget(
      _buildTestApp(
        authRepo: authRepo,
        dashboardRepo: dashboardRepo,
        currentMonth: fixedMonth,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Total Financial Balance'), findsOneWidget);
    // Net worth: 15,000,000 + 750,000 + 6,000,000 - 1,750,000 = 20,000,000
    expect(find.text('Rp 20.000.000'), findsOneWidget);
    expect(find.text('Monthly Summary'), findsOneWidget);
    expect(find.text('Month-over-Month'), findsOneWidget);
    expect(find.text('Accounts & Credit Cards'), findsOneWidget);
    expect(find.text('BCA Main'), findsOneWidget);
    expect(find.text('BCA Everyday Card'), findsOneWidget);
    expect(find.text('Spending by Category'), findsOneWidget);
    expect(find.text('Investment Overview'), findsOneWidget);
    expect(find.text('5.5 lots', findRichText: false), findsNothing);
    expect(find.textContaining('5.5 lots'), findsOneWidget);
    expect(find.text('Monthly Budgets'), findsOneWidget);
  });

  testWidgets('renders populated dashboard cleanly on wide viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final authRepo = _FakeAuthRepository(
      const AuthUser(id: 'u1', email: 'aldi@example.com', fullName: 'Aldi'),
    );
    addTearDown(authRepo.dispose);

    final dashboardRepo = _FakeDashboardRepository(
      (_) async => _sampleRawData(),
    );

    await tester.pumpWidget(
      _buildTestApp(
        authRepo: authRepo,
        dashboardRepo: dashboardRepo,
        currentMonth: fixedMonth,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Total Financial Balance'), findsOneWidget);
    expect(find.text('Rp 20.000.000'), findsOneWidget);
  });

  testWidgets('navigates months and clamps next month at current month', (
    WidgetTester tester,
  ) async {
    final authRepo = _FakeAuthRepository(
      const AuthUser(id: 'u1', email: 'aldi@example.com'),
    );
    addTearDown(authRepo.dispose);

    final dashboardRepo = _FakeDashboardRepository(
      (_) async => _sampleRawData(),
    );

    await tester.pumpWidget(
      _buildTestApp(
        authRepo: authRepo,
        dashboardRepo: dashboardRepo,
        currentMonth: fixedMonth,
      ),
    );
    await tester.pumpAndSettle();

    final nextButton = tester.widget<IconButton>(
      find.byKey(const Key('dashboard_next_month_btn')),
    );
    expect(nextButton.onPressed, isNull);
    expect(find.text('December 2026'), findsWidgets);

    await tester.tap(find.byKey(const Key('dashboard_prev_month_btn')));
    await tester.pumpAndSettle();

    expect(dashboardRepo.requestedMonths, contains(const MonthPeriod(2026, 11)));
    expect(find.text('November 2026'), findsWidgets);

    final enabledNextButton = tester.widget<IconButton>(
      find.byKey(const Key('dashboard_next_month_btn')),
    );
    expect(enabledNextButton.onPressed, isNotNull);
  });

  testWidgets('renders empty state cleanly for a new user', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final authRepo = _FakeAuthRepository(
      const AuthUser(id: 'u1', email: 'new@example.com'),
    );
    addTearDown(authRepo.dispose);

    final dashboardRepo = _FakeDashboardRepository(
      (_) async => _emptyRawData(),
    );

    await tester.pumpWidget(
      _buildTestApp(
        authRepo: authRepo,
        dashboardRepo: dashboardRepo,
        currentMonth: fixedMonth,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('No accounts yet'), findsOneWidget);
    expect(find.text('No holdings tracked yet'), findsOneWidget);
    expect(find.text('No spending recorded'), findsOneWidget);
    expect(find.text('No budgets set for Dec'), findsOneWidget);
  });

  testWidgets('renders error state and recovers on retry', (
    WidgetTester tester,
  ) async {
    final authRepo = _FakeAuthRepository(
      const AuthUser(id: 'u1', email: 'aldi@example.com'),
    );
    addTearDown(authRepo.dispose);

    var shouldFail = true;
    final dashboardRepo = _FakeDashboardRepository((_) async {
      if (shouldFail) {
        throw const AppNetworkException('Offline test error');
      }
      return _sampleRawData();
    });

    await tester.pumpWidget(
      _buildTestApp(
        authRepo: authRepo,
        dashboardRepo: dashboardRepo,
        currentMonth: fixedMonth,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Could not load dashboard'), findsOneWidget);
    expect(find.text('Offline test error'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Total Financial Balance'), findsOneWidget);
    expect(find.text('Rp 20.000.000'), findsOneWidget);
  });

  testWidgets('renders debug mockup preview cards and toggles to live data', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final authRepo = _FakeAuthRepository(
      const AuthUser(id: 'u1', email: 'aldi@example.com', fullName: 'Aldi'),
    );
    addTearDown(authRepo.dispose);

    final liveRepo = _FakeDashboardRepository((_) async => _emptyRawData());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(authRepo),
          dashboardMockPreviewDefaultProvider.overrideWithValue(true),
          liveDashboardRepositoryProvider.overrideWithValue(liveRepo),
          dashboardCurrentMonthProvider.overrideWithValue(fixedMonth),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const DashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Mockup Preview'), findsOneWidget);
    expect(find.text('Rp 132.195.000'), findsOneWidget);
    expect(find.text('BCA Main'), findsOneWidget);
    expect(find.text('Bank Jago'), findsOneWidget);
    expect(find.text('BRI Savings'), findsOneWidget);
    expect(find.text('BCA USD Account'), findsOneWidget);
    expect(find.text('BRI Touch Visa'), findsOneWidget);
    expect(find.text('Sucorinvest Money Market Fund'), findsOneWidget);
    expect(find.text('Gundam / Gunpla'), findsOneWidget);
    expect(find.text('1 over budget'), findsOneWidget);
    expect(find.text('Shopping'), findsNWidgets(2));

    await tester.tap(find.byKey(const Key('dashboard_prev_month_btn')));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsWidgets);
    expect(find.text('Hobbies'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dashboard_switch_to_live_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Mockup Preview'), findsNothing);
    expect(find.text('No accounts yet'), findsOneWidget);
  });

  testWidgets(
    'horizontal balance carousel swipes across total, cash & bank, investments, and credit cards',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final authRepo = _FakeAuthRepository(
        const AuthUser(id: 'u1', email: 'aldi@example.com', fullName: 'Aldi'),
      );
      addTearDown(authRepo.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(authRepo),
            dashboardMockPreviewDefaultProvider.overrideWithValue(true),
            dashboardCurrentMonthProvider.overrideWithValue(fixedMonth),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final pageViewFinder = find.byKey(const Key('dashboard_hero_page_view'));
      expect(pageViewFinder, findsOneWidget);
      final pageView = tester.widget<PageView>(pageViewFinder);
      expect(pageView.scrollDirection, Axis.horizontal);

      // Card 0: Total Financial Balance
      expect(find.byKey(const Key('hero_card_total')), findsOneWidget);
      expect(find.text('Rp 132.195.000'), findsOneWidget);

      // Card 1: Cash & Bank
      await tester.tap(find.byKey(const Key('hero_page_dot_1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('hero_card_cash_bank')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('hero_card_cash_bank')),
          matching: find.text('Rp 62.225.000'),
        ),
        findsOneWidget,
      );

      // Card 2: Investments
      await tester.tap(find.byKey(const Key('hero_page_dot_2')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('hero_card_investments')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('hero_card_investments')),
          matching: find.text('Rp 79.340.000'),
        ),
        findsOneWidget,
      );

      // Card 3: Credit Cards
      await tester.tap(find.byKey(const Key('hero_page_dot_3')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('hero_card_credit_cards')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('hero_card_credit_cards')),
          matching: find.text('-Rp 9.370.000'),
        ),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    },
  );
}
