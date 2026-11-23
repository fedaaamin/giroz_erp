import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';

import '../../../data/models/lead_info/lead_details_item.dart';

LeadDetailsItem placeholderItem(LeadCard card) {
  return LeadDetailsItem(
    id: card.id,
    number: '',
    title: card.title,
    amountTargeted: card.targetAmount,
    amountClosed: card.closedAmount,
    closedLoseAmount: card.closedLoseAmount,
    createdAt: card.createdAtUtc ?? DateTime.now(),
    pipelineStatusId: card.statusId,
    customerId: card.customerId,
    customerName: card.customerName,
    companyName: '',
    customerPhone: '',
    assignedUserId: '',
    assignedUserName: card.assignedUserName,
    fromSourceId: 0,
    campaignId: '',
    campaignChannelId: '',
    channelId: '',
    fromSourceName: card.fromSourceName,
    campaignName: card.campaignName,
    campaignChannelName: card.campaignChannelName,
    channelName: card.channelName,
    fromText: card.fromText,
    vendorName: '',
    vendorPhone: '',
    moves: const [],
    salesOrders: const [],
  );
}
