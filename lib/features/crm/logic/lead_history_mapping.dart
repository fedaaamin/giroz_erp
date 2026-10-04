import 'package:giroz_erp/features/crm/data/models/crm_lead_lookups.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_attachment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_history_details.dart';
import 'package:giroz_erp/features/crm/data/models/lead_move_comment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage_history.dart';
import 'package:giroz_erp/features/crm/logic/crm_lead_helpers.dart';

class LoadedLeadDetails {
  const LoadedLeadDetails({
    required this.lead,
    required this.customerLeads,
  });

  final Lead lead;
  final List<Lead> customerLeads;
}

LeadHistoryItem? historyItemFor(LeadHistoryDetails details, String leadId) {
  final focused = details.focusedLead;
  if (focused != null) return focused;
  for (final item in details.leads) {
    if (item.id == leadId) return item;
  }
  return null;
}

Lead mergeHistoryItem({
  required Lead card,
  required LeadHistoryItem item,
  required LeadHistoryDetails details,
  required List<LeadStageHistoryEntry> moves,
}) {
  final base = leadFromHistoryItem(item, details, card);
  return base.copyWith(stageHistory: moves);
}

List<Lead> historyCustomerLeads({
  required LeadHistoryDetails details,
  required List<Lead> board,
  required Lead opened,
  required CrmLeadLookups lookups,
}) {
  final rows = _historyRows(details, board, opened);
  return mapLeadsToLookupStages(rows, lookups);
}

Lead leadFromHistoryItem(
  LeadHistoryItem item,
  LeadHistoryDetails details,
  Lead? card,
) {
  final base = card ?? _blankLead(item, details);
  return base.copyWith(
    name: _textOr(item.title, base.name),
    company: _companyName(item, details, base.company),
    customerName: _customerName(item, details, base.customerName),
    phone: _customerPhone(item, details, base.phone),
    source: _sourceOr(item, base.source),
    owner: _textOr(item.assignedUserName, base.owner),
    value: item.amountTargeted,
    amountClosed: item.amountClosed,
    closedLoseAmount: item.closedLoseAmount,
    number: _textOr(item.number, base.number),
    vendorName: item.vendorName,
    vendorPhone: item.vendorPhone,
    customerId: _customerId(item, details, base.customerId),
    pipelineStatusId: _textOr(item.pipelineStatusId, base.pipelineStatusId),
    campaignId: _textOr(item.campaignId, base.campaignId),
    campaignChannelId: _textOr(item.campaignChannelId, base.campaignChannelId),
    channelId: _textOr(item.channelId, base.channelId),
    assignedUserId: _textOr(item.assignedUserId, base.assignedUserId),
    fromSource: item.fromSourceId == 0 ? base.fromSource : item.fromSourceId,
    fromOther: _textOr(item.fromText, base.fromOther),
    createdAt: item.createdAt,
    stageHistory: item.moves,
    salesOrders: item.salesOrders,
  );
}

List<Lead> _historyRows(
  LeadHistoryDetails details,
  List<Lead> board,
  Lead opened,
) {
  if (details.leads.isEmpty) return [opened];
  final rows = [
    for (final item in details.leads)
      item.id == opened.id
          ? opened
          : leadFromHistoryItem(item, details, _boardLead(board, item.id)),
  ];
  if (rows.any((lead) => lead.id == opened.id)) return rows;
  return [opened, ...rows];
}

Lead? _boardLead(List<Lead> board, String leadId) {
  for (final lead in board) {
    if (lead.id == leadId) return lead;
  }
  return null;
}

Lead _blankLead(LeadHistoryItem item, LeadHistoryDetails details) {
  return Lead(
    id: item.id,
    name: _textOr(item.title, details.customerName),
    company: _companyName(item, details, ''),
    customerName: _customerName(item, details, ''),
    source: _sourceOr(item, ''),
    stage: LeadStage.lead,
    createdAt: item.createdAt,
  );
}

String _companyName(
  LeadHistoryItem item,
  LeadHistoryDetails details,
  String fallback,
) {
  return _textOr(item.companyName, _textOr(details.companyName, fallback));
}

String _customerName(
  LeadHistoryItem item,
  LeadHistoryDetails details,
  String fallback,
) {
  return _textOr(item.customerName, _textOr(details.customerName, fallback));
}

String _customerPhone(LeadHistoryItem item, LeadHistoryDetails details, String fallback) {
  return _textOr(item.customerPhone, _textOr(details.customerPhone, fallback));
}

String _customerId(LeadHistoryItem item, LeadHistoryDetails details, String fallback) {
  return _textOr(item.customerId, _textOr(details.customerId, fallback));
}

String _sourceOr(LeadHistoryItem item, String fallback) {
  if (item.campaignName.isNotEmpty) return item.campaignName;
  if (item.campaignChannelName.isNotEmpty) return item.campaignChannelName;
  if (item.channelName.isNotEmpty) return item.channelName;
  if (item.fromSourceName.isNotEmpty) return item.fromSourceName;
  return _textOr(item.fromText, fallback);
}

String _textOr(String value, String fallback) {
  final text = value.trim();
  if (text.isEmpty) return fallback;
  return text;
}

List<LeadStageHistoryEntry> movesWithComments(
  List<LeadStageHistoryEntry> moves,
  List<LeadMoveComment> comments,
) {
  if (comments.isEmpty) return moves;
  return [
    for (final move in moves) _moveWithComments(move, comments),
  ];
}

LeadStageHistoryEntry _moveWithComments(
  LeadStageHistoryEntry move,
  List<LeadMoveComment> comments,
) {
  final matched = [
    for (final comment in comments)
      if (comment.historyId == move.id) comment,
  ];
  if (matched.isEmpty) return move;
  return move.copyWith(
    files: _filesWithComments(move.files, matched),
    comments: matched,
  );
}

List<LeadAttachment> _filesWithComments(
  List<LeadAttachment> files,
  List<LeadMoveComment> comments,
) {
  return [
    ...files,
    for (final comment in comments) ...comment.attachments,
  ];
}

Lead leadWithoutComment(Lead lead, LeadMoveComment comment) {
  return lead.copyWith(
    stageHistory: [
      for (final entry in lead.stageHistory)
        _entryWithoutComment(entry, comment),
    ],
  );
}

LeadStageHistoryEntry _entryWithoutComment(
  LeadStageHistoryEntry entry,
  LeadMoveComment comment,
) {
  return entry.copyWith(
    comments: [
      for (final item in entry.comments)
        if (!_sameId(item.id, comment.id)) item,
    ],
    notes: _notesWithoutText(entry.notes, comment.text),
    files: _filesWithoutComment(entry.files, comment),
  );
}

bool _sameId(String left, String right) {
  return left.trim().toLowerCase() == right.trim().toLowerCase();
}

List<String> _notesWithoutText(List<String> notes, String text) {
  final removed = text.trim();
  if (removed.isEmpty) return notes;
  return [
    for (final note in notes)
      if (note.trim() != removed) note,
  ];
}

List<LeadAttachment> _filesWithoutComment(
  List<LeadAttachment> files,
  LeadMoveComment comment,
) {
  final removedIds = {
    for (final file in comment.attachments)
      if (file.id.trim().isNotEmpty) file.id,
  };
  if (removedIds.isEmpty) return files;
  return [
    for (final file in files)
      if (!removedIds.contains(file.id)) file,
  ];
}
