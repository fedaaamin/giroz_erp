part of 'crm_cubit.dart';

// Stage drag / gates / move.

mixin CrmCubitStage on Cubit<CrmState>, CrmCubitLookups, CrmCubitLeads {
  void startDrag(LeadCard card) {
    final fromStage = state.stageById[card.statusId]?.stage;
    emit(
      state.copyWith(
        draggingLeadId: card.id,
        dragFromStage: fromStage,
        clearMoveMessage: true,
      ),
    );
  }

  void endDrag() => emit(state.copyWith(clearDrag: true));

  List<StageMoveGate> gatesForMove(
    LeadCard card,
    CrmPipelineStageLookUp column,
  ) {
    final from = _columnById(card.statusId);
    final stages = state.boardStages;
    if (blocksCardMovePastQuotationWithoutQuote(
      card: card,
      target: column,
      stages: stages,
    )) {
      return const [StageMoveGate.quotationRequired];
    }
    return StageTransitionPolicy.gatesFor(
      from: from?.stage ?? LeadStage.lead,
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

  bool _boardSkipsStages({
    required CrmPipelineStageLookUp from,
    required CrmPipelineStageLookUp to,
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
    final card = findLead(leadId);
    if (card == null) return false;

    final fromColumn = _columnById(card.statusId);
    final fromStage = fromColumn?.stage ?? LeadStage.lead;
    final column = _columnById(statusId);
    if (column != null &&
        blocksCardMovePastQuotationWithoutQuote(
          card: card,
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
        : gatesForMove(card, column);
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
      customerRating: card.rating,
      confirmQuotation:
          _companyAllowsConfirmQuotation() &&
          (column?.confirmQuotation ?? false) &&
          payload.freezeConfirmed,
    );
    await reloadLeads(soft: true);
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

  bool _companyAllowsConfirmQuotation() {
    return sl<CompanyConfigCubit>().state.modules.confirmQuotationInCrm;
  }

  CrmPipelineStageLookUp? _columnById(String? statusId) {
    if (statusId == null || statusId.isEmpty) return null;
    return state.stageById[statusId];
  }

  String? pipelineStatusIdFor(LeadStage stage) {
    for (final item in state.lookups.stages) {
      if (item.stage != stage || item.id.isEmpty) continue;
      return item.id;
    }
    return null;
  }
}
