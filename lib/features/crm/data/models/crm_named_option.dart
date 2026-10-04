import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

class CrmNamedOption extends Equatable {
  const CrmNamedOption({
    required this.id,
    required this.name,
    required this.campaignId,
  });

  final String id;
  final String name;
  final String campaignId;

  factory CrmNamedOption.fromJson(Map<String, dynamic> json) {
    return CrmNamedOption(
      id: jsonText(jsonAt(json, 'Value')),
      name: jsonText(
        jsonAt(json, 'Text')
      ),
      campaignId: jsonText(jsonAt(json, 'EntityStringId')),
    );
  }

  factory CrmNamedOption.fromDeleteReason(Map<String, dynamic> json) {
    return CrmNamedOption(
      id: jsonText(jsonAt(json, 'Value')),
      name: jsonText(jsonAt(json, 'Text')),
      campaignId: jsonText(jsonAt(json, 'EntityStringId')),
    );
  }

  @override
  List<Object?> get props => [id, name, campaignId];
}
