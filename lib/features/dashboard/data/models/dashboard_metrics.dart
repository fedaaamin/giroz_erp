import 'package:equatable/equatable.dart';

class DashboardMetrics extends Equatable {
  const DashboardMetrics({
    required this.userName,
    required this.totalSales,
    required this.salesGrowthPercent,
    required this.salesTrend,
    required this.revenueWinRatio,
    required this.activeEmployees,
    required this.attendancePresentRate,
    required this.leaveRequestsCount,
    required this.leadsByStage,
    required this.conversionRate,
    required this.stockFlow,
    required this.lowStockItems,
  });

  final String userName;
  final double totalSales;
  final double salesGrowthPercent;
  final List<double> salesTrend;
  final double revenueWinRatio;
  final int activeEmployees;
  final double attendancePresentRate;
  final int leaveRequestsCount;
  final List<LeadStageMetric> leadsByStage;
  final double conversionRate;
  final List<double> stockFlow;
  final List<LowStockItem> lowStockItems;

  @override
  List<Object?> get props => [
        userName,
        totalSales,
        salesGrowthPercent,
        salesTrend,
        revenueWinRatio,
        activeEmployees,
        attendancePresentRate,
        leaveRequestsCount,
        leadsByStage,
        conversionRate,
        stockFlow,
        lowStockItems,
      ];
}

class LeadStageMetric extends Equatable {
  const LeadStageMetric({required this.label, required this.count});

  final String label;
  final int count;

  @override
  List<Object?> get props => [label, count];
}

class LowStockItem extends Equatable {
  const LowStockItem({
    required this.name,
    required this.quantity,
    required this.threshold,
  });

  final String name;
  final int quantity;
  final int threshold;

  @override
  List<Object?> get props => [name, quantity, threshold];
}
