import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/CrmLookupModel.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_customer_key.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_state.dart';

/// LookupForForm stage id → column. Build once after lookups load.
Map<String, CrmPipelineStageLookUp> stageByIdMap(
  List<CrmPipelineStageLookUp> stages,
) {
  return {
    for (final stage in stages)
      if (stage.id.isNotEmpty) stage.id: stage,
  };
}

/// Earliest board `IsQuotation` sort order, or null when none.
int? quotationStageSortOrder(List<CrmPipelineStageLookUp> stages) {
  var quotationOrder = -1;
  for (final stage in stages) {
    if (!stage.isQuotation) continue;
    if (quotationOrder < 0 || stage.sortOrder < quotationOrder) {
      quotationOrder = stage.sortOrder;
    }
  }
  return quotationOrder < 0 ? null : quotationOrder;
}

bool canEditOrDeleteCard(LeadCard card, List<CrmPipelineStageLookUp> stages) {
  return canEditOrDeleteByStatusId(card.statusId, stages);
}

bool canEditOrDeleteByStatusId(
  String statusId,
  List<CrmPipelineStageLookUp> stages,
) {
  final quotationOrder = quotationStageSortOrder(stages);
  if (quotationOrder == null) return true;

  for (final stage in stages) {
    if (stage.id != statusId) continue;
    return stage.sortOrder < quotationOrder;
  }
  return false;
}

bool cardHasQuotationNumber(LeadCard card) =>
    card.quotationNumber.trim().isNotEmpty;

/// Cards clock for DueDay: `UpdatedAtUtc`, else `CreatedAtUtc`.
DateTime cardStageAnchorAt(LeadCard card) =>
    card.updatedAtUtc ?? card.createdAtUtc ?? DateTime.now();

bool isCardStageOverdue({
  required LeadCard card,
  required CrmPipelineStageLookUp stage,
  DateTime? now,
}) {
  if (stage.dueDay <= 0) return false;
  final anchor = cardStageAnchorAt(card);
  final current = now ?? DateTime.now();
  return current.difference(anchor).inHours >= stage.dueDay;
}

/// Target is after the quotation column (skipping or leaving quotation).
bool isPastQuotationStage(
  CrmPipelineStageLookUp target,
  List<CrmPipelineStageLookUp> stages,
) {
  final quotationOrder = quotationStageSortOrder(stages);
  if (quotationOrder != null) {
    return target.sortOrder > quotationOrder;
  }
  return target.stage.order > LeadStage.quotation.order;
}

bool requiresQuotationCreateForCardMove({
  required LeadCard card,
  required CrmPipelineStageLookUp target,
}) {
  if (cardHasQuotationNumber(card)) return false;
  return target.isQuotation;
}

/// Skipping past quotation with no QTN is blocked — create quotation first.
bool blocksCardMovePastQuotationWithoutQuote({
  required LeadCard card,
  required CrmPipelineStageLookUp target,
  required List<CrmPipelineStageLookUp> stages,
}) {
  if (cardHasQuotationNumber(card)) return false;
  if (target.isQuotation) return false;
  return isPastQuotationStage(target, stages);
}

int? findDeleteReasonId(List<CrmLookupModel> reasons, String reason) {
  final key = reason.trim().toLowerCase();
  for (final item in reasons) {
    if (item.name.trim().toLowerCase() == key) {
      return int.tryParse(item.id);
    }
  }
  return null;
}

bool payloadAllowsMove(List<StageMoveGate> gates, StageMovePayload payload) {
  if (gates.contains(StageMoveGate.blocked)) return false;
  if (gates.contains(StageMoveGate.quotationRequired)) return false;
  if (gates.contains(StageMoveGate.quotationDetails)) {
    final qtn = payload.quotationNumber?.trim() ?? '';
    if (qtn.isEmpty || (payload.estimatedValue ?? 0) <= 0) return false;
  }
  if (gates.contains(StageMoveGate.negotiateConfirm) &&
      !payload.negotiateConfirmed) {
    return false;
  }
  if (gates.contains(StageMoveGate.closedWonSalesOrderConfirm) &&
      !payload.closedWonSalesOrderConfirmed) {
    return false;
  }
  if (gates.contains(StageMoveGate.quotationFreeze) &&
      !payload.freezeConfirmed) {
    return false;
  }
  if (gates.contains(StageMoveGate.skipWarning) && !payload.skipConfirmed) {
    return false;
  }
  if (gates.contains(StageMoveGate.closedWonDetails)) {
    if ((payload.finalDealValue ?? 0) <= 0 || payload.closeDate == null) {
      return false;
    }
  }
  if (gates.contains(StageMoveGate.closedLostReason)) {
    if (payload.lossReason == null) return false;
  }
  return true;
}

class LeadLifetimeCache {
  List<LeadCard>? _cardsRef;
  Map<String, double> _totals = const {};
  Map<String, int> _counts = const {};

  void refresh(List<LeadCard> cards) {
    if (identical(_cardsRef, cards)) return;
    final totals = <String, double>{};
    final counts = <String, int>{};
    for (final card in cards) {
      final key = LeadCustomerKey.cardKey(card);
      totals[key] = (totals[key] ?? 0) + card.targetAmount;
      counts[key] = (counts[key] ?? 0) + 1;
    }
    _cardsRef = cards;
    _totals = totals;
    _counts = counts;
  }

  double totalFor(String customerId, List<LeadCard> cards) {
    final key = customerId.trim().toLowerCase();
    if (key.isEmpty) return 0;
    refresh(cards);
    return _totals[key] ?? 0;
  }

  int countFor(String customerId, List<LeadCard> cards) {
    final key = customerId.trim().toLowerCase();
    if (key.isEmpty) return 0;
    refresh(cards);
    return _counts[key] ?? 0;
  }
}
