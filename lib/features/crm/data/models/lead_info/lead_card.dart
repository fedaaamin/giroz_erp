import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';

/// One row from `GET /api/leads/cards`.
class LeadCard extends Equatable {
  const LeadCard({
    required this.id,
    required this.title,
    required this.customerName,
    required this.customerId,
    required this.assignedUserName,
    required this.fromSourceName,
    required this.campaignName,
    required this.campaignChannelName,
    required this.fromText,
    required this.channelName,
    required this.targetAmount,
    required this.closedAmount,
    required this.closedLoseAmount,
    required this.rating,
    required this.quotationId,
    required this.quotationNumber,
    required this.quotationIsConfirmed,
    required this.statusId,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.companyCurrencySign,
  });

  final String id;
  final String title;
  final String customerName;
  final String customerId;
  final String assignedUserName;
  final String fromSourceName;
  final String campaignName;
  final String campaignChannelName;
  final String fromText;
  final String channelName;
  final double targetAmount;
  final double closedAmount;
  final double closedLoseAmount;
  final int rating;
  final String quotationId;
  final String quotationNumber;
  final bool quotationIsConfirmed;
  final String statusId;
  final DateTime? createdAtUtc;
  final DateTime? updatedAtUtc;
  final String companyCurrencySign;

  /// Customer label for cards. Falls back to title.
  String get displayCustomerName {
    if (customerName.trim().isNotEmpty) return customerName.trim();
    return title.trim();
  }

  /// Campaign → from-source name → free text.
  String get source {
    if (campaignName.trim().isNotEmpty) return campaignName.trim();
    if (fromSourceName.trim().isNotEmpty) return fromSourceName.trim();
    return fromText.trim();
  }

  /// Initials of [assignedUserName] for kanban avatars.
  String get ownerInitial {
    final parts = assignedUserName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get initial {
    final name = displayCustomerName;
    if (name.isEmpty) return '?';
    return name[0].toUpperCase();
  }

  factory LeadCard.fromJson(Map<String, dynamic> json) {
    return LeadCard(
      id: jsonText(jsonAt(json, 'LeadId')),
      title: jsonText(jsonAt(json, 'LeadTitle')),
      customerName: jsonText(jsonAt(json, 'LeadCustomerName')),
      customerId: jsonText(jsonAt(json, 'CustomerId')),
      assignedUserName: jsonText(jsonAt(json, 'AssignedUserName')),
      fromSourceName: jsonText(jsonAt(json, 'FromSourceName')),
      campaignName: jsonText(jsonAt(json, 'CampaignName')),
      campaignChannelName: jsonText(jsonAt(json, 'CampaignChannelName')),
      fromText: jsonText(jsonAt(json, 'FromText')),
      channelName: jsonText(jsonAt(json, 'ChannelName')),
      targetAmount: jsonNumber(jsonAt(json, 'TargetAmount')),
      closedAmount: jsonNumber(jsonAt(json, 'ClosedAmount')),
      closedLoseAmount: jsonNumber(jsonAt(json, 'ClosedLoseAmount')),
      rating: jsonInt(jsonAt(json, 'Rating')),
      quotationId: jsonText(jsonAt(json, 'QuotationId')),
      quotationNumber: jsonText(jsonAt(json, 'QuotationNumber')),
      quotationIsConfirmed: jsonFlag(jsonAt(json, 'QuotationIsConfirmed')),
      statusId: jsonText(jsonAt(json, 'StatusId')),
      createdAtUtc: jsonDate(jsonAt(json, 'CreatedAtUtc')),
      updatedAtUtc: jsonDate(jsonAt(json, 'UpdatedAtUtc')),
      companyCurrencySign: jsonText(jsonAt(json, 'CompanyCurrencySign')),
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    customerName,
    customerId,
    assignedUserName,
    fromSourceName,
    campaignName,
    campaignChannelName,
    fromText,
    channelName,
    targetAmount,
    closedAmount,
    closedLoseAmount,
    rating,
    quotationId,
    quotationNumber,
    quotationIsConfirmed,
    statusId,
    createdAtUtc,
    updatedAtUtc,
    companyCurrencySign,
  ];
}
