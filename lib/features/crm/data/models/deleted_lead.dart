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

    required this.assignedTo,
    required this.value,
    this.currency = 'EGP',
    this.phone = '',
    this.source = 'Website',
    required this.status,
  });

  final String id;
  final String name;
  final String company;
  final String code;
  final String deletionReason;
  final String assignedTo;
  final double value;
  final String currency;
  final String status;
  final String phone;
  final String source;

  String get displayTitle => company.trim().isNotEmpty ? company : name;

  factory DeletedLead.fromJson(Map<String, dynamic> json) {
    final reason = jsonMap(jsonAt(json, 'DeleteLeadReason'));
    final deleteDescription = jsonText(jsonAt(json, 'DisplayReasonName'));
    final deleteReason = jsonText(
      reason == null ? null : jsonAt(reason, 'DeleteLeadDescription'),
    );

    final campaign = jsonText(jsonAt(json, 'DisplayCampaignName')).trim();
    final campaignChannel = jsonText(
      jsonAt(json, 'DisplayCampaignChannelName'),
    ).trim();
    final outChannel = jsonText(jsonAt(json, 'DisplayOutChannelName')).trim();

    final source = campaign.isNotEmpty
        ? campaign
        : campaignChannel.isNotEmpty
        ? campaignChannel
        : outChannel;

    return DeletedLead(
      id: jsonText(jsonAt(json, 'Id')),
      name: jsonText(jsonAt(json, 'Title')),
      company: jsonText(jsonAt(json, 'CustomerName')),
      code: jsonText(jsonAt(json, 'Number')),
      deletionReason: deleteReason.isEmpty ? deleteDescription : deleteReason,
      assignedTo: jsonText(jsonAt(json, 'DisplayAssignedUserName')),
      value: jsonNumber(jsonAt(json, 'AmountTargeted')),
      phone: jsonText(jsonAt(json, 'CompanyPhoneNumber')),
      source: source,
      status: jsonText(jsonAt(json, 'DisplayStatus')),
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
    String? status,
  }) {
    return DeletedLead(
      id: id ?? this.id,
      name: name ?? this.name,
      company: company ?? this.company,
      code: code ?? this.code,
      deletionReason: deletionReason ?? this.deletionReason,

      assignedTo: assignedTo ?? this.assignedTo,
      value: value ?? this.value,
      currency: currency ?? this.currency,
      phone: phone ?? this.phone,
      source: source ?? this.source,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    company,
    code,
    deletionReason,
    assignedTo,
    value,
    currency,
    phone,
    source,
  ];
}
