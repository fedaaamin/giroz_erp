/// One-shot deep-link into a module hub tab (consumed on hub build).
abstract final class ModuleDeepLink {
  static int? salesTab;
  static int? hrTab;
  static int? crmTab;
  static int? tasksTab;
  static int? trackerTab;
  static bool openSalesOrderCreate = false;
  static bool openTaskCreate = false;

  static void setForModule(int moduleIndex, int tabIndex) {
    switch (moduleIndex) {
      case 1:
        salesTab = tabIndex;
      case 2:
        hrTab = tabIndex;
      case 3:
        tasksTab = tabIndex;
      case 4:
        crmTab = tabIndex;
      case 5:
        trackerTab = tabIndex;
    }
  }

  static int consumeSales() {
    final v = salesTab ?? 0;
    salesTab = null;
    return v;
  }

  static int consumeHr() {
    final v = hrTab ?? 0;
    hrTab = null;
    return v;
  }

  static int consumeCrm() {
    final v = crmTab ?? 0;
    crmTab = null;
    return v;
  }

  static int consumeTasks() {
    final v = tasksTab ?? 0;
    tasksTab = null;
    return v;
  }

  static int consumeTracker() {
    final v = trackerTab ?? 0;
    trackerTab = null;
    return v;
  }

  static bool consumeSalesOrderCreate() {
    final v = openSalesOrderCreate;
    openSalesOrderCreate = false;
    return v;
  }

  static bool consumeTaskCreate() {
    final v = openTaskCreate;
    openTaskCreate = false;
    return v;
  }
}
