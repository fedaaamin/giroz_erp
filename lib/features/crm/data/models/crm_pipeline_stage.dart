import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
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
    this.isSalesOrder = false,
  });

  final String id;
  final String title;
  final LeadStage stage;
  final int sortOrder;
  final bool closedLose;
  final bool isQuotation;
  final bool confirmQuotation;
  final bool isSalesOrder;

  /// `LookupForForm` → `StageLookUp`. `Value` is the card `StatusId`.
  factory CrmPipelineStage.fromJson(Map<String, dynamic> json) {
    final title = jsonText(jsonAt(json, 'Text'));
    final closedLose = jsonFlag(jsonAt(json, 'ClosedLose'));
    final isSalesOrder = jsonFlag(jsonAt(json, 'IsSalesOrder'));
    final disabled = jsonFlag(jsonAt(json, 'Disabled'));
    final stage = lookUpLeadStage(
      title: title,
      closedLose: closedLose,
      isSalesOrder: isSalesOrder,
    );
    final order = jsonInt(jsonAt(json, 'IntField'));
    return CrmPipelineStage(
      id: jsonText(jsonAt(json, 'Value')),
      title: title,
      stage: stage ?? LeadStage.lead,
      sortOrder: disabled ? -1 : order,
      closedLose: closedLose,
      isQuotation: jsonFlag(jsonAt(json, 'IsQuotation')),
      confirmQuotation: jsonFlag(jsonAt(json, 'ConfirmQuotation')),
      isSalesOrder: isSalesOrder,
    );
  }

  /// `GET /api/lead-dashboard/stages` row. `StageId` matches a card `StatusId`.
  factory CrmPipelineStage.fromDashboard(Map<String, dynamic> json) {
    final name = jsonText(jsonAt(json, 'StageName'));
    final closedLose = jsonFlag(jsonAt(json, 'IsClosedLoseStage'));
    final closedWin = jsonFlag(jsonAt(json, 'IsClosedWinStage'));
    final column = leadStageForDashboard(
      name: name,
      closedWin: closedWin,
      closedLose: closedLose,
    );
    return CrmPipelineStage(
      id: jsonText(jsonAt(json, 'StageId')),
      title: name,
      stage: column ?? LeadStage.lead,
      sortOrder: column == null ? 1 : 0,
      closedLose: closedLose,
      isQuotation: jsonFlag(jsonAt(json, 'IsQuotationStage')),
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        stage,
        sortOrder,
        closedLose,
        isQuotation,
        confirmQuotation,
        isSalesOrder,
      ];
}

/// Known `StageLookUp` names map to a pipeline column. Other names still show.
LeadStage? lookUpLeadStage({
  required String title,
  required bool closedLose,
  required bool isSalesOrder,
}) {
  if (closedLose) return LeadStage.closedLost;
  if (isSalesOrder) return LeadStage.closedWon;
  return LeadStage.fromPersisted(title);
}

/// Board column for one dashboard stage. Unknown names stay off the move id.
LeadStage? leadStageForDashboard({
  required String name,
  required bool closedWin,
  required bool closedLose,
}) {
  if (closedLose) return LeadStage.closedLost;
  if (closedWin) return LeadStage.closedWon;
  final fromName = LeadStage.fromPersisted(name);
  if (fromName != null) return fromName;
  final text = name.trim();
  if (text.contains('خسار')) return LeadStage.closedLost;
  if (text.contains('غلق') || text.contains('اغلاق') || text.contains('إغلاق')) {
    return LeadStage.closedWon;
  }
  if (text.contains('تفاوض')) return LeadStage.negotiate;
  if (text.contains('عرض')) return LeadStage.quotation;
  if (text.contains('ثاني')) return LeadStage.secondAct;
  if (text.contains('أول') || text.contains('اول')) return LeadStage.firstAct;
  if (text.contains('محتمل')) return LeadStage.lead;
  return null;
}
