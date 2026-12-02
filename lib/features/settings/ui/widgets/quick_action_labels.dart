import 'package:flutter/material.dart';
import 'package:giroz_erp/features/settings/data/models/favorite_dashboard_type.dart';
import 'package:giroz_erp/l10n/app_localizations.dart';

String quickActionLabel(BuildContext context, QuickActionType type) {
  final l10n = AppLocalizations.of(context);
  return switch (type) {
    QuickActionType.crmDashboard => l10n.dashboard,
    QuickActionType.crmLeads => l10n.leads,
    QuickActionType.crmDeletedLeads => l10n.crmNavDeletedLeads,
    QuickActionType.crmTickets => l10n.crmNavTickets,
    QuickActionType.crmFeedback => l10n.crmNavFeedback,
    QuickActionType.newLead => l10n.newLead,
    QuickActionType.salesDashboard => l10n.dashboard,
    QuickActionType.quotations => l10n.quotes,
    QuickActionType.salesOrders => l10n.orders,
    QuickActionType.deliveries => l10n.logistics,
    QuickActionType.returns => l10n.returns,
    QuickActionType.newSalesOrder => l10n.addNewSalesOrder,
    QuickActionType.hrDashboard => l10n.dashboard,
    QuickActionType.employees => l10n.employees,
    QuickActionType.attendance => l10n.attendance,
    QuickActionType.kpi => l10n.payroll,
    QuickActionType.hrRequests => l10n.leaveRequests,
    QuickActionType.allTasks => l10n.allTasks,
    QuickActionType.kanban => l10n.kanban,
    QuickActionType.calendar => l10n.calendarTitle,
    QuickActionType.taskDashboard => l10n.dashboard,
    QuickActionType.newTask => l10n.newTask,
    QuickActionType.trackerMap => l10n.trackerMap,
    QuickActionType.trackerJourney => l10n.trackerRoute,
    QuickActionType.trackerTasks => l10n.trackerTasks,
    QuickActionType.trackerApprovals => l10n.trackerApprovals,
    QuickActionType.trackerDayStart => l10n.trackerHome,
  };
}
