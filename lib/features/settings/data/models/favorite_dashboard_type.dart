enum FavoriteDashboardType { sales, hr, crm, inventory }

enum QuickActionCategory { crm, sales, hr, taskManagement, tracker }

/// Quick Actions = same destinations as module bottom-nav / primary actions.
enum QuickActionType {
  // CRM (module tabs + add)
  crmDashboard,
  crmLeads,
  crmDeletedLeads,
  crmTickets,
  crmFeedback,
  newLead,
  // Sales
  salesDashboard,
  quotations,
  salesOrders,
  deliveries,
  returns,
  newSalesOrder,
  // HR
  hrDashboard,
  employees,
  attendance,
  kpi,
  hrRequests,
  // Task Management
  allTasks,
  kanban,
  calendar,
  taskDashboard,
  newTask,
  // Tracker
  trackerMap,
  trackerJourney,
  trackerTasks,
  trackerApprovals,
  trackerDayStart;

  QuickActionCategory get category => switch (this) {
    QuickActionType.crmDashboard ||
    QuickActionType.crmLeads ||
    QuickActionType.crmDeletedLeads ||
    QuickActionType.crmTickets ||
    QuickActionType.crmFeedback ||
    QuickActionType.newLead => QuickActionCategory.crm,
    QuickActionType.salesDashboard ||
    QuickActionType.quotations ||
    QuickActionType.salesOrders ||
    QuickActionType.deliveries ||
    QuickActionType.returns ||
    QuickActionType.newSalesOrder => QuickActionCategory.sales,
    QuickActionType.hrDashboard ||
    QuickActionType.employees ||
    QuickActionType.attendance ||
    QuickActionType.kpi ||
    QuickActionType.hrRequests => QuickActionCategory.hr,
    QuickActionType.allTasks ||
    QuickActionType.kanban ||
    QuickActionType.calendar ||
    QuickActionType.taskDashboard ||
    QuickActionType.newTask => QuickActionCategory.taskManagement,
    QuickActionType.trackerMap ||
    QuickActionType.trackerJourney ||
    QuickActionType.trackerTasks ||
    QuickActionType.trackerApprovals ||
    QuickActionType.trackerDayStart => QuickActionCategory.tracker,
  };

  /// HomeShell module index: Sales=1, HR=2, Tasks=3, CRM=4, Tracker=5
  int get moduleIndex => switch (category) {
    QuickActionCategory.sales => 1,
    QuickActionCategory.hr => 2,
    QuickActionCategory.taskManagement => 3,
    QuickActionCategory.crm => 4,
    QuickActionCategory.tracker => 5,
  };

  /// Bottom-nav / hub tab inside the target module (0-based).
  int get moduleTabIndex => switch (this) {
    QuickActionType.crmDashboard || QuickActionType.newLead => 0,
    QuickActionType.crmLeads => 1,
    QuickActionType.crmDeletedLeads => 2,
    QuickActionType.crmTickets => 3,
    QuickActionType.crmFeedback => 4,
    QuickActionType.salesDashboard => 0,
    QuickActionType.quotations => 1,
    QuickActionType.salesOrders || QuickActionType.newSalesOrder => 2,
    QuickActionType.deliveries => 3,
    QuickActionType.returns => 4,
    QuickActionType.hrDashboard => 0,
    QuickActionType.employees => 1,
    QuickActionType.attendance => 2,
    QuickActionType.kpi => 3,
    QuickActionType.hrRequests => 4,
    QuickActionType.allTasks || QuickActionType.newTask => 0,
    QuickActionType.kanban => 1,
    QuickActionType.calendar => 2,
    QuickActionType.taskDashboard => 3,
    QuickActionType.trackerMap || QuickActionType.trackerDayStart => 0,
    QuickActionType.trackerJourney => 1,
    QuickActionType.trackerTasks => 2,
    QuickActionType.trackerApprovals => 3,
  };

  static const int maxFavorites = 6;

  static const List<QuickActionType> defaults = [
    QuickActionType.newLead,
    QuickActionType.newSalesOrder,
    QuickActionType.newTask,
    QuickActionType.attendance,
  ];

  static List<QuickActionType> forCategory(QuickActionCategory category) {
    return values.where((e) => e.category == category).toList(growable: false);
  }

  static QuickActionType? fromPersistedName(String name) {
    const aliases = <String, QuickActionType?>{
      'more': null,
      'generateReport': QuickActionType.crmDashboard,
      'crmAnalytics': QuickActionType.crmDashboard,
      'crmCustomers': QuickActionType.crmLeads,
      'tasks': QuickActionType.allTasks,
      'projects': QuickActionType.taskDashboard,
      'assignments': QuickActionType.kanban,
      'payroll': QuickActionType.kpi,
      'leaveRequests': QuickActionType.hrRequests,
    };
    if (aliases.containsKey(name)) return aliases[name];
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
