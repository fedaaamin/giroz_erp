
// ignore_for_file: file_names

import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

class CrmLookupModel extends Equatable {
  const CrmLookupModel({
    required this.id,
    required this.name,
     this.campaignId="",
  });

  final String id;
  final String name;
  final String campaignId;

  factory CrmLookupModel.fromJson(Map<String, dynamic> json) {
    return CrmLookupModel(
      id: jsonText(jsonAt(json, 'Value')),
      name: jsonText(
        jsonAt(json, 'Text')
      ),
      campaignId: jsonText(jsonAt(json, 'EntityStringId')),
    );
  }

  factory CrmLookupModel.fromDeleteReason(Map<String, dynamic> json) {
    return CrmLookupModel(
      id: jsonText(jsonAt(json, 'Value')),
      name: jsonText(jsonAt(json, 'Text')),
    );
  }

  @override
  List<Object?> get props => [id, name, campaignId];
}
