import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/crm/data/models/crm_analytics.dart';
import 'package:giroz_erp/features/crm/data/models/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/crm_lead_lookups.dart';
import 'package:giroz_erp/features/crm/data/models/crm_pipeline_stage.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';
import 'package:giroz_erp/features/crm/data/models/deleted_lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';

enum CrmStatus { initial, loading, success, failure }

class CrmState extends Equatable {
  const CrmState({
    this.status = CrmStatus.initial,
    this.analytics,
    this.errorMessage,
    this.bottomNavIndex = 0,
    this.leads = const [],
    this.leadsLoading = false,
    this.deletedLeads = const [],
    this.deletedLeadsLoading = false,
    this.stageFilter,
    this.advancedFilters = LeadAdvancedFilters.empty,
    this.lookups = CrmLeadLookups.empty,
    this.campaigns = const [],
    this.outsideChannels = const [],
    this.draggingLeadId,
    this.dragFromStage,
    this.lastMoveMessage,
  });

  final CrmStatus status;
  final CrmAnalytics? analytics;
  final String? errorMessage;
  final int bottomNavIndex;
  final List<Lead> leads;
  final bool leadsLoading;
  final List<DeletedLead> deletedLeads;
  final bool deletedLeadsLoading;
  final String? stageFilter;
  final LeadAdvancedFilters advancedFilters;
  final CrmLeadLookups lookups;
  final List<CrmCampaignLookup> campaigns;
  final List<CrmNamedOption> outsideChannels;
  final String? draggingLeadId;
  final LeadStage? dragFromStage;
  final String? lastMoveMessage;

  bool get isLoading => status == CrmStatus.loading;
  bool get isDragging => draggingLeadId != null;

  Lead? get draggingLead {
    if (draggingLeadId == null) return null;
    for (final lead in leads) {
      if (lead.id == draggingLeadId) return lead;
    }
    return null;
  }

  /// Leads after advanced search only (no stage filter).
  List<Lead> get advancedFilteredLeads {
    if (!advancedFilters.isActive) return leads;
    final filters = _advancedFiltersWithNames();
    return leads.where(filters.matches).toList(growable: false);
  }

  List<Lead> get visibleLeads {
    Iterable<Lead> result = advancedFilteredLeads;
    final statusId = stageFilter;
    if (statusId != null && statusId.isNotEmpty) {
      result = result.where((e) => e.pipelineStatusId == statusId);
    }
    return result.toList(growable: false);
  }

  /// Dropdowns store ids. Cards often only have names — map id → name first.
  LeadAdvancedFilters _advancedFiltersWithNames() {
    final f = advancedFilters;
    return f.copyWith(
      salesPerson:
          _optionName(lookups.salesUsers, f.salesPerson) ?? f.salesPerson,
      customer: _optionName(lookups.customers, f.customer) ?? f.customer,
      campaignName: _campaignTitle(f.campaignName) ?? f.campaignName,
    );
  }

  String? _optionName(List<CrmNamedOption> options, String? id) {
    if (id == null || id.isEmpty) return null;
    for (final item in options) {
      if (item.id == id) return item.name;
    }
    return null;
  }

  String? _campaignTitle(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final item in campaigns) {
      if (item.id == id) return item.title;
    }
    return null;
  }

  int countForStatus(String statusId) =>
      advancedFilteredLeads.where((e) => e.pipelineStatusId == statusId).length;

  /// Every `StageLookUp` row, in `IntField` order. Disabled rows stay off.
  List<CrmPipelineStage> get boardStages {
    final ordered = [
      for (final item in lookups.stages)
        if (item.sortOrder >= 0 && item.id.isNotEmpty) item,
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return ordered;
  }

  CrmPipelineStage? get selectedBoardStage {
    final statusId = stageFilter;
    if (statusId == null || statusId.isEmpty) return null;
    for (final item in lookups.stages) {
      if (item.id == statusId) return item;
    }
    return null;
  }

  CrmPipelineStage? columnForStatus(String statusId) {
    if (statusId.isEmpty) return null;
    for (final item in lookups.stages) {
      if (item.id == statusId) return item;
    }
    return null;
  }

  /// Forward-only by StageLookUp `IntField`, not enum name mapping.
  bool canDropOn(CrmPipelineStage target) {
    final lead = draggingLead;
    if (lead == null) return false;
    final from = columnForStatus(lead.pipelineStatusId);
    if (from == null) return false;
    return StageTransitionPolicy.canDropForward(
      fromStage: from.stage,
      fromSortOrder: from.sortOrder,
      toSortOrder: target.sortOrder,
      sameColumn: from.id == target.id,
    );
  }

  CrmState copyWith({
    CrmStatus? status,
    CrmAnalytics? analytics,
    String? errorMessage,
    int? bottomNavIndex,
    List<Lead>? leads,
    bool? leadsLoading,
    List<DeletedLead>? deletedLeads,
    bool? deletedLeadsLoading,
    String? stageFilter,
    LeadAdvancedFilters? advancedFilters,
    CrmLeadLookups? lookups,
    List<CrmCampaignLookup>? campaigns,
    List<CrmNamedOption>? outsideChannels,
    String? draggingLeadId,
    LeadStage? dragFromStage,
    String? lastMoveMessage,
    bool clearError = false,
    bool clearStageFilter = false,
    bool clearAdvancedFilters = false,
    bool clearDrag = false,
    bool clearMoveMessage = false,
  }) {
    return CrmState(
      status: status ?? this.status,
      analytics: analytics ?? this.analytics,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      bottomNavIndex: bottomNavIndex ?? this.bottomNavIndex,
      leads: leads ?? this.leads,
      leadsLoading: leadsLoading ?? this.leadsLoading,
      deletedLeads: deletedLeads ?? this.deletedLeads,
      deletedLeadsLoading: deletedLeadsLoading ?? this.deletedLeadsLoading,
      stageFilter: clearStageFilter ? null : (stageFilter ?? this.stageFilter),
      advancedFilters: clearAdvancedFilters
          ? LeadAdvancedFilters.empty
          : (advancedFilters ?? this.advancedFilters),
      lookups: lookups ?? this.lookups,
      campaigns: campaigns ?? this.campaigns,
      outsideChannels: outsideChannels ?? this.outsideChannels,
      draggingLeadId: clearDrag
          ? null
          : (draggingLeadId ?? this.draggingLeadId),
      dragFromStage: clearDrag ? null : (dragFromStage ?? this.dragFromStage),
      lastMoveMessage: clearMoveMessage
          ? null
          : (lastMoveMessage ?? this.lastMoveMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    analytics,
    errorMessage,
    bottomNavIndex,
    leads,
    leadsLoading,
    deletedLeads,
    deletedLeadsLoading,
    stageFilter,
    advancedFilters,
    lookups,
    campaigns,
    outsideChannels,
    draggingLeadId,
    dragFromStage,
    lastMoveMessage,
  ];
}

class StageMovePayload {
  const StageMovePayload({
    this.quotationNumber,
    this.estimatedValue,
    this.finalDealValue,
    this.closeDate,
    this.feedbackNotes,
    this.lossReason,
    this.freezeConfirmed = false,
    this.skipConfirmed = false,
    this.negotiateConfirmed = false,
    this.closedWonSalesOrderConfirmed = false,
    this.openQuotationForm = false,
  });

  final String? quotationNumber;
  final double? estimatedValue;
  final double? finalDealValue;
  final DateTime? closeDate;
  final String? feedbackNotes;
  final LeadLossReason? lossReason;
  final bool freezeConfirmed;
  final bool skipConfirmed;
  final bool negotiateConfirmed;
  final bool closedWonSalesOrderConfirmed;
  final bool openQuotationForm;

  StageMovePayload copyWith({
    String? quotationNumber,
    double? estimatedValue,
    double? finalDealValue,
    DateTime? closeDate,
    String? feedbackNotes,
    LeadLossReason? lossReason,
    bool? freezeConfirmed,
    bool? skipConfirmed,
    bool? negotiateConfirmed,
    bool? closedWonSalesOrderConfirmed,
    bool? openQuotationForm,
  }) {
    return StageMovePayload(
      quotationNumber: quotationNumber ?? this.quotationNumber,
      estimatedValue: estimatedValue ?? this.estimatedValue,
      finalDealValue: finalDealValue ?? this.finalDealValue,
      closeDate: closeDate ?? this.closeDate,
      feedbackNotes: feedbackNotes ?? this.feedbackNotes,
      lossReason: lossReason ?? this.lossReason,
      freezeConfirmed: freezeConfirmed ?? this.freezeConfirmed,
      skipConfirmed: skipConfirmed ?? this.skipConfirmed,
      negotiateConfirmed: negotiateConfirmed ?? this.negotiateConfirmed,
      closedWonSalesOrderConfirmed:
          closedWonSalesOrderConfirmed ?? this.closedWonSalesOrderConfirmed,
      openQuotationForm: openQuotationForm ?? this.openQuotationForm,
    );
  }
}
