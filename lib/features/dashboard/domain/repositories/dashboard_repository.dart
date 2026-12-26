import 'package:kakeibo/core/utils/month_period.dart';
import 'package:kakeibo/features/dashboard/domain/models/dashboard_summary.dart';

/// Read-only repository contract for Kakeibo Dashboard reporting views.
abstract interface class DashboardRepository {
  Future<DashboardRawData> fetchDashboardData({
    required MonthPeriod month,
  });
}
