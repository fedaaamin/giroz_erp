import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

/// One CRM claim from `GET /api/claims/crm` `Data` items.
class CrmClaim extends Equatable {
  const CrmClaim({
    required this.claimCode,
    required this.name,
    required this.category,
    required this.description,
  });

  final String claimCode;
  final String name;
  final String category;
  final String description;

  factory CrmClaim.fromJson(Map<String, dynamic> json) {
    return CrmClaim(
      claimCode: jsonText(jsonAt(json, 'ClaimCode')),
      name: jsonText(jsonAt(json, 'Name')),
      category: jsonText(jsonAt(json, 'Category')),
      description: jsonText(jsonAt(json, 'Description')),
    );
  }

  @override
  List<Object?> get props => [claimCode, name, category, description];
}
