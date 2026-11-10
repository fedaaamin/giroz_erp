import 'package:giroz_erp/core/constants/app_claims.dart';
import 'package:giroz_erp/features/claims/logic/cubit/claims_state.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';

/// Claim checks for CRM actions that already exist in the mobile app.
abstract final class CrmClaimAccess {
  static bool canOpenLeadDetails(ClaimsState claims) =>
      claims.allows(GirozClaim.addCommentToLead);

  static bool canUseDeleteLeadReason(ClaimsState claims) => claims.allowsAll(
    const [GirozClaim.deleteLeadReason, GirozClaim.deleteLeadReasonForm],
  );

  static bool canDeleteLead(ClaimsState claims) =>
      claims.allows(GirozClaim.deleteLead) && canUseDeleteLeadReason(claims);

  static bool canEditLeadCard(
    ClaimsState claims,
    LeadCard card, {
    required LeadStage stage,
  }) {
    if (!claims.isReady) return false;
    if (stage.isClosed) {
      return claims.hasClaim(GirozClaim.canUseOutChannel);
    }
    return claims.hasClaim(GirozClaim.canUseOtherFrom);
  }

  static bool canMoveLeadCard(
    ClaimsState claims,
    LeadStage fromStage,
    CrmPipelineStageLookUp column,
  ) {
    if (!claims.isReady) return false;
    final target = column.stage;
    if (target.isClosed) {
      return claims.hasClaim(GirozClaim.cancelQuotation);
    }
    if (fromStage.isClosed) {
      return claims.hasClaim(GirozClaim.canUseOutChannel);
    }
    return claims.hasClaim(GirozClaim.canUseOtherFrom);
  }

  static bool canCreateQuotation(ClaimsState claims) =>
      claims.allowsAll(const [GirozClaim.quotation, GirozClaim.quotationform]);

  static bool canLinkLeadQuotation(ClaimsState claims) =>
      claims.allows(GirozClaim.editQuotationFromLeadPage);

  static bool canPrintLeadQuotationPdf(ClaimsState claims) =>
      claims.allows(GirozClaim.createPdfQuotationFromLeadPage);

  static bool canListQuotations(ClaimsState claims) =>
      claims.allowsAll(const [GirozClaim.quotation, GirozClaim.quotationlist]);

  static bool canEditQuotation(ClaimsState claims) =>
      claims.allowsAll(const [GirozClaim.quotation, GirozClaim.quotationEdit]);

  static bool canDeleteQuotation(ClaimsState claims) => claims.allowsAll(const [
    GirozClaim.quotation,
    GirozClaim.quotationDelete,
  ]);

  static bool canChangeAssignedUser(ClaimsState claims) =>
      claims.allows(GirozClaim.changeAssignedUser);

  static bool canSeeUnassignedLeads(ClaimsState claims) =>
      claims.allows(GirozClaim.seeUnassignedLead);

  static bool canCreateSalesOrder(ClaimsState claims) =>
      claims.allows(GirozClaim.salesorderEdit);

  /// Drop unassigned leads when the user lacks `SUL`.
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
