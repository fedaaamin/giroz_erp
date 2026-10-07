import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/core/networking/api_exception.dart';
import 'package:giroz_erp/features/crm/data/models/crm_lead_lookups.dart';
import 'package:giroz_erp/features/crm/data/models/crm_pipeline_stage.dart';
import 'package:giroz_erp/features/crm/data/models/deleted_lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/data/models/lead_customer_key.dart';
import 'package:giroz_erp/features/crm/data/models/lead_history_details.dart';
import 'package:giroz_erp/features/crm/data/models/lead_move_comment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage_history.dart';
import 'package:giroz_erp/features/crm/data/repos/crm_repository.dart';
import 'package:giroz_erp/features/crm/logic/crm_lead_helpers.dart';
import 'package:giroz_erp/features/crm/logic/lead_history_mapping.dart';
import 'package:giroz_erp/features/crm/logic/cubit/crm_state.dart';

class CrmCubit extends Cubit<CrmState> {
  CrmCubit({required CrmRepository repository})
    : _repository = repository,
      super(const CrmState());

  final CrmRepository _repository;

  /// Drops a stale cards response if a newer `loadLeads` already started.
  int _leadsRequestId = 0;
  bool _form2LookupsLoaded = false;
  final _lifetime = LeadLifetimeCache();

  Future<void> load() async {
    emit(state.copyWith(status: CrmStatus.loading, clearError: true));
    try {
      final analytics = await _repository.getAnalytics();
      emit(state.copyWith(status: CrmStatus.success, analytics: analytics));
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

  /// Customers and users for search. Board columns stay `StageLookUp`.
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
      leadSourceLookUp: lookups.leadSourceLookUp,
    );
    emit(
      state.copyWith(
        lookups: merged,
        leads: leadsWithLookupStages(state.leads, merged),
      ),
    );
  }

  /// `GET /api/leads/LookupForForm` `StageLookUp`. `Value` matches card `StatusId`.
  Future<void> _ensureBoardStages() async {
    if (state.lookups.stages.isNotEmpty) return;
    final lookups = await _repository.getLeadLookups();
    if (isClosed) return;
    final merged = CrmLeadLookups(
      stages: lookups.stages,
      customers: state.lookups.customers.isNotEmpty
          ? state.lookups.customers
          : lookups.customers,
      salesUsers: state.lookups.salesUsers.isNotEmpty
          ? state.lookups.salesUsers
          : lookups.salesUsers,
      deleteReasons: state.lookups.deleteReasons,
      leadSourceLookUp: state.lookups.leadSourceLookUp.isNotEmpty
          ? state.lookups.leadSourceLookUp
          : lookups.leadSourceLookUp,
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
    if (_form2LookupsLoaded) return;
    try {
      final lookup = await _repository.getCampaignLookups();
      if (isClosed) return;
      _form2LookupsLoaded = true;
      emit(
        state.copyWith(
          campaigns: lookup.campaigns,
          outsideChannels: lookup.outsideChannels,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          errorMessage: _errorText(e, 'Failed to load campaign lookups'),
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
      // Always load full list. Advanced search filters locally in visibleLeads.
      final leads = await _repository.getLeads(LeadAdvancedFilters.empty);
      if (isClosed || requestId != _leadsRequestId) return;
      final mapped = leadsWithLookupStages(leads, state.lookups);
      if (isClosed || requestId != _leadsRequestId) return;
      emit(state.copyWith(leads: mapped, leadsLoading: false));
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

  Future<void> updateLeadComment({
    required String commentId,
    required String commentText,
  }) {
    return _repository.updateLeadComment(
      commentId: commentId,
      commentText: commentText,
    );
  }

  Future<void> deleteLeadComment(String commentId) {
    return _repository.deleteLeadComment(commentId);
  }

  Future<LoadedLeadDetails> loadLeadDetails(Lead lead) async {
    final details = await _repository.getLeadHistory(lead);
    final item = historyItemFor(details, lead.id);
    final draftMoves = item?.moves ?? const <LeadStageHistoryEntry>[];
    final moves = await _movesWithApiComments(draftMoves);
    final merged = _mergedLead(lead, details, item, moves);
    final customerLeads = historyCustomerLeads(
      details: details,
      board: state.leads,
      opened: merged,
      lookups: state.lookups,
    );
    final updated = _openedLead(customerLeads, merged);
    _storeOpenedLead(updated);
    return LoadedLeadDetails(lead: updated, customerLeads: customerLeads);
  }

  Future<List<LeadStageHistoryEntry>> _movesWithApiComments(
    List<LeadStageHistoryEntry> moves,
  ) async {
    final next = <LeadStageHistoryEntry>[];
    for (final move in moves) {
      next.add(await _moveWithApiComments(move));
    }
    return next;
  }

  /// `move.id` is `CustomerLeadHistories.Id`, not the `HistoryList` lead id.
  Future<LeadStageHistoryEntry> _moveWithApiComments(
    LeadStageHistoryEntry move,
  ) async {
    final comments = await _commentsForHistoryLine(move.id);
    if (comments.isEmpty) return move;
    return movesWithComments([move], comments).first;
  }

  Future<List<LeadMoveComment>> _commentsForHistoryLine(
    String historyLineId,
  ) async {
    if (historyLineId.trim().isEmpty) return const [];
    try {
      return await _repository.getLeadComments(historyLineId);
    } on ApiException {
      return const [];
    }
  }

  Lead _mergedLead(
    Lead lead,
    LeadHistoryDetails details,
    LeadHistoryItem? item,
    List<LeadStageHistoryEntry> moves,
  ) {
    if (item == null) return lead.copyWith(stageHistory: moves);
    return mergeHistoryItem(
      card: lead,
      item: item,
      details: details,
      moves: moves,
    );
  }

  Lead _openedLead(List<Lead> customerLeads, Lead merged) {
    for (final lead in customerLeads) {
      if (lead.id == merged.id) return lead;
    }
    return merged;
  }

  void _storeOpenedLead(Lead updated) {
    final leads = [
      for (final lead in state.leads)
        if (lead.id == updated.id) updated else lead,
    ];
    if (isClosed) return;
    emit(state.copyWith(leads: leads));
  }

  void setBottomNavIndex(int index) {
    if (index == state.bottomNavIndex) return;
    emit(
      state.copyWith(
        bottomNavIndex: index,
        leadsLoading: _loadingLeadsTab(index),
        deletedLeadsLoading: _loadingDeletedTab(index),
      ),
    );
    if (index == 1) openLeadsBoard();
    if (index == 2) openDeletedLeads();
  }

  bool? _loadingLeadsTab(int index) {
    if (index != 1 || state.leads.isNotEmpty) return null;
    return true;
  }

  bool? _loadingDeletedTab(int index) {
    if (index != 2 || state.deletedLeads.isNotEmpty) return null;
    return true;
  }

  bool canEditOrDelete(Lead lead) =>
      canEditOrDeleteLead(lead, state.lookups.stages);

  Lead? findLead(String leadId) {
    for (final item in state.leads) {
      if (item.id == leadId) return item;
    }
    return null;
  }

  void setStageFilter(String? statusId) {
    if (statusId == null || statusId.isEmpty) {
      emit(state.copyWith(clearStageFilter: true));
      return;
    }
    emit(state.copyWith(stageFilter: statusId));
  }

  void clearStageFilter() => emit(state.copyWith(clearStageFilter: true));

  /// Local only — no API call. UI reads `state.visibleLeads`.
  void applyAdvancedFilters(LeadAdvancedFilters filters) {
    emit(state.copyWith(advancedFilters: filters));
  }

  void clearAdvancedFilters() {
    emit(state.copyWith(clearAdvancedFilters: true));
  }

  double calculateTotalAmountForStage(String statusId) {
    var total = 0.0;
    for (final lead in state.advancedFilteredLeads) {
      if (lead.pipelineStatusId == statusId) total += lead.value;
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

    final created = await _repository.addLead(lead);
    if (isClosed || requestId != _leadsRequestId) return created;

    final leads = List<Lead>.from(
      await _repository.getLeads(LeadAdvancedFilters.empty),
    );
    if (isClosed || requestId != _leadsRequestId) return created;

    // Prefer server list. Only prepend create response when it has a real id
    // not already returned by getLeads (avoids empty-id + API-row duplicates).
    final createdId = created.id.trim();
    final alreadyInList =
        createdId.isNotEmpty && leads.any((e) => e.id == createdId);
    final next = alreadyInList || createdId.isEmpty
        ? leads
        : [created, ...leads];

    emit(
      state.copyWith(
        leads: leadsWithLookupStages(next, state.lookups),
        leadsLoading: false,
        clearStageFilter: true,
        clearAdvancedFilters: true,
        clearError: true,
        lastMoveMessage: 'Lead created',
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

    final amount = value > 0 ? value : lead.value;
    final patched = lead.copyWith(
      quotationNumber: quotationNumber.trim(),
      value: amount,
    );
    try {
      await _repository.updateLead(patched);
    } catch (_) {
      // Keep local link even if PUT shape differs; cards reload is source of truth.
    }

    // Never replace board lead with PUT fromJson (expects LeadId, often empty Id).
    final leads = [
      for (final item in state.leads)
        if (item.id == leadId) patched else item,
    ];
    final mapped = leadsWithLookupStages(leads, state.lookups);
    if (!isClosed) {
      emit(
        state.copyWith(
          leads: mapped,
          lastMoveMessage: 'Quotation linked to lead',
        ),
      );
    }
    await reloadLeads();
    return findLead(leadId) ?? patched;
  }

  List<Lead> leadsWithLookupStages(List<Lead> leads, CrmLeadLookups lookups) {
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

  /// Deleted tab. Skips network when list already in memory.
  Future<void> openDeletedLeads() {
    if (state.deletedLeads.isNotEmpty && !state.deletedLeadsLoading) {
      return Future.value();
    }
    return loadDeletedLeads();
  }

  Future<void> loadDeletedLeads({String criteria = ''}) async {
    if (isClosed) return;
    emit(state.copyWith(deletedLeadsLoading: true, clearError: true));
    try {
      final rows = await _repository.getDeletedLeads(criteria: criteria);
      if (isClosed) return;
      emit(state.copyWith(deletedLeads: rows, deletedLeadsLoading: false));
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          deletedLeadsLoading: false,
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
    if (lead == null || !canEditOrDelete(lead)) return false;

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
      company: '',
      customerName: deleted.company,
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

  List<StageMoveGate> gatesForMove(Lead lead, CrmPipelineStage column) {
    final from = _columnById(lead.pipelineStatusId);
    final stages = state.boardStages;
    if (blocksMovePastQuotationWithoutQuote(
      lead: lead,
      target: column,
      stages: stages,
    )) {
      return const [StageMoveGate.quotationRequired];
    }
    return StageTransitionPolicy.gatesFor(
      from: from?.stage ?? lead.stage,
      to: column.stage,
      toIsQuotation: column.isQuotation,
      toConfirmQuotation: column.confirmQuotation,
      toIsSalesOrder: column.isSalesOrder,
      fromSortOrder: from?.sortOrder,
      toSortOrder: column.sortOrder,
      skipsStages: from == null
          ? null
          : _boardSkipsStages(from: from, to: column),
      toIsClosedLose: column.closedLose,
    );
  }

  bool canDropOn(CrmPipelineStage target) => state.canDropOn(target);

  bool _boardSkipsStages({
    required CrmPipelineStage from,
    required CrmPipelineStage to,
  }) {
    for (final stage in state.boardStages) {
      if (stage.sortOrder > from.sortOrder && stage.sortOrder < to.sortOrder) {
        return true;
      }
    }
    return false;
  }

  Future<bool> moveLeadToStage({
    required String leadId,
    required LeadStage target,
    StageMovePayload payload = const StageMovePayload(),
    String? statusId,
    String? movedBy,
  }) async {
    final lead = findLead(leadId);
    if (lead == null) return false;

    final fromStage = lead.stage;
    final column = _columnById(statusId);
    final fromColumn = _columnById(lead.pipelineStatusId);
    if (column != null &&
        blocksMovePastQuotationWithoutQuote(
          lead: lead,
          target: column,
          stages: state.boardStages,
        )) {
      return false;
    }
    final gates = column == null
        ? StageTransitionPolicy.gatesFor(
            from: fromColumn?.stage ?? fromStage,
            to: target,
            toIsQuotation: false,
            toConfirmQuotation: false,
            toIsSalesOrder: false,
            fromSortOrder: fromColumn?.sortOrder,
            toSortOrder: null,
            skipsStages: null,
            toIsClosedLose: false,
          )
        : gatesForMove(lead, column);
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

    final pipelineStatus = statusId ?? pipelineStatusIdFor(target);
    if (pipelineStatus == null || pipelineStatus.isEmpty) return false;

    await _repository.moveLeadStatus(
      leadId: leadId,
      pipelineStatus: pipelineStatus,
      customerRating: lead.rating,
      confirmQuotation:
          (column?.confirmQuotation ?? false) && payload.freezeConfirmed,
    );
    await reloadLeads();
    if (!isClosed) {
      emit(
        state.copyWith(
          clearDrag: true,
          lastMoveMessage: target.isClosed
              ? 'Customer leads merged and closed'
              : 'Lead moved to ${column?.title ?? target.badgeLabel}',
        ),
      );
    }
    return true;
  }

  CrmPipelineStage? _columnById(String? statusId) {
    if (statusId == null || statusId.isEmpty) return null;
    for (final item in state.lookups.stages) {
      if (item.id == statusId) return item;
    }
    return null;
  }

  String? pipelineStatusIdFor(LeadStage stage) {
    for (final item in state.lookups.stages) {
      if (item.sortOrder < 0) continue;
      if (item.stage != stage || item.id.isEmpty) continue;
      return item.id;
    }
    return null;
  }

  String _errorText(Object error, String fallback) {
    final text = error.toString().trim();
    return text.isEmpty ? fallback : error.toString();
  }
}
