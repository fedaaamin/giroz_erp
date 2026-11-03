import 'package:giroz_erp/core/constants/app_claims.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';

/// CRM shell tab indices allowed for the current user's claims.
abstract final class CrmNavAccess {
  static const int analyticsTab = 0;
  static const int leadsTab = 1;
  static const int deletedLeadsTab = 2;

  static List<int> visibleTabs(ClaimsState claims) {
    if (!claims.isReady || !claims.canAccessCrmModule) return const [];
    return [
      if (claims.hasClaim(GirozClaim.customerleaddashboard)) analyticsTab,
      if (claims.hasClaim(GirozClaim.customerlead)) leadsTab,
      if (claims.hasClaim(GirozClaim.canSeeDeletedLeads)) deletedLeadsTab,
    ];
  }

  static int resolveTab(ClaimsState claims, int requested) {
    final allowed = visibleTabs(claims);
    if (allowed.isEmpty) return analyticsTab;
    if (allowed.contains(requested)) return requested;
    return allowed.first;
  }
}
