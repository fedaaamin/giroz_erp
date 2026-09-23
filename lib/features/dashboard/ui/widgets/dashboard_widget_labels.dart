import 'package:flutter/material.dart';
import 'package:giroz_erp/features/settings/data/models/dashboard_widget_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

String dashboardWidgetLabel(BuildContext context, DashboardWidgetType type) {
  final l10n = AppLocalizations.of(context);
  return switch (type) {
    DashboardWidgetType.salesNetPerformance => l10n.widgetSalesNetPerformance,
    DashboardWidgetType.salesQuotationsByStatus =>
        l10n.widgetSalesQuotationsByStatus,
    DashboardWidgetType.salesOrdersByStatus => l10n.widgetSalesOrdersByStatus,
    DashboardWidgetType.salesTopCustomers => l10n.widgetSalesTopCustomers,
    DashboardWidgetType.salesPerformanceRankings =>
        l10n.widgetSalesPerformanceRankings,
    DashboardWidgetType.targetedKpi => l10n.widgetTargetedKpi,
    DashboardWidgetType.closedKpi => l10n.widgetClosedKpi,
    DashboardWidgetType.pipelineKpi => l10n.widgetPipelineKpi,
    DashboardWidgetType.rateKpi => l10n.widgetRateKpi,
    DashboardWidgetType.salesStagesRadial => l10n.widgetSalesStagesRadial,
    DashboardWidgetType.campaignPerformance => l10n.crmCampaignPerformance,
    DashboardWidgetType.revenueWinRatio => l10n.crmRevenueWinRatio,
    DashboardWidgetType.projectOverview => l10n.widgetProjectOverview,
    DashboardWidgetType.totalTasks => l10n.totalTasks,
    DashboardWidgetType.taskStatus => l10n.widgetTaskStatus,
    DashboardWidgetType.priorityMatrix => l10n.widgetPriorityMatrix,
    DashboardWidgetType.attendanceGauge => l10n.widgetAttendanceGauge,
    DashboardWidgetType.payrollSummary => l10n.widgetPayrollSummary,
    DashboardWidgetType.totalEmployees => l10n.widgetTotalEmployees,
    DashboardWidgetType.payrollByDepartment => l10n.widgetPayrollByDepartment,
    DashboardWidgetType.employeeDistribution => l10n.widgetEmployeeDistribution,
    DashboardWidgetType.leaveRequests => l10n.leaveRequests,
    DashboardWidgetType.payslipAnalysis => l10n.widgetPayslipAnalysis,
  };
}

String favoriteWidgetLabel(BuildContext context, DashboardWidgetType type) =>
    dashboardWidgetLabel(context, type);
