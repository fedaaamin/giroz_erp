import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';

class CrmPipelineStage extends Equatable {
  const CrmPipelineStage({
    required this.id,
    required this.title,
    required this.stage,
    this.sortOrder = 0,
    this.closedLose = false,
    this.isQuotation = false,
    this.confirmQuotation = false,
  });

  final String id;
  final String title;
  final LeadStage stage;
  final int sortOrder;
  final bool closedLose;
  final bool isQuotation;
  final bool confirmQuotation;

  @override
  List<Object?> get props => [
        id,
        title,
        stage,
        sortOrder,
        closedLose,
        isQuotation,
        confirmQuotation,
      ];
}
