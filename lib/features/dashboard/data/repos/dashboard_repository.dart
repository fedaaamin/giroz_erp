import 'package:giroz_erp/features/dashboard/data/models/dashboard_metrics.dart';

abstract class DashboardRepository {
  Future<DashboardMetrics> getMetrics();
}
