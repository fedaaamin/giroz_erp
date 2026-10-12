part of 'crm_cubit.dart';

// Lead details: history / comments / edit seed.

mixin CrmCubitDetails on Cubit<CrmState> {
  CrmRepository get _repository;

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

  Future<LeadDetails> loadLeadDetails(LeadCard card) async {
    final column = state.stageById[card.statusId];
    final details = await _repository.getLeadHistory(
      leadId: card.id,
      customerId: card.customerId,
      statusId: card.statusId,
      isClosed: column?.stage.isClosed ?? false,
    );
    final item = historyItemFor(details, card.id);
    final draftMoves = item?.moves ?? const <LeadStageTimeLine>[];
    final moves = await _movesWithApiComments(draftMoves);
    return detailsWithCommentedMoves(details, card.id, moves);
  }

  /// History seed for edit form — no comment fan-out.
  Future<LeadWriteRequest> loadLeadForEdit(LeadCard card) async {
    final column = state.stageById[card.statusId];
    final isClosed = column?.stage.isClosed ?? false;
    final details = await _repository.getLeadHistory(
      leadId: card.id,
      customerId: card.customerId,
      statusId: card.statusId,
      isClosed: isClosed,
    );
    final item = historyItemFor(details, card.id);
    if (item == null) {
      return LeadWriteRequest.fromCard(card, isClosed: isClosed);
    }
    return LeadWriteRequest.fromDetailsItem(
      item,
      details,
      card: card,
      isClosed: isClosed,
    );
  }

  Future<List<LeadStageTimeLine>> _movesWithApiComments(
    List<LeadStageTimeLine> moves,
  ) async {
    final next = <LeadStageTimeLine>[];
    for (final move in moves) {
      next.add(await _moveWithApiComments(move));
    }
    return next;
  }

  /// `move.id` is `CustomerLeadHistories.Id`, not the `HistoryList` lead id.
  Future<LeadStageTimeLine> _moveWithApiComments(
    LeadStageTimeLine move,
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
}
