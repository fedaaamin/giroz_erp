import 'package:giroz_erp/core/constants/app_constants.dart';
import 'package:giroz_erp/features/dashboard/domain/entities/dashboard_metrics.dart';

class DashboardLocalDataSource {
  Future<DashboardMetrics> getMetrics() async {
    await Future<void>.delayed(AppConstants.mockLatency);
    return const DashboardMetrics(
      userName: 'Alex',
      totalSales: 24500,
      salesGrowthPercent: 12,
      salesTrend: [42, 55, 48, 62, 58, 70, 68, 82],
      revenueWinRatio: 0.68,
      activeEmployees: 128,
      attendancePresentRate: 0.92,
      leaveRequestsCount: 7,
      leadsByStage: [
        LeadStageMetric(label: 'New', count: 18),
        LeadStageMetric(label: 'Contacted', count: 12),
        LeadStageMetric(label: 'Qualified', count: 9),
        LeadStageMetric(label: 'Won', count: 5),
      ],
      conversionRate: 0.34,
      stockFlow: [40, 55, 35, 70, 48, 62, 58],
      lowStockItems: [
        LowStockItem(name: 'A4 Paper Ream', quantity: 8, threshold: 20),
        LowStockItem(name: 'Ink Cartridge', quantity: 3, threshold: 10),
        LowStockItem(name: 'USB Hub', quantity: 5, threshold: 15),
      ],
    );
  }
}
