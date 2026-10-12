import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_history_sales_order.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_stage_timeLine.dart';

/// One lead row inside `HistoryList` / `LeadWithHistory`.
///
/// Field map for juniors:
/// - **Identity:** [id], [number], [title], [pipelineStatusId], [createdAt]
/// - **Amounts:** [amountTargeted], [amountClosed], [closedLoseAmount]
/// - **Customer:** [customerId], [customerName], [companyName], [customerPhone]
/// - **Assignee:** [assignedUserId], [assignedUserName]
/// - **Source ids:** [fromSourceId], [campaignId], [campaignChannelId], [channelId]
/// - **Source names:** [fromSourceName], [campaignName], [campaignChannelName],
///   [channelName], [fromText] (see [source] getter)
/// - **Vendor:** [vendorName], [vendorPhone]
/// - **Nested:** [moves] timeline, [salesOrders]
///
/// Board UI reads `LeadCard`. Writes use `LeadWriteRequest`.
class LeadDetailsItem extends Equatable {
  const LeadDetailsItem({
    required this.id,
    required this.number,
    required this.title,
    required this.amountTargeted,
    required this.amountClosed,
    required this.closedLoseAmount,
    required this.createdAt,
    required this.pipelineStatusId,
    required this.customerId,
    required this.customerName,
    required this.companyName,
    required this.customerPhone,
    required this.assignedUserId,
    required this.assignedUserName,
    required this.fromSourceId,
    required this.campaignId,
    required this.campaignChannelId,
    required this.channelId,
    required this.fromSourceName,
    required this.campaignName,
    required this.campaignChannelName,
    required this.channelName,
    required this.fromText,
    required this.vendorName,
    required this.vendorPhone,
    required this.moves,
    required this.salesOrders,
  });

  final String id;
  final String number;
  final String title;
  final double amountTargeted;
  final double amountClosed;
  final double closedLoseAmount;
  final DateTime createdAt;
  final String pipelineStatusId;
  final String customerId;
  final String customerName;
  final String companyName;
  final String customerPhone;
  final String assignedUserId;
  final String assignedUserName;
  final int fromSourceId;
  final String campaignId;
  final String campaignChannelId;
  final String channelId;
  final String fromSourceName;
  final String campaignName;
  final String campaignChannelName;
  final String channelName;
  final String fromText;
  final String vendorName;
  final String vendorPhone;
  final List<LeadStageTimeLine> moves;
  final List<LeadHistorySalesOrder> salesOrders;

  String get displayCustomerName {
    if (customerName.trim().isNotEmpty) return customerName.trim();
    if (title.trim().isNotEmpty) return title.trim();
    return companyName.trim();
  }

  String get source {
    if (campaignName.trim().isNotEmpty) return campaignName.trim();
    if (campaignChannelName.trim().isNotEmpty) {
      return campaignChannelName.trim();
    }
    if (channelName.trim().isNotEmpty) return channelName.trim();
    if (fromSourceName.trim().isNotEmpty) return fromSourceName.trim();
    return fromText.trim();
  }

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

  LeadDetailsItem copyWith({
    String? id,
    String? number,
    String? title,
    double? amountTargeted,
    double? amountClosed,
    double? closedLoseAmount,
    DateTime? createdAt,
    String? pipelineStatusId,
    String? customerId,
    String? customerName,
    String? companyName,
    String? customerPhone,
    String? assignedUserId,
    String? assignedUserName,
    int? fromSourceId,
    String? campaignId,
    String? campaignChannelId,
    String? channelId,
    String? fromSourceName,
    String? campaignName,
    String? campaignChannelName,
    String? channelName,
    String? fromText,
    String? vendorName,
    String? vendorPhone,
    List<LeadStageTimeLine>? moves,
    List<LeadHistorySalesOrder>? salesOrders,
  }) {
    return LeadDetailsItem(
      id: id ?? this.id,
      number: number ?? this.number,
      title: title ?? this.title,
      amountTargeted: amountTargeted ?? this.amountTargeted,
      amountClosed: amountClosed ?? this.amountClosed,
      closedLoseAmount: closedLoseAmount ?? this.closedLoseAmount,
      createdAt: createdAt ?? this.createdAt,
      pipelineStatusId: pipelineStatusId ?? this.pipelineStatusId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      companyName: companyName ?? this.companyName,
      customerPhone: customerPhone ?? this.customerPhone,
      assignedUserId: assignedUserId ?? this.assignedUserId,
      assignedUserName: assignedUserName ?? this.assignedUserName,
      fromSourceId: fromSourceId ?? this.fromSourceId,
      campaignId: campaignId ?? this.campaignId,
      campaignChannelId: campaignChannelId ?? this.campaignChannelId,
      channelId: channelId ?? this.channelId,
      fromSourceName: fromSourceName ?? this.fromSourceName,
      campaignName: campaignName ?? this.campaignName,
      campaignChannelName: campaignChannelName ?? this.campaignChannelName,
      channelName: channelName ?? this.channelName,
      fromText: fromText ?? this.fromText,
      vendorName: vendorName ?? this.vendorName,
      vendorPhone: vendorPhone ?? this.vendorPhone,
      moves: moves ?? this.moves,
      salesOrders: salesOrders ?? this.salesOrders,
    );
  }

  factory LeadDetailsItem.fromJson(Map<String, dynamic> json) {
    return LeadDetailsItem(
      id: jsonText(jsonAt(json, 'Id')),
      number: jsonText(jsonAt(json, 'Number')),
      title: jsonText(jsonAt(json, 'Title')),
      amountTargeted: jsonNumber(jsonAt(json, 'AmountTargeted')),
      amountClosed: jsonNumber(jsonAt(json, 'AmountClosed')),
      closedLoseAmount: jsonNumber(jsonAt(json, 'ClosedLoseAmount')),
      createdAt: jsonDate(jsonAt(json, 'CreatedAtUtc')) ?? DateTime.now(),
      pipelineStatusId: jsonText(jsonAt(json, 'PipelineEntityStatusId')),
      customerId: jsonText(jsonAt(json, 'CustomerId')),
      customerName: jsonText(jsonAt(json, 'CustomerName')),
      companyName: jsonText(jsonAt(json, 'CompanyName')),
      customerPhone: jsonText(jsonAt(json, 'CustomerPhoneNumber')),
      assignedUserId: jsonText(jsonAt(json, 'AssignedUserId')),
      assignedUserName: jsonText(jsonAt(json, 'AssignedUserName')),
      fromSourceId: jsonInt(jsonAt(json, 'FromSourceId')),
      campaignId: jsonText(jsonAt(json, 'CampaignId')),
      campaignChannelId: jsonText(jsonAt(json, 'CampaignChannelId')),
      channelId: jsonText(jsonAt(json, 'ChannelId')),
      fromSourceName: jsonText(jsonAt(json, 'FromSourceName')),
      campaignName: jsonText(jsonAt(json, 'CampaginName')),
      campaignChannelName: jsonText(jsonAt(json, 'CampaginChannelName')),
      channelName: jsonText(jsonAt(json, 'ChannelName')),
      fromText: jsonText(jsonAt(json, 'FromText')),
      vendorName: jsonText(jsonAt(json, 'VendorName')),
      vendorPhone: jsonText(jsonAt(json, 'VendorPhoneNumber')),
      moves: [
        for (final move in jsonMaps(jsonAt(json, 'CustomerLeadHistories')))
          LeadStageTimeLine.fromJson(move),
      ],
      salesOrders: [
        for (final order in jsonMaps(jsonAt(json, 'SalesOrders')))
          LeadHistorySalesOrder.fromJson(order),
      ],
    );
  }

  @override
  List<Object?> get props => [
    id,
    number,
    title,
    amountTargeted,
    amountClosed,
    closedLoseAmount,
    createdAt,
    pipelineStatusId,
    customerId,
    customerName,
    companyName,
    customerPhone,
    assignedUserId,
    assignedUserName,
    fromSourceId,
    campaignId,
    campaignChannelId,
    channelId,
    fromSourceName,
    campaignName,
    campaignChannelName,
    channelName,
    fromText,
    vendorName,
    vendorPhone,
    moves,
    salesOrders,
  ];
}