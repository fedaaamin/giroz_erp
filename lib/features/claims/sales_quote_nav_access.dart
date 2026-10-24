/// Sales shell tab indices. Quotations stay visible without CRM claims.
abstract final class SalesQuoteNavAccess {
  static const int dashboardTab = 0;
  static const int quotationsTab = 1;
  static const int ordersTab = 2;
  static const int deliveriesTab = 3;
  static const int returnsTab = 4;

  static const List<int> allTabs = [
    dashboardTab,
    quotationsTab,
    ordersTab,
    deliveriesTab,
    returnsTab,
  ];

  static List<int> visibleTabs() => allTabs;

  static int resolveTab(int requested) {
    if (allTabs.contains(requested)) return requested;
    return dashboardTab;
  }
}
