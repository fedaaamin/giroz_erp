import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_display.dart';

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
    required this.isOverdue,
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
  final bool isOverdue;
  final DateTime? createdAtUtc;
  final DateTime? updatedAtUtc;
  final String companyCurrencySign;

  /// Customer label for cards. Falls back to title.
  String get displayCustomerName => leadDisplayCustomerName(
        customerName: customerName,
        title: title,
      );

  /// Campaign → from-source name → free text.
  String get source => leadSourceLabel(
        campaignName: campaignName,
        fromSourceName: fromSourceName,
        fromText: fromText,
      );

  /// Initials of [assignedUserName] for kanban avatars.
  String get ownerInitial => leadOwnerInitials(assignedUserName);

  String get initial => leadFirstInitial(displayCustomerName);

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
      isOverdue: jsonFlag(jsonAt(json, 'IsOverdue')),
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
    isOverdue,
    createdAtUtc,
    updatedAtUtc,
    companyCurrencySign,
  ];
}
