import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_source_filter.dart';

class LeadCreateBody {
  const LeadCreateBody(this.lead);

  final Lead lead;

  Map<String, dynamic> toJson() {
    return {
      'Title': lead.name,
      'Rating': lead.rating,
      'CustomerId': lead.customerId,
      'AmountTargeted': lead.value,
      'CampaignId': _emptyToNull(lead.campaignId),
      'CampaignChannelId': _emptyToNull(lead.campaignChannelId),
      'ChannelId': _emptyToNull(lead.channelId),
      'FromOther': _emptyToNull(lead.fromOther),
      'FromSource': lead.fromSource,
      'AssignedUserId': _emptyToNull(lead.assignedUserId),
    };
  }
}

class LeadUpdateBody {
  const LeadUpdateBody(this.lead);

  final Lead lead;

  Map<String, dynamic> toJson() {
    return {
      'Id': lead.id,
      'Title': lead.name,
      'Rating': lead.rating,
      'CustomerId': lead.customerId,
      'AmountTargeted': lead.value,
      'AmountClosed': lead.stage.isClosed ? lead.value : 0,
      'PipelineEntityStatusId': _emptyToNull(lead.pipelineStatusId),
      'CampaignId': _emptyToNull(lead.campaignId),
      'CampaignChannelId': _emptyToNull(lead.campaignChannelId),
      'ChannelId': _emptyToNull(lead.channelId),
      'FromOther': _emptyToNull(lead.fromOther),
      'FromSource': lead.fromSource,
      'AssignedUserId': _emptyToNull(lead.assignedUserId),
    };
  }
}

class LeadStatusBody {
  const LeadStatusBody({
    required this.pipelineStatus,
    this.customerRating = 0,
    this.confirmQuotation = false,
  });

  final String pipelineStatus;
  final int customerRating;
  final bool confirmQuotation;

  Map<String, dynamic> toJson() {
    return {
      'PipelineStatus': pipelineStatus,
      'CustomerRating': customerRating,
      'ConfirmQuotation': confirmQuotation,
    };
  }
}

int fromSourceOf(LeadSourceFilter filter) => filter.sourceId;

Object? _emptyToNull(String value) => value.trim().isEmpty ? null : value;
