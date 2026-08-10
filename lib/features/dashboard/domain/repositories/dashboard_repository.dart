import 'package:giroz_erp/features/dashboard/domain/entities/dashboard_metrics.dart';

abstract class DashboardRepository {
  Future<DashboardMetrics> getMetrics();
}
