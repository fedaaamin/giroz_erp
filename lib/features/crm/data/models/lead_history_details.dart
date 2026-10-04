import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/lead_history_sales_order.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage_history.dart';

/// `Data` object from `GET /api/leads/history`.
class LeadHistoryDetails extends Equatable {
  const LeadHistoryDetails({
    required this.customerName,
    required this.companyName,
    required this.customerId,
    required this.customerPhone,
    required this.salesOrderCardId,
    required this.focusedLead,
    required this.leads,
  });

  final String customerName;
  final String companyName;
  final String customerId;
  final String customerPhone;
  final String salesOrderCardId;
  final LeadHistoryItem? focusedLead;
  final List<LeadHistoryItem> leads;

  factory LeadHistoryDetails.fromJson(Map<String, dynamic> json) {
    return LeadHistoryDetails(
      customerName: jsonText(jsonAt(json, 'CustomerName')),
      companyName: jsonText(jsonAt(json, 'CompanyName')),
      customerId: jsonText(jsonAt(json, 'CustomerId')),
      customerPhone: jsonText(jsonAt(json, 'CustomerPhoneNumber')),
      salesOrderCardId: jsonText(jsonAt(json, 'SalesOrderCardId')),
      focusedLead: _historyItem(jsonAt(json, 'LeadWithHistory')),
      leads: [
        for (final item in jsonMaps(jsonAt(json, 'HistoryList')))
          LeadHistoryItem.fromJson(item),
      ],
    );
  }

  /// Moves for the opened lead. Full field merge happens in the cubit.
  List<LeadStageHistoryEntry> movesFor(String leadId) {
    final focused = focusedLead;
    if (focused != null) return focused.moves;
    for (final item in leads) {
      if (item.id == leadId) return item.moves;
    }
    return const [];
  }

  @override
  List<Object?> get props => [
    customerName,
    companyName,
    customerId,
    customerPhone,
    salesOrderCardId,
    focusedLead,
    leads,
  ];
}

/// One lead inside `HistoryList` or `LeadWithHistory`.
class LeadHistoryItem extends Equatable {
  const LeadHistoryItem({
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
  final List<LeadStageHistoryEntry> moves;
  final List<LeadHistorySalesOrder> salesOrders;

  factory LeadHistoryItem.fromJson(Map<String, dynamic> json) {
    return LeadHistoryItem(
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
      moves: _moves(json),
      salesOrders: _salesOrders(json),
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

LeadHistoryItem? _historyItem(Object? raw) {
  final map = jsonMap(raw);
  if (map == null) return null;
  return LeadHistoryItem.fromJson(map);
}

List<LeadStageHistoryEntry> _moves(Map<String, dynamic> json) {
  return [
    for (final move in jsonMaps(jsonAt(json, 'CustomerLeadHistories')))
      LeadStageHistoryEntry.fromJson(move),
  ];
}

List<LeadHistorySalesOrder> _salesOrders(Map<String, dynamic> json) {
  return [
    for (final order in jsonMaps(jsonAt(json, 'SalesOrders')))
      LeadHistorySalesOrder.fromJson(order),
  ];
}
