part of 'crm_cubit.dart';

// Deleted leads tab + soft delete.

mixin CrmCubitDeleted on Cubit<CrmState>, CrmCubitLookups, CrmCubitLeads {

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
    final card = findLead(leadId);
    if (card == null || !canEditOrDelete(card)) return false;

    final reason = deletionReason.trim();
    if (reason.isEmpty) return false;

    await _repository.deleteLead(
      id: leadId,
      deleteLeadReasonId: deleteReasonIdOf(reason),
      deleteDescription: reason,
    );
    await Future.wait([
      reloadLeads(soft: true),
      loadDeletedLeads(),
    ]);
    if (!isClosed) {
      emit(state.copyWith(lastMoveMessage: 'Lead deleted'));
    }
    return true;
  }
}
