import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/lead_attachment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';

/// One recorded move of a lead between pipeline stages.
class LeadStageHistoryEntry extends Equatable {
  const LeadStageHistoryEntry({
    required this.id,
    required this.from,
    required this.to,
    required this.movedBy,
    required this.movedAt,
    this.fromLabel = '',
    this.toLabel = '',
    this.notes = const [],
    this.files = const [],
  });

  final String id;
  final LeadStage from;
  final LeadStage to;
  final String movedBy;
  final DateTime movedAt;
  final String fromLabel;
  final String toLabel;
  final List<String> notes;
  final List<LeadAttachment> files;

  String get historyLineId => id;

  factory LeadStageHistoryEntry.fromJson(Map<String, dynamic> json) {
    final previous = jsonText(jsonAt(json, 'PreviousDisplayStatus'));
    final current = jsonText(jsonAt(json, 'CurrentDisplayStatus'));
    final comment = jsonText(jsonAt(json, 'Comment'));
    final userName = jsonText(
      jsonAt(json, 'UserName') ?? jsonAt(json, 'CreatedByUser'),
    );
    return LeadStageHistoryEntry(
      id: jsonText(jsonAt(json, 'Id')),
      from: LeadStage.fromPersisted(previous) ?? LeadStage.lead,
      to: LeadStage.fromPersisted(current) ?? LeadStage.lead,
      movedBy: userName.isEmpty ? 'Admin' : userName,
      movedAt:
          jsonDate(jsonAt(json, 'CreatedAtUtc') ?? jsonAt(json, 'CreatedAt')) ??
          DateTime.now(),
      fromLabel: previous,
      toLabel: current,
      notes: comment.isEmpty ? const [] : [comment],
    );
  }

  String get fromDisplay => fromLabel.isEmpty ? from.badgeLabel : fromLabel;

  String get toDisplay => toLabel.isEmpty ? to.badgeLabel : toLabel;

  LeadStageHistoryEntry copyWith({
    String? id,
    LeadStage? from,
    LeadStage? to,
    String? movedBy,
    DateTime? movedAt,
    String? fromLabel,
    String? toLabel,
    List<String>? notes,
    List<LeadAttachment>? files,
  }) {
    return LeadStageHistoryEntry(
      id: id ?? this.id,
      from: from ?? this.from,
      to: to ?? this.to,
      movedBy: movedBy ?? this.movedBy,
      movedAt: movedAt ?? this.movedAt,
      fromLabel: fromLabel ?? this.fromLabel,
      toLabel: toLabel ?? this.toLabel,
      notes: notes ?? this.notes,
      files: files ?? this.files,
    );
  }

  @override
  List<Object?> get props => [
        id,
        from,
        to,
        movedBy,
        movedAt,
        fromLabel,
        toLabel,
        notes,
        files,
      ];
}
