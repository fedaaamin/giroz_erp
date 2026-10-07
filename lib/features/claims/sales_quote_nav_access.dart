import 'package:giroz_erp/features/claims/crm_claim_access.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';

/// Sales shell tab indices; quotations tab is claim-gated.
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

  static List<int> visibleTabs(ClaimsState claims) {
    return [
      for (final tab in allTabs)
        if (tab != quotationsTab || CrmClaimAccess.canListQuotations(claims))
          tab,
    ];
  }

  static int resolveTab(ClaimsState claims, int requested) {
    final allowed = visibleTabs(claims);
    if (allowed.contains(requested)) return requested;
    return allowed.isEmpty ? dashboardTab : allowed.first;
  }
}
