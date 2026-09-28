import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/crm/data/models/crm_analytics.dart';
import 'package:giroz_erp/features/crm/data/models/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/crm_lead_lookups.dart';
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
    this.stageFilter,
    this.advancedFilters = LeadAdvancedFilters.empty,
    this.lookups = CrmLeadLookups.empty,
    this.campaigns = const [],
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
  final LeadStage? stageFilter;
  final LeadAdvancedFilters advancedFilters;
  final CrmLeadLookups lookups;
  final List<CrmCampaignLookup> campaigns;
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

  List<Lead> get visibleLeads {
    Iterable<Lead> result = leads;
    if (stageFilter != null) {
      result = result.where((e) => e.stage == stageFilter);
    }
    return result.toList(growable: false);
  }

  int countFor(LeadStage stage) =>
      leads.where((e) => e.stage == stage).length;

  /// Columns `GET /api/lead-dashboard/stages` actually returned.
  List<LeadStage> get boardStages {
    final present = <LeadStage>{
      for (final item in lookups.stages)
        if (item.sortOrder == 0) item.stage,
    };
    return [
      for (final stage in LeadStage.values)
        if (present.contains(stage)) stage,
    ];
  }

  String railLabelFor(LeadStage stage) {
    for (final item in lookups.stages) {
      if (item.stage == stage && item.title.isNotEmpty) return item.title;
    }
    return stage.railLabel;
  }

  bool canDropOn(LeadStage target) {
    final from = dragFromStage;
    if (from == null) return false;
    return StageTransitionPolicy.canDrop(from: from, to: target);
  }

  CrmState copyWith({
    CrmStatus? status,
    CrmAnalytics? analytics,
    String? errorMessage,
    int? bottomNavIndex,
    List<Lead>? leads,
    bool? leadsLoading,
    List<DeletedLead>? deletedLeads,
    LeadStage? stageFilter,
    LeadAdvancedFilters? advancedFilters,
    CrmLeadLookups? lookups,
    List<CrmCampaignLookup>? campaigns,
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
      stageFilter:
          clearStageFilter ? null : (stageFilter ?? this.stageFilter),
      advancedFilters: clearAdvancedFilters
          ? LeadAdvancedFilters.empty
          : (advancedFilters ?? this.advancedFilters),
      lookups: lookups ?? this.lookups,
      campaigns: campaigns ?? this.campaigns,
      draggingLeadId:
          clearDrag ? null : (draggingLeadId ?? this.draggingLeadId),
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
        stageFilter,
        advancedFilters,
        lookups,
        campaigns,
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
