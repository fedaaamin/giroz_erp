import 'package:giroz_erp/features/claims/crm_claim_codes.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/crm/data/models/crm_pipeline_stage.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';

/// Claim checks for CRM actions that already exist in the mobile app.
abstract final class CrmClaimAccess {
  static bool canOpenLeadDetails(ClaimsState claims) =>
      claims.status != ClaimsStatus.success ||
      claims.hasClaim(CrmClaimCode.leadDetailsHistory);

  static bool canDeleteLead(ClaimsState claims) =>
      claims.status != ClaimsStatus.success ||
      claims.hasClaim(CrmClaimCode.deleteLead);

  static bool canEditLead(ClaimsState claims, Lead lead) {
    if (claims.status != ClaimsStatus.success) return true;
    if (lead.stage.isClosed) {
      return claims.hasClaim(CrmClaimCode.editClosedStage);
    }
    return claims.hasClaim(CrmClaimCode.editOpenStage);
  }

  static bool canMoveLead(
    ClaimsState claims,
    Lead lead,
    CrmPipelineStage column,
  ) {
    if (claims.status != ClaimsStatus.success) return true;
    final target = column.stage;
    if (target.isClosed) {
      return claims.hasClaim(CrmClaimCode.closeLeadWonLost);
    }
    if (lead.stage.isClosed) {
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
  static List<Lead> filterLeadsByAssigneeClaim(
    ClaimsState claims,
    List<Lead> leads,
  ) {
    if (canSeeUnassignedLeads(claims)) return leads;
    return [
      for (final lead in leads)
        if (lead.assignedUserId.trim().isNotEmpty) lead,
    ];
  }
}
