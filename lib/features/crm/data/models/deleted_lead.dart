import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

/// Soft-deleted CRM lead shown on the Deleted Leads tab.
class DeletedLead extends Equatable {
  const DeletedLead({
    required this.id,
    required this.name,
    required this.company,
    required this.code,
    required this.deletionReason,
    required this.deletedAt,
    required this.assignedTo,
    required this.value,
    this.currency = 'EGP',
    this.phone = '',
    this.source = 'Website',
  });

  final String id;
  final String name;
  final String company;
  final String code;
  final String deletionReason;
  final DateTime deletedAt;
  final String assignedTo;
  final double value;
  final String currency;

  final String phone;
  final String source;

  String get displayTitle =>
      company.trim().isNotEmpty ? company : name;

  factory DeletedLead.fromJson(Map<String, dynamic> json) {
    final customer = jsonMap(jsonAt(json, 'Customer'));
    final campaign = jsonMap(jsonAt(json, 'Campaign'));
    final assigned = jsonMap(jsonAt(json, 'AssignedUser'));
    final reason = jsonMap(jsonAt(json, 'DeleteLeadReason'));
    final customerName = jsonText(
      customer == null ? null : jsonAt(customer, 'Name'),
    );
    final companyName = jsonText(jsonAt(json, 'CompanyName'));
    final deleteDescription = jsonText(jsonAt(json, 'DeleteLeadDescription'));
    final deleteReason = jsonText(
      reason == null ? null : jsonAt(reason, 'Description'),
    );
    return DeletedLead(
      id: jsonText(jsonAt(json, 'Id')),
      name: jsonText(jsonAt(json, 'Title')),
      company: customerName.isEmpty ? companyName : customerName,
      code: jsonText(jsonAt(json, 'Number')),
      deletionReason: deleteReason.isEmpty ? deleteDescription : deleteReason,
      deletedAt:
          jsonDate(
            jsonAt(json, 'UpdatedAtUtc') ?? jsonAt(json, 'UpdatedAt'),
          ) ??
          DateTime.now(),
      assignedTo: jsonText(
        assigned == null
            ? null
            : (jsonAt(assigned, 'UserName') ?? jsonAt(assigned, 'Name')),
      ),
      value: jsonNumber(jsonAt(json, 'AmountTargeted')),
      phone: jsonText(jsonAt(json, 'CompanyPhoneNumber')),
      source: jsonText(campaign == null ? null : jsonAt(campaign, 'Title')),
    );
  }

  DeletedLead copyWith({
    String? id,
    String? name,
    String? company,
    String? code,
    String? deletionReason,
    DateTime? deletedAt,
    String? assignedTo,
    double? value,
    String? currency,
    String? phone,
    String? source,
  }) {
    return DeletedLead(
      id: id ?? this.id,
      name: name ?? this.name,
      company: company ?? this.company,
      code: code ?? this.code,
      deletionReason: deletionReason ?? this.deletionReason,
      deletedAt: deletedAt ?? this.deletedAt,
      assignedTo: assignedTo ?? this.assignedTo,
      value: value ?? this.value,
      currency: currency ?? this.currency,
      phone: phone ?? this.phone,
      source: source ?? this.source,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        company,
        code,
        deletionReason,
        deletedAt,
        assignedTo,
        value,
        currency,
        phone,
        source,
      ];
}
