import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

class CrmNamedOption extends Equatable {
  const CrmNamedOption({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  factory CrmNamedOption.fromJson(Map<String, dynamic> json) {
    return CrmNamedOption(
      id: jsonText(jsonAt(json, 'Id')),
      name: jsonText(
        jsonAt(json, 'Name') ??
            jsonAt(json, 'UserName') ??
            jsonAt(json, 'Title') ??
            jsonAt(json, 'Description'),
      ),
    );
  }

  factory CrmNamedOption.fromDeleteReason(Map<String, dynamic> json) {
    return CrmNamedOption(
      id: jsonText(jsonAt(json, 'Id')),
      name: jsonText(jsonAt(json, 'Description')),
    );
  }

  @override
  List<Object?> get props => [id, name];
}
