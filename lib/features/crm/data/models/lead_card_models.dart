import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';

/// `GET /api/leads/cards` item - `LeadDto` keys.
class LeadCardDto {
  const LeadCardDto({
    required this.id,
    required this.title,
    required this.customerId,
    required this.customerName,
    required this.companyName,
    required this.companyEmail,
    required this.companyPhone,
    required this.amountTargeted,
    required this.number,
    required this.assignedUserId,
    required this.assignedUserName,
    required this.pipelineStatusId,
    required this.pipelineStatusTitle,
    required this.closedLose,
    required this.campaignTitle,
    required this.campaignId,
    required this.campaignChannelId,
    required this.channelId,
    required this.fromSource,
    required this.fromOther,
    required this.createdAt,
    required this.closeDate,
    required this.closingNote,
  });

  final String id;
  final String title;
  final String customerId;
  final String customerName;
  final String companyName;
  final String companyEmail;
  final String companyPhone;
  final double amountTargeted;
  final String number;
  final String assignedUserId;
  final String assignedUserName;
  final String pipelineStatusId;
  final String pipelineStatusTitle;
  final bool closedLose;
  final String campaignTitle;
  final String campaignId;
  final String campaignChannelId;
  final String channelId;
  final int fromSource;
  final String fromOther;
  final DateTime? createdAt;
  final DateTime? closeDate;
  final String closingNote;

  factory LeadCardDto.fromJson(Map<String, dynamic> json) {
    final customer = jsonMap(jsonAt(json, 'Customer'));
    final status = jsonMap(jsonAt(json, 'PipelineEntityStatus'));
    final campaign = jsonMap(jsonAt(json, 'Campaign'));
    final assigned = jsonMap(jsonAt(json, 'AssignedUser'));
    return LeadCardDto(
      id: jsonText(jsonAt(json, 'Id')),
      title: jsonText(jsonAt(json, 'Title')),
      customerId: jsonText(jsonAt(json, 'CustomerId')),
      customerName: jsonText(
        customer == null ? null : jsonAt(customer, 'Name'),
      ),
      companyName: jsonText(jsonAt(json, 'CompanyName')),
      companyEmail: jsonText(jsonAt(json, 'CompanyEmail')),
      companyPhone: jsonText(jsonAt(json, 'CompanyPhoneNumber')),
      amountTargeted: jsonNumber(jsonAt(json, 'AmountTargeted')),
      number: jsonText(jsonAt(json, 'Number')),
      assignedUserId: jsonText(jsonAt(json, 'AssignedUserId')),
      assignedUserName: jsonText(
        assigned == null
            ? null
            : (jsonAt(assigned, 'UserName') ?? jsonAt(assigned, 'Name')),
      ),
      pipelineStatusId: jsonText(jsonAt(json, 'PipelineEntityStatusId')),
      pipelineStatusTitle: jsonText(
        status == null ? null : jsonAt(status, 'Title'),
      ),
      closedLose: jsonFlag(
        status == null ? null : jsonAt(status, 'ClosedLose'),
      ),
      campaignTitle: jsonText(
        campaign == null ? null : jsonAt(campaign, 'Title'),
      ),
      campaignId: jsonText(jsonAt(json, 'CampaignId')),
      campaignChannelId: jsonText(jsonAt(json, 'CampaignChannelId')),
      channelId: jsonText(jsonAt(json, 'ChannelId')),
      fromSource: jsonInt(jsonAt(json, 'FromSource')),
      fromOther: jsonText(jsonAt(json, 'FromOther')),
      createdAt: jsonDate(
        jsonAt(json, 'CreatedAtUtc') ?? jsonAt(json, 'CreatedAt'),
      ),
      closeDate: jsonDate(jsonAt(json, 'DateClosingActual')),
      closingNote: jsonText(jsonAt(json, 'ClosingNote')),
    );
  }

  Lead toEntity() {
    final company = customerName.isNotEmpty
        ? customerName
        : (companyName.isNotEmpty ? companyName : title);
    final source = campaignTitle.isNotEmpty
        ? campaignTitle
        : (fromOther.isNotEmpty ? fromOther : '');
    return Lead(
      id: id,
      name: title.isEmpty ? company : title,
      company: company,
      source: source,
      stage: _stage(),

      phone: companyPhone,
      createdAt: createdAt ?? DateTime.now(),
      owner: assignedUserName.isEmpty ? 'Admin' : assignedUserName,
      quotationNumber: number.isEmpty ? null : number,
      value: amountTargeted,
      closeDate: closeDate,
      feedbackNotes: closingNote.isEmpty ? null : closingNote,
      customerId: customerId,
      pipelineStatusId: pipelineStatusId,
      campaignId: campaignId,
      campaignChannelId: campaignChannelId,
      channelId: channelId,
      assignedUserId: assignedUserId,
      fromSource: fromSource,
      fromOther: fromOther,
    );
  }

  LeadStage _stage() {
    if (closedLose) return LeadStage.closedLost;
    return LeadStage.fromPersisted(pipelineStatusTitle) ?? LeadStage.lead;
  }
}

class DeletedLeadDto {
  const DeletedLeadDto({
    required this.card,
    required this.deleteDescription,
    required this.deleteReason,
    required this.deletedAt,
  });

  final LeadCardDto card;
  final String deleteDescription;
  final String deleteReason;
  final DateTime? deletedAt;

  factory DeletedLeadDto.fromJson(Map<String, dynamic> json) {
    final reason = jsonMap(jsonAt(json, 'DeleteLeadReason'));
    return DeletedLeadDto(
      card: LeadCardDto.fromJson(json),
      deleteDescription: jsonText(jsonAt(json, 'DeleteLeadDescription')),
      deleteReason: jsonText(
        reason == null ? null : jsonAt(reason, 'Description'),
      ),
      deletedAt: jsonDate(
        jsonAt(json, 'UpdatedAtUtc') ?? jsonAt(json, 'UpdatedAt'),
      ),
    );
  }
}
