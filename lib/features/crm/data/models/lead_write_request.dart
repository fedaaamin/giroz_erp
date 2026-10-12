import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_details_item.dart';

/// Create / update lead body for CRM write APIs.
class LeadWriteRequest extends Equatable {
  const LeadWriteRequest({
    this.id = '',
    required this.title,
    this.rating = 0,
    required this.customerId,
    required this.amountTargeted,
    this.campaignId = '',
    this.campaignChannelId = '',
    this.channelId = '',
    this.fromOther = '',
    this.fromSource = 0,
    this.assignedUserId = '',
    this.pipelineStatusId = '',
    this.quotationNumber = '',
    this.isClosed = false,
  });

  final String id;
  final String title;
  final int rating;
  final String customerId;
  final double amountTargeted;
  final String campaignId;
  final String campaignChannelId;
  final String channelId;
  final String fromOther;
  final int fromSource;
  final String assignedUserId;
  final String pipelineStatusId;
  final String quotationNumber;
  final bool isClosed;

  factory LeadWriteRequest.fromCard(LeadCard card, {bool isClosed = false}) {
    return LeadWriteRequest(
      id: card.id,
      title: card.title,
      rating: card.rating,
      customerId: card.customerId,
      amountTargeted: card.targetAmount,
      pipelineStatusId: card.statusId,
      quotationNumber: card.quotationNumber,
      isClosed: isClosed,
    );
  }

  factory LeadWriteRequest.fromDetailsItem(
    LeadDetailsItem item,
    LeadDetails details, {
    LeadCard? card,
    bool isClosed = false,
  }) {
    final quotation = card?.quotationNumber.trim() ?? '';
    return LeadWriteRequest(
      id: item.id,
      title: _textOr(item.title, card?.title ?? ''),
      rating: card?.rating ?? 0,
      customerId: _textOr(
        item.customerId,
        _textOr(details.customerId, card?.customerId ?? ''),
      ),
      amountTargeted: item.amountTargeted,
      campaignId: item.campaignId,
      campaignChannelId: item.campaignChannelId,
      channelId: item.channelId,
      fromOther: item.fromText,
      fromSource: item.fromSourceId,
      assignedUserId: item.assignedUserId,
      pipelineStatusId: _textOr(item.pipelineStatusId, card?.statusId ?? ''),
      quotationNumber: quotation,
      isClosed: isClosed,
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'Title': title,
      'Rating': rating,
      'CustomerId': customerId,
      'AmountTargeted': amountTargeted,
      'CampaignId': _emptyToNull(campaignId),
      'CampaignChannelId': _emptyToNull(campaignChannelId),
      'ChannelId': _emptyToNull(channelId),
      'FromOther': _emptyToNull(fromOther),
      'FromSource': fromSource,
      'AssignedUserId': _emptyToNull(assignedUserId),
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'Id': id,
      'Title': title,
      'Rating': rating,
      'CustomerId': customerId,
      'AmountTargeted': amountTargeted,
      'AmountClosed': isClosed ? amountTargeted : 0,
      'PipelineEntityStatusId': _emptyToNull(pipelineStatusId),
      'CampaignId': _emptyToNull(campaignId),
      'CampaignChannelId': _emptyToNull(campaignChannelId),
      'ChannelId': _emptyToNull(channelId),
      'FromOther': _emptyToNull(fromOther),
      'FromSource': fromSource,
      'AssignedUserId': _emptyToNull(assignedUserId),
      'QuotationNumber': _emptyToNull(quotationNumber),
    };
  }

  LeadWriteRequest copyWith({
    String? id,
    String? title,
    int? rating,
    String? customerId,
    double? amountTargeted,
    String? campaignId,
    String? campaignChannelId,
    String? channelId,
    String? fromOther,
    int? fromSource,
    String? assignedUserId,
    String? pipelineStatusId,
    String? quotationNumber,
    bool? isClosed,
  }) {
    return LeadWriteRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      rating: rating ?? this.rating,
      customerId: customerId ?? this.customerId,
      amountTargeted: amountTargeted ?? this.amountTargeted,
      campaignId: campaignId ?? this.campaignId,
      campaignChannelId: campaignChannelId ?? this.campaignChannelId,
      channelId: channelId ?? this.channelId,
      fromOther: fromOther ?? this.fromOther,
      fromSource: fromSource ?? this.fromSource,
      assignedUserId: assignedUserId ?? this.assignedUserId,
      pipelineStatusId: pipelineStatusId ?? this.pipelineStatusId,
      quotationNumber: quotationNumber ?? this.quotationNumber,
      isClosed: isClosed ?? this.isClosed,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    rating,
    customerId,
    amountTargeted,
    campaignId,
    campaignChannelId,
    channelId,
    fromOther,
    fromSource,
    assignedUserId,
    pipelineStatusId,
    quotationNumber,
    isClosed,
  ];
}

Object? _emptyToNull(String value) => value.trim().isEmpty ? null : value;

String _textOr(String value, String fallback) {
  final text = value.trim();
  if (text.isEmpty) return fallback;
  return text;
}
