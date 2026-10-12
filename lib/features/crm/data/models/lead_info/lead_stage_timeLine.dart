
// ignore_for_file: file_names

import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_attachment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_move_comment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';

/// One recorded move of a lead between pipeline stages.
class LeadStageTimeLine extends Equatable {
  const LeadStageTimeLine({
    required this.id,
    required this.from,
    required this.to,
    required this.movedBy,
    required this.movedAt,
    this.fromLabel = '',
    this.toLabel = '',
    this.notes = const [],
    this.files = const [],
    this.comments = const [],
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
  final List<LeadMoveComment> comments;

  String get historyLineId => id;

  factory LeadStageTimeLine.fromJson(Map<String, dynamic> json) {
    final previous = jsonText(jsonAt(json, 'PreviousStatusTitle'));
    final current = jsonText(jsonAt(json, 'CurrentStatusTitle'));
    final comment = jsonText(jsonAt(json, 'Comment'));
    final movedBy = _movedBy(json);
    return LeadStageTimeLine(
      id: jsonText(jsonAt(json, 'Id')),
      from: LeadStage.fromPersisted(previous) ?? LeadStage.lead,
      to: LeadStage.fromPersisted(current) ?? LeadStage.lead,
      movedBy: movedBy,
      movedAt: jsonDate(jsonAt(json, 'EditDate')) ?? DateTime.now(),
      fromLabel: previous,
      toLabel: current,
      notes: comment.isEmpty ? const [] : [comment],
    );
  }

  String get fromDisplay => fromLabel.isEmpty ? from.badgeLabel : fromLabel;

  String get toDisplay => toLabel.isEmpty ? to.badgeLabel : toLabel;

  LeadStageTimeLine copyWith({
    String? id,
    LeadStage? from,
    LeadStage? to,
    String? movedBy,
    DateTime? movedAt,
    String? fromLabel,
    String? toLabel,
    List<String>? notes,
    List<LeadAttachment>? files,
    List<LeadMoveComment>? comments,
  }) {
    return LeadStageTimeLine(
      id: id ?? this.id,
      from: from ?? this.from,
      to: to ?? this.to,
      movedBy: movedBy ?? this.movedBy,
      movedAt: movedAt ?? this.movedAt,
      fromLabel: fromLabel ?? this.fromLabel,
      toLabel: toLabel ?? this.toLabel,
      notes: notes ?? this.notes,
      files: files ?? this.files,
      comments: comments ?? this.comments,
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
        comments,
      ];
}

String _movedBy(Map<String, dynamic> json) {
  final assigned = jsonText(jsonAt(json, 'AssignedUserName'));
  if (assigned.isNotEmpty) return assigned;
  final createdBy = jsonText(jsonAt(json, 'CreatedByName'));
  if (createdBy.isNotEmpty) return createdBy;
  return 'Admin';
}
