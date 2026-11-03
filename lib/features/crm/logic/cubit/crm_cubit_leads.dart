part of 'crm_cubit.dart';

// Board leads: load / filters / add / save.

mixin CrmCubitLeads on Cubit<CrmState>, CrmCubitLookups {
  int get _leadsRequestId;
  set _leadsRequestId(int value);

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

  Future<void> reloadLeads({bool soft = false}) async {
    if (isClosed) return;
    final requestId = ++_leadsRequestId;
    final keepBoard = soft && state.leads.isNotEmpty;
    emit(
      state.copyWith(
        leadsLoading: keepBoard ? false : true,
        clearError: true,
      ),
    );
    try {
      await _ensureBoardStages();
      if (isClosed || requestId != _leadsRequestId) return;
      final leads = await _repository.getLeads(LeadAdvancedFilters.empty);
      if (isClosed || requestId != _leadsRequestId) return;
      emit(state.copyWith(leads: leads, leadsLoading: false));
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

  bool canEditOrDelete(LeadCard card) =>
      canEditOrDeleteCard(card, state.lookups.stages);

  LeadCard? findLead(String leadId) {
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

  String customerKeyForCard(LeadCard card) => LeadCustomerKey.cardKey(card);

  Future<void> addLead(LeadWriteRequest request) async {
    final requestId = ++_leadsRequestId;

    await _repository.addLead(request);
    if (isClosed || requestId != _leadsRequestId) return;

    final leads = await _repository.getLeads(LeadAdvancedFilters.empty);
    if (isClosed || requestId != _leadsRequestId) return;

    emit(
      state.copyWith(
        leads: leads,
        leadsLoading: false,
        clearStageFilter: true,
        clearAdvancedFilters: true,
        clearError: true,
        lastMoveMessage: 'Lead created',
      ),
    );
  }

  Future<void> saveLead(LeadWriteRequest request) async {
    await _repository.updateLead(request);
    await reloadLeads(soft: true);
  }
}
