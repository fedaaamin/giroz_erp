import 'package:giroz_erp/features/crm/data/models/crm_lead_lookups.dart';
import 'package:giroz_erp/features/crm/data/models/crm_pipeline_stage.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_customer_key.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_state.dart';

/// LookupForForm stage id wins after cards load.
List<Lead> mapLeadsToLookupStages(List<Lead> leads, CrmLeadLookups lookups) {
  if (lookups.stages.isEmpty) return List<Lead>.from(leads);
  final stageById = {
    for (final stage in lookups.stages)
      if (stage.sortOrder >= 0 && stage.id.isNotEmpty) stage.id: stage,
  };
  return [
    for (final lead in leads)
      stageById[lead.pipelineStatusId] == null
          ? lead
          : lead.copyWith(
              stage: stageById[lead.pipelineStatusId]!.stage,
              stageLabel: stageById[lead.pipelineStatusId]!.title,
            ),
  ];
}

/// Earliest board `IsQuotation` sort order, or null when none.
int? quotationStageSortOrder(List<CrmPipelineStage> stages) {
  var quotationOrder = -1;
  for (final stage in stages) {
    if (!stage.isQuotation || stage.sortOrder < 0) continue;
    if (quotationOrder < 0 || stage.sortOrder < quotationOrder) {
      quotationOrder = stage.sortOrder;
    }
  }
  return quotationOrder < 0 ? null : quotationOrder;
}

/// Edit and delete stay open only before the `IsQuotation` stage.
/// The quotation stage and every later `IntField` are locked.
bool canEditOrDeleteLead(Lead lead, List<CrmPipelineStage> stages) {
  final quotationOrder = quotationStageSortOrder(stages);
  if (quotationOrder == null) return true;

  for (final stage in stages) {
    if (stage.id != lead.pipelineStatusId) continue;
    return stage.sortOrder >= 0 && stage.sortOrder < quotationOrder;
  }
  return false;
}

bool leadHasQuotationNumber(Lead lead) =>
    lead.quotationNumber?.trim().isNotEmpty == true;

/// Target is after the quotation column (skipping or leaving quotation).
bool isPastQuotationStage(
  CrmPipelineStage target,
  List<CrmPipelineStage> stages,
) {
  final quotationOrder = quotationStageSortOrder(stages);
  if (quotationOrder != null) {
    return target.sortOrder > quotationOrder;
  }
  return target.stage.order > LeadStage.quotation.order;
}

/// Dropping on quotation without an existing QTN opens create-quotation flow.
bool requiresQuotationCreateForMove({
  required Lead lead,
  required CrmPipelineStage target,
  required List<CrmPipelineStage> stages,
}) {
  if (leadHasQuotationNumber(lead)) return false;
  return target.isQuotation;
}

/// Skipping past quotation with no QTN is blocked — create quotation first.
bool blocksMovePastQuotationWithoutQuote({
  required Lead lead,
  required CrmPipelineStage target,
  required List<CrmPipelineStage> stages,
}) {
  if (leadHasQuotationNumber(lead)) return false;
  if (target.isQuotation) return false;
  return isPastQuotationStage(target, stages);
}

int? findDeleteReasonId(List<CrmNamedOption> reasons, String reason) {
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
  List<Lead>? _leadsRef;
  Map<String, double> _totals = const {};
  Map<String, int> _counts = const {};

  void refresh(List<Lead> leads) {
    if (identical(_leadsRef, leads)) return;
    final totals = <String, double>{};
    final counts = <String, int>{};
    for (final lead in leads) {
      final key = LeadCustomerKey.key(lead);
      totals[key] = (totals[key] ?? 0) + lead.value;
      counts[key] = (counts[key] ?? 0) + 1;
    }
    _leadsRef = leads;
    _totals = totals;
    _counts = counts;
  }

  double totalFor(String customerId, List<Lead> leads) {
    final key = customerId.trim().toLowerCase();
    if (key.isEmpty) return 0;
    refresh(leads);
    return _totals[key] ?? 0;
  }

  int countFor(String customerId, List<Lead> leads) {
    final key = customerId.trim().toLowerCase();
    if (key.isEmpty) return 0;
    refresh(leads);
    return _counts[key] ?? 0;
  }
}
