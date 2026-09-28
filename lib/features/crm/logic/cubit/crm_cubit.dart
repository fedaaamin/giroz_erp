import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/crm/data/models/crm_lead_lookups.dart';
import 'package:giroz_erp/features/crm/data/models/deleted_lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/data/models/lead_customer_key.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage_history.dart';
import 'package:giroz_erp/features/crm/data/repos/crm_repository.dart';
import 'package:giroz_erp/features/crm/logic/crm_lead_helpers.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_state.dart';

class CrmCubit extends Cubit<CrmState> {
  CrmCubit({required CrmRepository repository})
      : _repository = repository,
        super(const CrmState());

  final CrmRepository _repository;

  /// Drops a stale cards response if a newer `loadLeads` already started.
  int _leadsRequestId = 0;
  final _lifetime = LeadLifetimeCache();

  Future<void> load() async {
    emit(state.copyWith(status: CrmStatus.loading, clearError: true));
    try {
      final analytics = await _repository.getAnalytics();
      emit(
        state.copyWith(
          status: CrmStatus.success,
          analytics: analytics,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: CrmStatus.failure,
          errorMessage: _errorText(e, 'Failed to load CRM analytics'),
        ),
      );
    }
  }

  Future<void> loadSearchLookups() async {
    try {
      await _ensureStageLookups();
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          errorMessage: _errorText(e, 'Failed to load CRM lookups'),
        ),
      );
    }
  }

  /// Customers and users for search. Board columns stay the dashboard stages.
  Future<void> _ensureStageLookups() async {
    if (state.lookups.customers.isNotEmpty ||
        state.lookups.salesUsers.isNotEmpty) {
      return;
    }
    final lookups = await _repository.getLeadLookups();
    if (isClosed) return;
    final merged = CrmLeadLookups(
      stages: state.lookups.stages.isNotEmpty
          ? state.lookups.stages
          : lookups.stages,
      customers: lookups.customers,
      salesUsers: lookups.salesUsers,
      deleteReasons: state.lookups.deleteReasons,
    );
    emit(
      state.copyWith(
        lookups: merged,
        leads: leadsWithLookupStages(state.leads, merged),
      ),
    );
  }

  /// `GET /api/lead-dashboard/stages`. Card `StatusId` matches `StageId`.
  Future<void> _ensureBoardStages() async {
    if (state.lookups.stages.isNotEmpty) return;
    final stages = await _repository.getDashboardStages();
    if (isClosed) return;
    final merged = CrmLeadLookups(
      stages: stages,
      customers: state.lookups.customers,
      salesUsers: state.lookups.salesUsers,
      deleteReasons: state.lookups.deleteReasons,
    );
    emit(
      state.copyWith(
        lookups: merged,
        leads: leadsWithLookupStages(state.leads, merged),
      ),
    );
  }

  Future<void> loadDeleteReasons() async {
    if (state.lookups.deleteReasons.isNotEmpty) return;
    try {
      final reasons = await _repository.getDeleteReasons();
      if (isClosed) return;
      emit(
        state.copyWith(
          lookups: CrmLeadLookups(
            stages: state.lookups.stages,
            customers: state.lookups.customers,
            salesUsers: state.lookups.salesUsers,
            deleteReasons: reasons,
          ),
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          errorMessage: _errorText(e, 'Failed to load delete reasons'),
        ),
      );
    }
  }

  Future<void> loadCampaignLookups() async {
    if (state.campaigns.isNotEmpty) return;
    try {
      final campaigns = await _repository.getCampaignLookups();
      if (isClosed) return;
      emit(state.copyWith(campaigns: campaigns));
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          errorMessage: _errorText(e, 'Failed to load CRM campaigns'),
        ),
      );
    }
  }

  /// Leads tab. Loads stages first when they are still empty, then the cards.
  Future<void> openLeadsBoard() {
    if (state.lookups.stages.isNotEmpty &&
        state.leads.isNotEmpty &&
        !state.leadsLoading) {
      return Future.value();
    }
    return reloadLeads();
  }

  Future<void> loadLeads() => reloadLeads();

  Future<void> reloadLeads() async {
    if (isClosed) return;
    final requestId = ++_leadsRequestId;
    emit(state.copyWith(leadsLoading: true, clearError: true));
    try {
      await _ensureBoardStages();
      if (isClosed || requestId != _leadsRequestId) return;
      final leads = await _repository.getLeads(state.advancedFilters);
      if (isClosed || requestId != _leadsRequestId) return;
      emit(
        state.copyWith(
          leads: leadsWithLookupStages(leads, state.lookups),
          leadsLoading: false,
        ),
      );
    } catch (_) {
      if (isClosed || requestId != _leadsRequestId) return;
      emit(
        state.copyWith(
          leadsLoading: false,
          errorMessage: 'Failed to load leads',
        ),
      );
    }
  }

  Future<void> addMoveCommentToHistory({
    required String historyLineId,
    required String comment,
  }) {
    return _repository.addMoveComment(
      historyLineId: historyLineId,
      comment: comment,
    );
  }

  Future<Lead> loadLeadDetails(Lead lead) async {
    final history = await _repository.getLeadHistory(lead);
    final moves = <LeadStageHistoryEntry>[];
    for (final move in history) {
      moves.add(await _repository.getMoveComments(move));
    }
    final updated = lead.copyWith(stageHistory: moves);
    final leads = state.leads
        .map((e) => e.id == updated.id ? updated : e)
        .toList(growable: false);
    if (!isClosed) {
      emit(state.copyWith(leads: leads));
    }
    return updated;
  }

  void setBottomNavIndex(int index) {
    if (index == state.bottomNavIndex) return;
    emit(state.copyWith(bottomNavIndex: index));
    if (index == 1) {
      openLeadsBoard();
    }
    if (index == 2) {
      loadDeletedLeads();
    }
  }

  Lead? findLead(String leadId) {
    for (final item in state.leads) {
      if (item.id == leadId) return item;
    }
    return null;
  }

  void setStageFilter(LeadStage? stage) {
    if (stage == null) {
      emit(state.copyWith(clearStageFilter: true));
      return;
    }
    emit(state.copyWith(stageFilter: stage));
  }

  void clearStageFilter() => emit(state.copyWith(clearStageFilter: true));

  void applyAdvancedFilters(LeadAdvancedFilters filters) {
    emit(state.copyWith(advancedFilters: filters));
    reloadLeads();
  }

  void clearAdvancedFilters() {
    emit(state.copyWith(clearAdvancedFilters: true));
    reloadLeads();
  }

  double calculateTotalAmountForStage(LeadStage stage) {
    var total = 0.0;
    for (final lead in state.visibleLeads) {
      if (lead.stage == stage) total += lead.value;
    }
    return total;
  }

  String customerKeyForLead(Lead lead) => LeadCustomerKey.key(lead);

  double calculateLifetimeTotalForCustomer(String customerId) {
    return _lifetime.totalFor(customerId, state.leads);
  }

  int calculateLifetimeLeadCountForCustomer(String customerId) {
    return _lifetime.countFor(customerId, state.leads);
  }

  Future<Lead> addLead(Lead lead) async {
    final requestId = ++_leadsRequestId;

    if (!isClosed) {
      emit(
        state.copyWith(
          leads: [lead, ...state.leads.where((e) => e.id != lead.id)],
          leadsLoading: false,
          clearStageFilter: true,
          clearAdvancedFilters: true,
          clearError: true,
          lastMoveMessage: 'Lead created',
        ),
      );
    }

    final created = await _repository.addLead(lead);
    if (isClosed || requestId != _leadsRequestId) return created;

    final leads = List<Lead>.from(
      await _repository.getLeads(state.advancedFilters),
    );
    if (isClosed || requestId != _leadsRequestId) return created;

    emit(
      state.copyWith(
        leads: leadsWithLookupStages(
          [
            created,
            ...leads.where((e) => e.id != created.id),
          ],
          state.lookups,
        ),
        leadsLoading: false,
        clearStageFilter: true,
        clearAdvancedFilters: true,
      ),
    );
    return created;
  }

  Future<Lead> saveLead(Lead lead) async {
    final updated = await _repository.updateLead(lead);
    final exists = state.leads.any((e) => e.id == updated.id);
    final leads = exists
        ? state.leads
            .map((e) => e.id == updated.id ? updated : e)
            .toList(growable: false)
        : [updated, ...state.leads];
    if (!isClosed) {
      emit(state.copyWith(leads: leads, leadsLoading: false, clearError: true));
    }
    return updated;
  }

  Future<Lead?> linkLeadQuotation({
    required String leadId,
    required String quotationNumber,
    required double value,
  }) async {
    final lead = findLead(leadId);
    if (lead == null) return null;

    final updated = await _repository.updateLead(
      lead.copyWith(
        quotationNumber: quotationNumber.trim(),
        value: value,
      ),
    );
    final leads = state.leads
        .map((e) => e.id == updated.id ? updated : e)
        .toList(growable: false);
    if (!isClosed) {
      emit(
        state.copyWith(
          leads: leads,
          lastMoveMessage: 'Quotation linked to lead',
        ),
      );
    }
    return updated;
  }

  List<Lead> leadsWithLookupStages(
    List<Lead> leads,
    CrmLeadLookups lookups,
  ) {
    return mapLeadsToLookupStages(leads, lookups);
  }

  List<String> get deletionReasons {
    return [
      for (final reason in state.lookups.deleteReasons)
        if (reason.name.trim().isNotEmpty) reason.name.trim(),
    ];
  }

  int? deleteReasonIdOf(String reason) {
    return findDeleteReasonId(state.lookups.deleteReasons, reason);
  }

  Future<void> loadDeletedLeads({String criteria = ''}) async {
    try {
      final rows = await _repository.getDeletedLeads(criteria: criteria);
      if (isClosed) return;
      emit(state.copyWith(deletedLeads: rows));
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          errorMessage: _errorText(e, 'Failed to load deleted leads'),
        ),
      );
    }
  }

  Future<bool> deleteLead({
    required String leadId,
    required String deletionReason,
  }) async {
    final lead = findLead(leadId);
    if (lead == null || !lead.stage.canEditOrDelete) return false;

    final reason = deletionReason.trim();
    if (reason.isEmpty) return false;

    await _repository.deleteLead(
      id: leadId,
      deleteLeadReasonId: deleteReasonIdOf(reason),
      deleteDescription: reason,
    );
    await reloadLeads();
    await loadDeletedLeads();
    if (!isClosed) {
      emit(state.copyWith(lastMoveMessage: 'Lead deleted'));
    }
    return true;
  }

  Future<bool> restoreDeletedLead(String deletedLeadId) async {
    DeletedLead? deleted;
    for (final item in state.deletedLeads) {
      if (item.id == deletedLeadId) {
        deleted = item;
        break;
      }
    }
    if (deleted == null) return false;

    final restored = Lead(
      id: deleted.id,
      name: deleted.name,
      company: deleted.company,
      source: deleted.source,
      stage: LeadStage.lead,
      phone: deleted.phone,
      createdAt: DateTime.now(),
      owner: deleted.assignedTo,
      quotationNumber: deleted.code,
      value: deleted.value,
    );

    await addLead(restored);
    await loadDeletedLeads();
    if (!isClosed) {
      emit(state.copyWith(lastMoveMessage: 'Lead restored'));
    }
    return true;
  }

  bool permanentlyDeleteLead(String deletedLeadId) {
    final exists = state.deletedLeads.any((e) => e.id == deletedLeadId);
    if (!exists) return false;
    emit(
      state.copyWith(
        deletedLeads: state.deletedLeads
            .where((e) => e.id != deletedLeadId)
            .toList(growable: false),
        lastMoveMessage: 'Lead permanently deleted',
      ),
    );
    return true;
  }

  void startDrag(Lead lead) {
    emit(
      state.copyWith(
        draggingLeadId: lead.id,
        dragFromStage: lead.stage,
        clearMoveMessage: true,
      ),
    );
  }

  void endDrag() => emit(state.copyWith(clearDrag: true));

  List<StageMoveGate> gatesForMove(Lead lead, LeadStage target) {
    return StageTransitionPolicy.gatesFor(from: lead.stage, to: target);
  }

  bool canDropOn(LeadStage target) => state.canDropOn(target);

  Future<bool> moveLeadToStage({
    required String leadId,
    required LeadStage target,
    StageMovePayload payload = const StageMovePayload(),
    String? movedBy,
  }) async {
    final lead = findLead(leadId);
    if (lead == null) return false;

    final fromStage = lead.stage;
    final gates = StageTransitionPolicy.gatesFor(
      from: fromStage,
      to: target,
    );
    if (!payloadAllowsMove(gates, payload)) return false;

    try {
      await _ensureBoardStages();
    } catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            errorMessage: _errorText(e, 'Failed to load CRM lookups'),
          ),
        );
      }
      return false;
    }
    if (isClosed) return false;

    final statusId = pipelineStatusIdFor(target);
    if (statusId == null || statusId.isEmpty) return false;

    await _repository.moveLeadStatus(
      leadId: leadId,
      pipelineStatus: statusId,
      customerRating: lead.rating,
      confirmQuotation: payload.freezeConfirmed ||
          gates.contains(StageMoveGate.quotationDetails),
    );
    await reloadLeads();
    if (!isClosed) {
      emit(
        state.copyWith(
          clearDrag: true,
          lastMoveMessage: target.isClosed
              ? 'Customer leads merged and closed'
              : 'Lead moved to ${target.badgeLabel}',
        ),
      );
    }
    return true;
  }

  String? pipelineStatusIdFor(LeadStage stage) {
    String? fallback;
    for (final item in state.lookups.stages) {
      if (item.stage != stage || item.id.isEmpty) continue;
      if (item.sortOrder == 0) return item.id;
      fallback ??= item.id;
    }
    return fallback;
  }

  String _errorText(Object error, String fallback) {
    final text = error.toString().trim();
    return text.isEmpty ? fallback : error.toString();
  }
}
