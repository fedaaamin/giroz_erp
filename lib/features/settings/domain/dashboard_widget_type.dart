enum DashboardWidgetCategory {
  sales,
  crm,
  taskManagement,
  hr,
}

  /// Selectable Favorite Dashboard mini widgets / charts.
enum DashboardWidgetType {
  // Sales Dashboard
  salesCards,
  quotations,
  salesOrders,
  deliveries,
  salesNetPerformance,
  salesQuotationsByStatus,
  salesOrdersByStatus,
  salesTopCustomers,
  salesPerformanceRankings,
  // Customer Lead (CRM) Dashboard
  targetedKpi,
  closedKpi,
  pipelineKpi,
  rateKpi,
  salesStagesRadial,
  campaignPerformance,
  revenueWinRatio,
  // Task Management Dashboard
  taskStatus,
  priorityMatrix,
  projectOverview,
  // Human Resources (HR) Dashboard
  attendanceGauge,
  payrollSummary,
  leaveRequests;

  DashboardWidgetCategory get category => switch (this) {
        DashboardWidgetType.salesCards ||
        DashboardWidgetType.quotations ||
        DashboardWidgetType.salesOrders ||
        DashboardWidgetType.deliveries ||
        DashboardWidgetType.salesNetPerformance ||
        DashboardWidgetType.salesQuotationsByStatus ||
        DashboardWidgetType.salesOrdersByStatus ||
        DashboardWidgetType.salesTopCustomers ||
        DashboardWidgetType.salesPerformanceRankings =>
          DashboardWidgetCategory.sales,
        DashboardWidgetType.targetedKpi ||
        DashboardWidgetType.closedKpi ||
        DashboardWidgetType.pipelineKpi ||
        DashboardWidgetType.rateKpi ||
        DashboardWidgetType.salesStagesRadial ||
        DashboardWidgetType.campaignPerformance ||
        DashboardWidgetType.revenueWinRatio =>
          DashboardWidgetCategory.crm,
        DashboardWidgetType.taskStatus ||
        DashboardWidgetType.priorityMatrix ||
        DashboardWidgetType.projectOverview =>
          DashboardWidgetCategory.taskManagement,
        DashboardWidgetType.attendanceGauge ||
        DashboardWidgetType.payrollSummary ||
        DashboardWidgetType.leaveRequests =>
          DashboardWidgetCategory.hr,
      };

  bool get needsCrmAnalytics => category == DashboardWidgetCategory.crm;

  bool get needsSalesDashboard => switch (this) {
        DashboardWidgetType.salesNetPerformance ||
        DashboardWidgetType.salesQuotationsByStatus ||
        DashboardWidgetType.salesOrdersByStatus ||
        DashboardWidgetType.salesTopCustomers ||
        DashboardWidgetType.salesPerformanceRankings =>
          true,
        _ => false,
      };

  static DashboardWidgetType? fromCrmKpiId(String id) {
    return switch (id) {
      'targeted' => DashboardWidgetType.targetedKpi,
      'closed' => DashboardWidgetType.closedKpi,
      'pipeline' => DashboardWidgetType.pipelineKpi,
      'rate' => DashboardWidgetType.rateKpi,
      _ => null,
    };
  }

  /// Default home favorites.
  static const List<DashboardWidgetType> defaults = [
    DashboardWidgetType.revenueWinRatio,
    DashboardWidgetType.salesStagesRadial,
    DashboardWidgetType.attendanceGauge,
  ];

  /// Max widgets user can pin to Favorite Dashboard.
  static const int maxFavorites = 3;

  static const int maxVisibleOnHome = maxFavorites;

  static List<DashboardWidgetType> forCategory(
    DashboardWidgetCategory category,
  ) {
    return values.where((e) => e.category == category).toList(growable: false);
  }

  static DashboardWidgetType? fromPersistedName(String name) {
    const aliases = <String, DashboardWidgetType>{
      'leads': DashboardWidgetType.targetedKpi,
      'pipeline': DashboardWidgetType.salesStagesRadial,
      'winRatio': DashboardWidgetType.revenueWinRatio,
      'activeTasks': DashboardWidgetType.taskStatus,
      'priorityBoard': DashboardWidgetType.priorityMatrix,
      'attendance': DashboardWidgetType.attendanceGauge,
    };
    if (aliases.containsKey(name)) return aliases[name];
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}

typedef FavoriteWidgetType = DashboardWidgetType;
typedef FavoriteWidgetCategory = DashboardWidgetCategory;
