import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';
import 'package:giroz_erp/features/crm/data/models/crm_pipeline_stage.dart';

class CrmLeadLookups extends Equatable {
  const CrmLeadLookups({
    this.stages = const [],
    this.customers = const [],
    this.salesUsers = const [],
    this.deleteReasons = const [],
    this.leadSourceLookUp=const [],
  });

  static const empty = CrmLeadLookups();

  factory CrmLeadLookups.fromJson(Map<String, dynamic> json) {
    return CrmLeadLookups(
      stages: [
        for (final item in jsonMaps(jsonAt(json, 'StageLookUp')))
          CrmPipelineStage.fromJson(item),
      ],
      customers: [
        for (final item in jsonMaps(jsonAt(json, 'CustomerLookup')))
          CrmNamedOption.fromJson(item),
      ],
      salesUsers: [
        for (final item in jsonMaps(jsonAt(json, 'SalesUserLookUp')))
          CrmNamedOption.fromJson(item),
      ],
      leadSourceLookUp: [
        for(final item in jsonMaps(jsonAt(json,'LeadSourceLookUp')))
          CrmNamedOption.fromJson(item),
      ]
    );
  }

  final List<CrmPipelineStage> stages;
  final List<CrmNamedOption> customers;
  final List<CrmNamedOption> salesUsers;
  final List<CrmNamedOption> deleteReasons;
  final List<CrmNamedOption> leadSourceLookUp;

  @override
  List<Object?> get props => [stages, customers, salesUsers, deleteReasons,leadSourceLookUp];
}
