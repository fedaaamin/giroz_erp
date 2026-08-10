import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_stage.dart';

/// One recorded move of a lead between pipeline stages.
class LeadStageHistoryEntry extends Equatable {
  const LeadStageHistoryEntry({
    required this.id,
    required this.from,
    required this.to,
    required this.movedBy,
    required this.movedAt,
  });

  final String id;
  final LeadStage from;
  final LeadStage to;
  final String movedBy;
  final DateTime movedAt;

  @override
  List<Object?> get props => [id, from, to, movedBy, movedAt];
}
