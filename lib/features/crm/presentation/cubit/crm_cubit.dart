import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_advanced_filters.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage_history.dart';
import 'package:giroz_erp/features/crm/domain/usecases/crm_usecases.dart';
import 'package:giroz_erp/features/crm/presentation/cubit/crm_state.dart';

class CrmCubit extends Cubit<CrmState> {
  CrmCubit({
    required GetCrmAnalytics getCrmAnalytics,
    required GetLeads getLeads,
    required AddLead addLeadUseCase,
    required UpdateLead updateLead,
  })  : _getCrmAnalytics = getCrmAnalytics,
        _getLeads = getLeads,
        _addLeadUseCase = addLeadUseCase,
        _updateLead = updateLead,
        super(const CrmState());

  final GetCrmAnalytics _getCrmAnalytics;
  final GetLeads _getLeads;
  final AddLead _addLeadUseCase;
  final UpdateLead _updateLead;

  int _leadsRequestId = 0;

  Future<void> load() async {
    emit(state.copyWith(status: CrmStatus.loading, clearError: true));
    try {
      final analytics = await _getCrmAnalytics();
      emit(
        state.copyWith(
          status: CrmStatus.success,
          analytics: analytics,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: CrmStatus.failure,
          errorMessage: 'Failed to load CRM analytics',
        ),
      );
    }
  }

  Future<void> loadLeads() async {
    if (isClosed) return;
    final requestId = ++_leadsRequestId;
    emit(state.copyWith(leadsLoading: true, clearError: true));
    try {
      final leads = await _getLeads();
      if (isClosed || requestId != _leadsRequestId) return;
      emit(
        state.copyWith(
          leads: List<Lead>.from(leads),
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

  void setBottomNavIndex(int index) {
    if (index == state.bottomNavIndex) return;
    emit(state.copyWith(bottomNavIndex: index));
    if (index == 1 && state.leads.isEmpty && !state.leadsLoading) {
      loadLeads();
    }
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
  }

  void clearAdvancedFilters() =>
      emit(state.copyWith(clearAdvancedFilters: true));

  Future<Lead> addLead(Lead lead) async {
    // Invalidate in-flight loadLeads so a stale response can't wipe the new card.
    final requestId = ++_leadsRequestId;

    // Show the card immediately, then persist.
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

    final created = await _addLeadUseCase(lead);
    if (isClosed || requestId != _leadsRequestId) return created;

    final leads = List<Lead>.from(await _getLeads());
    if (isClosed || requestId != _leadsRequestId) return created;

    emit(
      state.copyWith(
        leads: [
          created,
          ...leads.where((e) => e.id != created.id),
        ],
        leadsLoading: false,
        clearStageFilter: true,
        clearAdvancedFilters: true,
      ),
    );
    return created;
  }

  Future<Lead> saveLead(Lead lead) async {
    final updated = await _updateLead(lead);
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

  /// Applies a stage move after UI collected any required payload.
  Future<bool> moveLeadToStage({
    required String leadId,
    required LeadStage target,
    StageMovePayload payload = const StageMovePayload(),
    String? movedBy,
  }) async {
    Lead? lead;
    for (final item in state.leads) {
      if (item.id == leadId) {
        lead = item;
        break;
      }
    }
    if (lead == null) return false;

    final fromStage = lead.stage;
    final gates = StageTransitionPolicy.gatesFor(
      from: fromStage,
      to: target,
    );
    if (gates.contains(StageMoveGate.blocked)) return false;

    if (gates.contains(StageMoveGate.quotationDetails)) {
      final qtn = payload.quotationNumber?.trim() ?? '';
      if (qtn.isEmpty || (payload.estimatedValue ?? 0) <= 0) {
        return false;
      }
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

    final actor = (movedBy ?? lead.owner).trim().isEmpty
        ? 'Admin'
        : (movedBy ?? lead.owner).trim();
    final historyEntry = LeadStageHistoryEntry(
      id: 'sh-${DateTime.now().microsecondsSinceEpoch}',
      from: fromStage,
      to: target,
      movedBy: actor,
      movedAt: DateTime.now(),
    );

    var next = lead.copyWith(
      stage: target,
      stageHistory: <LeadStageHistoryEntry>[
        historyEntry,
        ...lead.stageHistory,
      ],
    );

    if (gates.contains(StageMoveGate.quotationDetails)) {
      next = next.copyWith(
        quotationNumber: payload.quotationNumber!.trim(),
        value: payload.estimatedValue,
      );
    }
    if (gates.contains(StageMoveGate.quotationFreeze)) {
      next = next.copyWith(quotationFrozen: true);
    }
    if (gates.contains(StageMoveGate.closedWonDetails)) {
      next = next.copyWith(
        value: payload.finalDealValue,
        closeDate: payload.closeDate,
        feedbackNotes: payload.feedbackNotes,
        clearLossReason: true,
      );
    }
    if (gates.contains(StageMoveGate.closedLostReason)) {
      next = next.copyWith(
        lossReason: payload.lossReason,
        closeDate: payload.closeDate ?? DateTime.now(),
        feedbackNotes: payload.feedbackNotes,
      );
    }

    final updated = await _updateLead(next);
    final leads = state.leads
        .map((e) => e.id == updated.id ? updated : e)
        .toList(growable: false);

    emit(
      state.copyWith(
        leads: leads,
        clearDrag: true,
        lastMoveMessage: 'Lead moved to ${target.badgeLabel}',
      ),
    );
    return true;
  }
}
