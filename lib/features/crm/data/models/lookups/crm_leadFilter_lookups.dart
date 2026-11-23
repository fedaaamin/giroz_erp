// ignore_for_file: file_names

import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/CrmLookupModel.dart';
import 'package:giroz_erp/features/crm/data/models/lookups/crm_pipeline_stageLookup.dart';

class CrmLeadFilterLookups extends Equatable {
  const CrmLeadFilterLookups({
    this.stages = const [],
    this.customers = const [],
    this.salesUsers = const [],
    this.deleteReasons = const [],
    this.leadSourceLookUp = const [],
  });

  static const empty = CrmLeadFilterLookups();

  factory CrmLeadFilterLookups.fromJson(Map<String, dynamic> json) {
    return CrmLeadFilterLookups(
      stages: [
        for (final item in jsonMaps(jsonAt(json, 'StageLookUp')))
          CrmPipelineStageLookUp.fromJson(item),
      ],
      customers: [
        for (final item in jsonMaps(jsonAt(json, 'CustomerLookup')))
          CrmLookupModel.fromJson(item),
      ],
      salesUsers: [
        for (final item in jsonMaps(jsonAt(json, 'SalesUserLookUp')))
          CrmLookupModel.fromJson(item),
      ],
      leadSourceLookUp: [
        for (final item in jsonMaps(jsonAt(json, 'LeadSourceLookUp')))
          CrmLookupModel.fromJson(item),
      ],
    );
  }

  final List<CrmPipelineStageLookUp> stages;
  final List<CrmLookupModel> customers;
  final List<CrmLookupModel> salesUsers;
  final List<CrmLookupModel> deleteReasons;
  final List<CrmLookupModel> leadSourceLookUp;

  @override
  List<Object?> get props => [
    stages,
    customers,
    salesUsers,
    deleteReasons,
    leadSourceLookUp,
  ];
}
