
// ignore_for_file: file_names

import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';

class CrmPipelineStageLookUp extends Equatable {
  const CrmPipelineStageLookUp({
    required this.id,
    required this.title,
    required this.stage,
    this.sortOrder = 0,
    this.dueDay = 0,
    required this.closedLose,
    required this.isQuotation,
    required this.confirmQuotation,
    required this.isSalesOrder,
  });

  final String id;
  final String title;
  final LeadStage stage;
  final int sortOrder;
  final int dueDay;
  final bool closedLose;
  final bool isQuotation;
  final bool confirmQuotation;
  final bool isSalesOrder;

  /// `LookupForForm` → `StageLookUp`. `Value` is the card `StatusId`.
  /// `IntField` is board sort. Flags mark quotation / confirm / win / lose.
  factory CrmPipelineStageLookUp.fromJson(Map<String, dynamic> json) {
    final closedLose = jsonFlag(jsonAt(json, 'ClosedLose'));
    final isQuotation = jsonFlag(jsonAt(json, 'IsQuotation'));
    final confirmQuotation = jsonFlag(jsonAt(json, 'ConfirmQuotation'));
    final isSalesOrder = jsonFlag(jsonAt(json, 'IsSalesOrder'));
    final order = jsonInt(jsonAt(json, 'IntField'));
    return CrmPipelineStageLookUp(
      id: jsonText(jsonAt(json, 'Value')),
      title: jsonText(jsonAt(json, 'Text')),
      stage: leadStageFromFlags(
        closedLose: closedLose,
        isSalesOrder: isSalesOrder,
        isQuotation: isQuotation,
        confirmQuotation: confirmQuotation,
      ),
      sortOrder: order,
      dueDay: jsonInt(jsonAt(json, 'Dueday')),

      closedLose: closedLose,
      isQuotation: isQuotation,
      confirmQuotation: confirmQuotation,
      isSalesOrder: isSalesOrder,
    );
  }

  /// `GET /api/lead-dashboard/stages` row. `StageId` matches a card `StatusId`.
  factory CrmPipelineStageLookUp.fromDashboard(Map<String, dynamic> json) {
    final closedLose = jsonFlag(jsonAt(json, 'IsClosedLose'));
    final isQuotation = jsonFlag(jsonAt(json, 'IsQuotation'));
    final confirmQuotation = jsonFlag(jsonAt(json, 'ConfirmQuotation'));
    final isSalesOrder = jsonFlag(jsonAt(json, 'IsSalesOrder'));
    final closedWin = jsonFlag(jsonAt(json, 'IsClosedWin'));
    return CrmPipelineStageLookUp(
      id: jsonText(jsonAt(json, 'StageId')),
      title: jsonText(jsonAt(json, 'StageName')),
      stage: leadStageFromFlags(
        closedLose: closedLose,
        isSalesOrder: isSalesOrder || closedWin,
        isQuotation: isQuotation,
        confirmQuotation: confirmQuotation,
      ),
      sortOrder: jsonInt(jsonAt(json, 'IntField')),
      closedLose: closedLose,
      isQuotation: isQuotation,
      confirmQuotation: confirmQuotation,
      isSalesOrder: isSalesOrder,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        stage,
        sortOrder,
        dueDay,
        closedLose,
        isQuotation,
        confirmQuotation,
        isSalesOrder,
      ];
}

/// Stage type from API bool flags only — never from `Text` / language.
LeadStage leadStageFromFlags({
  required bool closedLose,
  required bool isSalesOrder,
  required bool isQuotation,
  required bool confirmQuotation,
}) {
  if (closedLose) return LeadStage.closedLost;
  if (isSalesOrder) return LeadStage.closedWon;
  if (confirmQuotation) return LeadStage.negotiate;
  if (isQuotation) return LeadStage.quotation;
  return LeadStage.lead;
}
