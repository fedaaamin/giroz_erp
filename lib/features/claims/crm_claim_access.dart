import 'package:giroz_erp/features/claims/crm_claim_codes.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';

/// Claim checks for CRM actions that already exist in the mobile app.
abstract final class CrmClaimAccess {
  static bool canOpenLeadDetails(ClaimsState claims) =>
      claims.status != ClaimsStatus.success ||
      claims.hasClaim(CrmClaimCode.leadDetailsHistory);

  static bool canDeleteLead(ClaimsState claims) =>
      claims.status != ClaimsStatus.success ||
      claims.hasClaim(CrmClaimCode.deleteLead);

  static bool canEditLeadCard(
    ClaimsState claims,
    LeadCard card, {
    required LeadStage stage,
  }) {
    if (claims.status != ClaimsStatus.success) return true;
    if (stage.isClosed) {
      return claims.hasClaim(CrmClaimCode.editClosedStage);
    }
    return claims.hasClaim(CrmClaimCode.editOpenStage);
  }

  static bool canMoveLeadCard(
    ClaimsState claims,
    LeadStage fromStage,
    CrmPipelineStageLookUp column,
  ) {
    if (claims.status != ClaimsStatus.success) return true;
    final target = column.stage;
    if (target.isClosed) {
      return claims.hasClaim(CrmClaimCode.closeLeadWonLost);
    }
    if (fromStage.isClosed) {
      return claims.hasClaim(CrmClaimCode.editClosedStage);
    }
    return claims.hasClaim(CrmClaimCode.editOpenStage);
  }

  static bool canCreateQuotation(ClaimsState claims) =>
      claims.status != ClaimsStatus.success ||
      (claims.hasClaim(CrmClaimCode.quotationAccess) &&
          claims.hasClaim(CrmClaimCode.createQuotation));

  static bool canLinkLeadQuotation(ClaimsState claims) =>
      claims.status != ClaimsStatus.success ||
      claims.hasClaim(CrmClaimCode.editLeadQuotationLink);

  static bool canListQuotations(ClaimsState claims) =>
      claims.status != ClaimsStatus.success ||
      (claims.hasClaim(CrmClaimCode.quotationAccess) &&
          claims.hasClaim(CrmClaimCode.quotationsList));

  static bool canEditQuotation(ClaimsState claims) =>
      claims.status != ClaimsStatus.success ||
      (claims.hasClaim(CrmClaimCode.quotationAccess) &&
          claims.hasClaim(CrmClaimCode.editQuotation));

  static bool canDeleteQuotation(ClaimsState claims) =>
      claims.status != ClaimsStatus.success ||
      (claims.hasClaim(CrmClaimCode.quotationAccess) &&
          claims.hasClaim(CrmClaimCode.deleteQuotation));

  static bool canChangeAssignedUser(ClaimsState claims) =>
      claims.status != ClaimsStatus.success ||
      claims.hasClaim(CrmClaimCode.changeAssignedUser);

  static bool canSeeUnassignedLeads(ClaimsState claims) =>
      claims.status != ClaimsStatus.success ||
      claims.hasClaim(CrmClaimCode.seeUnassignedLeads);

  static bool canCreateSalesOrder(ClaimsState claims) =>
      claims.status != ClaimsStatus.success ||
      claims.hasClaim(CrmClaimCode.editLeadSalesOrder);

  /// Drop unassigned leads when the user lacks `SUL`.
  /// Cards expose assignee name only (no user id).
  static List<LeadCard> filterLeadsByAssigneeClaim(
    ClaimsState claims,
    List<LeadCard> leads,
  ) {
    if (canSeeUnassignedLeads(claims)) return leads;
    return [
      for (final lead in leads)
        if (lead.assignedUserName.trim().isNotEmpty) lead,
    ];
  }
}
