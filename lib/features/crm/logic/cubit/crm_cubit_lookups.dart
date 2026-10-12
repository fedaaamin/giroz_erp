part of 'crm_cubit.dart';

// Lookups: StageLookUp / form2 / delete reasons.

mixin CrmCubitLookups on Cubit<CrmState> {
  CrmRepository get _repository;
  bool get _form2LookupsLoaded;
  set _form2LookupsLoaded(bool value);
  String _errorText(Object error, String fallback);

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
    final merged = CrmLeadFilterLookups(
      stages: state.lookups.stages.isNotEmpty
          ? state.lookups.stages
          : lookups.stages,
      customers: lookups.customers,
      salesUsers: lookups.salesUsers,
      deleteReasons: state.lookups.deleteReasons,
      leadSourceLookUp: lookups.leadSourceLookUp,
    );
    emit(state.copyWith(lookups: merged));
  }

  /// `GET /api/leads/LookupForForm` `StageLookUp`. `Value` matches card `StatusId`.
  Future<void> _ensureBoardStages() async {
    if (state.lookups.stages.isNotEmpty) return;
    final lookups = await _repository.getLeadLookups();
    if (isClosed) return;
    final merged = CrmLeadFilterLookups(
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
    emit(state.copyWith(lookups: merged));
  }

  Future<void> loadDeleteReasons() async {
    if (state.lookups.deleteReasons.isNotEmpty) return;
    try {
      final reasons = await _repository.getDeleteReasons();
      if (isClosed) return;
      emit(
        state.copyWith(
          lookups: CrmLeadFilterLookups(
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

  List<String> get deletionReasons {
    return [
      for (final reason in state.lookups.deleteReasons)
        if (reason.name.trim().isNotEmpty) reason.name.trim(),
    ];
  }

  int? deleteReasonIdOf(String reason) {
    return findDeleteReasonId(state.lookups.deleteReasons, reason);
  }
}
