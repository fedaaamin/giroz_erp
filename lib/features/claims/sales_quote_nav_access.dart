import 'package:giroz_erp/core/constants/app_claims.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';

/// Sales shell tab indices gated by user claims.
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

  static List<int> visibleTabs([ClaimsState? claims]) {
    if (claims == null) return allTabs;
    if (!claims.isReady || !claims.canAccessSalesModule) return const [];
    return [
      if (claims.hasClaim(GirozClaim.salesDashboard)) dashboardTab,
      if (claims.hasAll(const [GirozClaim.quotation, GirozClaim.quotationlist]))
        quotationsTab,
      if (claims.hasAll(const [
        GirozClaim.salesorder,
        GirozClaim.salesorderlist,
      ]))
        ordersTab,
      if (claims.hasAll(const [GirozClaim.delivery, GirozClaim.deliverylist]))
        deliveriesTab,
      if (claims.hasAll(const [
        GirozClaim.salesreturn,
        GirozClaim.salesreturnlist,
      ]))
        returnsTab,
    ];
  }

  static int resolveTab(int requested, [ClaimsState? claims]) {
    final allowed = visibleTabs(claims);
    if (allowed.isEmpty) return dashboardTab;
    if (allowed.contains(requested)) return requested;
    return allowed.first;
  }
}
