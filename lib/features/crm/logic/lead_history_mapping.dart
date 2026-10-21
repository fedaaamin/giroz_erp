import 'package:giroz_erp/features/crm/data/models/lead_info/lead_attachment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details_item.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_move_comment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_stage_timeLine.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';

/// Sibling / related open — thin card from history row.
LeadCard leadCardFromDetailsItem(LeadDetailsItem item) {
  return LeadCard(
    id: item.id,
    title: item.title,
    customerName: item.customerName,
    customerId: item.customerId,
    assignedUserName: item.assignedUserName,
    fromSourceName: item.fromSourceName,
    campaignName: item.campaignName,
    campaignChannelName: item.campaignChannelName,
    fromText: item.fromText,
    channelName: item.channelName,
    targetAmount: item.amountTargeted,
    closedAmount: item.amountClosed,
    closedLoseAmount: item.closedLoseAmount,
    rating: 0,
    quotationId: '',
    quotationNumber: '',
    quotationIsConfirmed: false,
    statusId: item.pipelineStatusId,
    isOverdue: false,
    createdAtUtc: item.createdAt,
    updatedAtUtc: null,
    companyCurrencySign: '',
  );
}

LeadDetailsItem? historyItemFor(LeadDetails details, String leadId) {
  return details.itemFor(leadId);
}

/// Attach API comments onto timeline moves (no `Lead` conversion).
LeadDetails detailsWithCommentedMoves(
  LeadDetails details,
  String leadId,
  List<LeadStageTimeLine> moves,
) {
  final focused = historyItemFor(details, leadId);
  if (focused == null) return details;
  final updatedFocused = focused.copyWith(moves: moves);
  final leads = [
    for (final item in details.leads)
      if (item.id == leadId) updatedFocused else item,
  ];
  return details.copyWith(focusedLead: updatedFocused, leads: leads);
}

LeadDetailsItem itemWithoutComment(
  LeadDetailsItem item,
  LeadMoveComment comment,
) {
  return item.copyWith(
    moves: [
      for (final entry in item.moves) _entryWithoutComment(entry, comment),
    ],
  );
}

List<LeadStageTimeLine> movesWithComments(
  List<LeadStageTimeLine> moves,
  List<LeadMoveComment> comments,
) {
  if (comments.isEmpty) return moves;
  return [
    for (final move in moves) _moveWithComments(move, comments),
  ];
}

LeadStageTimeLine _moveWithComments(
  LeadStageTimeLine move,
  List<LeadMoveComment> comments,
) {
  final matched = [
    for (final comment in comments)
      if (comment.historyId == move.id) comment,
  ];
  if (matched.isEmpty) return move;
  return move.copyWith(
    files: [
      ...move.files,
      for (final comment in matched) ...comment.attachments,
    ],
    comments: matched,
  );
}

LeadStageTimeLine _entryWithoutComment(
  LeadStageTimeLine entry,
  LeadMoveComment comment,
) {
  return entry.copyWith(
    comments: [
      for (final item in entry.comments)
        if (!_sameId(item.id, comment.id)) item,
    ],
    notes: [
      for (final note in entry.notes)
        if (note.trim() != comment.text.trim()) note,
    ],
    files: [
      for (final file in entry.files)
        if (!comment.attachments.any((a) => a.id == file.id)) file,
    ],
  );
}

bool _sameId(String left, String right) {
  return left.trim().toLowerCase() == right.trim().toLowerCase();
}

double closedAmountFromDetails({
  required LeadDetails details,
  required Map<String, CrmPipelineStageLookUp> stageById,
}) {
  final id = details.customerId.trim();
  if (id.isEmpty) return 0;
  var total = 0.0;
  for (final item in details.leads) {
    final stage = stageById[item.pipelineStatusId]?.stage;
    if (stage == null || !stage.isClosed) continue;
    if (item.customerId.trim() != id && details.customerId.trim() != id) {
      continue;
    }
    total += item.amountClosed != 0 ? item.amountClosed : item.closedLoseAmount;
  }
  return total;
}

List<LeadAttachment> attachmentsFromMoves(List<LeadStageTimeLine> moves) {
  return [
    for (final move in moves) ...[
      ...move.files,
      for (final comment in move.comments) ...comment.attachments,
    ],
  ];
}
