import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kakeibo/core/utils/month_period.dart';
import 'package:kakeibo/features/dashboard/data/dtos/account_balance_dto.dart';
import 'package:kakeibo/features/dashboard/data/dtos/budget_progress_dto.dart';
import 'package:kakeibo/features/dashboard/data/dtos/category_spending_dto.dart';
import 'package:kakeibo/features/dashboard/data/dtos/credit_card_summary_dto.dart';
import 'package:kakeibo/features/dashboard/data/dtos/investment_holding_dto.dart';
import 'package:kakeibo/features/dashboard/data/dtos/monthly_cashflow_dto.dart';
import 'package:kakeibo/features/dashboard/data/dtos/user_profile_dto.dart';
import 'package:kakeibo/features/dashboard/domain/models/account_balance_item.dart';
import 'package:kakeibo/features/dashboard/domain/models/investment_holding_item.dart';

void main() {
  group('Dashboard DTOs', () {
    test('UserProfileDto parses nullable name and defaults base currency', () {
      final dto = UserProfileDto.fromJson({
        'full_name': '  Aldi  ',
        'base_currency': 'idr',
      });
      expect(dto.fullName, 'Aldi');
      expect(dto.baseCurrency, 'IDR');

      final empty = UserProfileDto.fromJson({
        'full_name': '   ',
        'base_currency': null,
      });
      expect(empty.fullName, isNull);
      expect(empty.baseCurrency, 'IDR');
    });

    test('AccountBalanceDto handles mixed numeric types and nullable FX rate', () {
      final dto = AccountBalanceDto.fromJson({
        'id': 'acc-1',
        'name': 'USD Savings',
        'account_type': 'bank',
        'currency_code': 'usd',
        'base_currency': 'IDR',
        'opening_balance': 1000,
        'current_balance': '1250.5000',
        'signed_net_worth_balance': 1250.5,
        'latest_exchange_rate': null,
        'rate_effective_at': null,
        'estimated_base_balance': null,
        'estimated_base_net_worth_balance': null,
        'is_active': true,
      }).toDomain();

      expect(dto.accountType, AccountType.bank);
      expect(dto.currencyCode, 'USD');
      expect(dto.currentBalance, Decimal.parse('1250.5'));
      expect(dto.hasMissingFxRate, isTrue);
    });

    test('CreditCardSummaryDto parses positive-debt summary and nullable days', () {
      final card = CreditCardSummaryDto.fromJson({
        'credit_card_id': 'cc-1',
        'account_id': 'acc-cc-1',
        'card_name': 'BCA Card',
        'currency_code': 'IDR',
        'credit_limit': '20000000.0000',
        'initial_outstanding_balance': 500000,
        'current_outstanding_balance': '3500000.0000',
        'available_credit': 16500000,
        'utilization_percentage': 17.5,
        'billing_day': null,
        'due_day': 15,
        'is_active': true,
      }).toDomain();

      expect(card.currentOutstandingBalance, Decimal.parse('3500000'));
      expect(card.availableCredit, Decimal.parse('16500000'));
      expect(card.utilizationPercentage, Decimal.parse('17.5'));
      expect(card.billingDay, isNull);
      expect(card.dueDay, 15);
    });

    test('MonthlyCashflowDto parses ISO period month and Decimal totals', () {
      final cashflow = MonthlyCashflowDto.fromJson({
        'period_month': '2026-12-01',
        'total_income': '18000000.0000',
        'total_expense': 7500000,
        'net_cashflow': 10500000.0,
      }).toDomain();

      expect(cashflow.periodMonth, const MonthPeriod(2026, 12));
      expect(cashflow.totalIncome, Decimal.parse('18000000'));
      expect(cashflow.totalExpense, Decimal.parse('7500000'));
      expect(cashflow.netCashflow, Decimal.parse('10500000'));
    });

    test('CategorySpendingDto parses bigint/string transaction_count', () {
      final item = CategorySpendingDto.fromJson({
        'category_id': 'cat-1',
        'category_name': 'Food & Beverages',
        'transaction_count': '14',
        'total_spent': '2450000.5000',
      }).toDomain();

      expect(item.transactionCount, 14);
      expect(item.totalSpent, Decimal.parse('2450000.5'));
    });

    test('InvestmentHoldingDto preserves nullable ticker, lots, and FX fields', () {
      final holding = InvestmentHoldingDto.fromJson({
        'holding_id': 'hold-1',
        'investment_id': 'inv-1',
        'name': 'Sucorinvest Money Market',
        'asset_type': 'mutual_fund',
        'ticker': null,
        'quantity': '12500.12345678',
        'lots': null,
        'current_value': '25000000.0000',
        'currency_code': 'IDR',
        'base_currency': 'IDR',
        'latest_exchange_rate': 1,
        'rate_effective_at': null,
        'estimated_base_value': '25000000.0000',
        'updated_at': '2026-12-20T10:00:00Z',
      }).toDomain();

      expect(holding.assetType, InvestmentAssetType.mutualFund);
      expect(holding.ticker, isNull);
      expect(holding.lots, isNull);
      expect(holding.quantity, Decimal.parse('12500.12345678'));
      expect(holding.hasMissingFxRate, isFalse);
    });

    test('BudgetProgressDto parses dates and over-budget flag', () {
      final budget = BudgetProgressDto.fromJson({
        'budget_id': 'bud-1',
        'category_id': 'cat-1',
        'category_name': 'Shopping',
        'currency_code': 'IDR',
        'period_start': '2026-12-01',
        'period_end': '2026-12-31',
        'budget_amount': '1500000.0000',
        'spent_amount': '1800000.0000',
        'remaining_amount': '-300000.0000',
        'utilization_percentage': 120,
      }).toDomain();

      expect(budget.isOverBudget, isTrue);
      expect(budget.remainingAmount, Decimal.parse('-300000'));
      expect(budget.utilizationPercentage, Decimal.fromInt(120));
    });
  });
}
