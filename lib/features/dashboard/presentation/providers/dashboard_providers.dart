import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakeibo/core/config/supabase_config.dart';
import 'package:kakeibo/core/exceptions/app_exception.dart';
import 'package:kakeibo/core/utils/month_period.dart';
import 'package:kakeibo/features/auth/presentation/providers/auth_providers.dart';
import 'package:kakeibo/features/dashboard/data/repositories/supabase_dashboard_repository.dart';
import 'package:kakeibo/features/dashboard/domain/logic/dashboard_calculator.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:kakeibo/features/dashboard/domain/repositories/dashboard_repository.dart';

/// Dependency provider for [DashboardRepository].
final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return SupabaseDashboardRepository(SupabaseConfig.client);
});

/// Dependency provider for the pure [DashboardCalculator].
final dashboardCalculatorProvider = Provider<DashboardCalculator>((ref) {
  return const DashboardCalculator();
});

/// Clock-backed current month provider (overridable in tests).
final dashboardCurrentMonthProvider = Provider<MonthPeriod>((ref) {
  return MonthPeriod.current();
});

/// Holds the active calendar month displayed on the dashboard.
class SelectedDashboardMonthNotifier extends Notifier<MonthPeriod> {
  @override
  MonthPeriod build() => ref.watch(dashboardCurrentMonthProvider);

  void previousMonth() {
    state = state.previous;
  }

  void nextMonth() {
    final current = ref.read(dashboardCurrentMonthProvider);
    if (state < current) {
      state = state.next;
    }
  }

  void selectCurrentMonth() {
    state = ref.read(dashboardCurrentMonthProvider);
  }

  void selectMonth(MonthPeriod month) {
    final current = ref.read(dashboardCurrentMonthProvider);
    state = month > current ? current : month;
  }
}

final selectedDashboardMonthProvider =
    NotifierProvider<SelectedDashboardMonthNotifier, MonthPeriod>(
  SelectedDashboardMonthNotifier.new,
);

/// Loads and computes the [DashboardSummary] for the selected month.
final dashboardSummaryProvider =
    FutureProvider.autoDispose<DashboardSummary>((ref) async {
  final authUserId = ref.watch(
    currentAuthUserProvider.select((user) => user?.id),
  );
  if (authUserId == null) {
    throw const AppAuthException('Please sign in to view your dashboard.');
  }

  final month = ref.watch(selectedDashboardMonthProvider);
  final repository = ref.watch(dashboardRepositoryProvider);
  final calculator = ref.watch(dashboardCalculatorProvider);

  final rawData = await repository.fetchDashboardData(month: month);
  return calculator.calculate(rawData: rawData, selectedMonth: month);
});
