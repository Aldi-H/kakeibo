import 'package:kakeibo/core/exceptions/app_exception.dart';
import 'package:kakeibo/core/utils/month_period.dart';
import 'package:kakeibo/features/dashboard/data/dtos/account_balance_dto.dart';
import 'package:kakeibo/features/dashboard/data/dtos/budget_progress_dto.dart';
import 'package:kakeibo/features/dashboard/data/dtos/category_spending_dto.dart';
import 'package:kakeibo/features/dashboard/data/dtos/credit_card_summary_dto.dart';
import 'package:kakeibo/features/dashboard/data/dtos/investment_holding_dto.dart';
import 'package:kakeibo/features/dashboard/data/dtos/monthly_cashflow_dto.dart';
import 'package:kakeibo/features/dashboard/data/dtos/user_profile_dto.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:kakeibo/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase-backed implementation of [DashboardRepository] querying deployed
/// `security_invoker = true` reporting views in parallel.
final class SupabaseDashboardRepository implements DashboardRepository {
  const SupabaseDashboardRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<DashboardRawData> fetchDashboardData({
    required MonthPeriod month,
  }) async {
    try {
      final results = await Future.wait<Object?>([
        _client.from('profiles').select('full_name, base_currency').maybeSingle(),
        _client
            .from('v_account_balances')
            .select()
            .eq('is_active', true)
            .order('name', ascending: true),
        _client
            .from('v_credit_card_summaries')
            .select()
            .eq('is_active', true)
            .order('current_outstanding_balance', ascending: false),
        _client
            .from('v_monthly_cashflow')
            .select()
            .order('period_month', ascending: false),
        _client
            .from('v_category_monthly_spending')
            .select()
            .eq('period_month', month.isoFirstDay)
            .order('total_spent', ascending: false),
        _client
            .from('v_investment_portfolio')
            .select()
            .order('updated_at', ascending: false),
        _client
            .from('v_budget_progress')
            .select()
            .lte('period_start', month.isoLastDay)
            .gte('period_end', month.isoFirstDay)
            .order('utilization_percentage', ascending: false),
      ]);

      final profileMap = results[0] as Map<String, dynamic>?;
      final profile =
          profileMap != null ? UserProfileDto.fromJson(profileMap) : null;

      final accountRows = _asJsonList(results[1]);
      final creditCardRows = _asJsonList(results[2]);
      final cashflowRows = _asJsonList(results[3]);
      final categoryRows = _asJsonList(results[4]);
      final investmentRows = _asJsonList(results[5]);
      final budgetRows = _asJsonList(results[6]);

      return DashboardRawData(
        userFullName: profile?.fullName,
        baseCurrency: profile?.baseCurrency ?? 'IDR',
        accounts: accountRows
            .map((row) => AccountBalanceDto.fromJson(row).toDomain())
            .toList(),
        creditCards: creditCardRows
            .map((row) => CreditCardSummaryDto.fromJson(row).toDomain())
            .toList(),
        monthlyCashflows: cashflowRows
            .map((row) => MonthlyCashflowDto.fromJson(row).toDomain())
            .toList(),
        categorySpending: categoryRows
            .map((row) => CategorySpendingDto.fromJson(row).toDomain())
            .toList(),
        investmentHoldings: investmentRows
            .map((row) => InvestmentHoldingDto.fromJson(row).toDomain())
            .toList(),
        budgetProgress: budgetRows
            .map((row) => BudgetProgressDto.fromJson(row).toDomain())
            .toList(),
      );
    } catch (error) {
      throw mapSupabaseError(error);
    }
  }

  List<Map<String, dynamic>> _asJsonList(Object? value) {
    if (value is! List) {
      throw const FormatException('Expected list response from Supabase view.');
    }
    return value
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }
}
