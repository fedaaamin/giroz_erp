import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/crm_campaign_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/crm_lead_lookups.dart';
import 'package:giroz_erp/features/crm/data/models/crm_named_option.dart';
import 'package:giroz_erp/features/crm/data/models/crm_pipeline_stage.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';

/// `GET /api/leads/LookupForForm` -> `Data`.
class LeadLookupFormDto {
  const LeadLookupFormDto({
    required this.stages,
    required this.customers,
    required this.salesUsers,
  });

  final List<PipelineStageDto> stages;
  final List<NamedLookupDto> customers;
  final List<NamedLookupDto> salesUsers;

  factory LeadLookupFormDto.fromJson(Map<String, dynamic> json) {
    return LeadLookupFormDto(
      stages: jsonMaps(jsonAt(json, 'Stages'))
          .map(PipelineStageDto.fromJson)
          .toList(),
      customers: jsonMaps(jsonAt(json, 'Customers'))
          .map(NamedLookupDto.fromJson)
          .toList(),
      salesUsers: jsonMaps(jsonAt(json, 'Users'))
          .map(NamedLookupDto.fromJson)
          .toList(),
    );
  }

  CrmLeadLookups toEntity({List<CrmNamedOption> deleteReasons = const []}) {
    return CrmLeadLookups(
      stages: stages.map((e) => e.toEntity()).toList(),
      customers: customers.map((e) => e.toEntity()).toList(),
      salesUsers: salesUsers.map((e) => e.toEntity()).toList(),
      deleteReasons: deleteReasons,
    );
  }
}

/// `GET /api/leads/LookupForForm2` -> `Data`.
class LeadLookupForm2Dto {
  const LeadLookupForm2Dto({required this.campaigns});

  final List<CampaignLookupDto> campaigns;

  factory LeadLookupForm2Dto.fromJson(Map<String, dynamic> json) {
    return LeadLookupForm2Dto(
      campaigns: jsonMaps(jsonAt(json, 'Campaigns'))
          .map(CampaignLookupDto.fromJson)
          .toList(),
    );
  }

  List<CrmCampaignLookup> toEntity() =>
      campaigns.map((e) => e.toEntity()).toList();
}

class PipelineStageDto {
  const PipelineStageDto({
    required this.id,
    required this.title,
    required this.sortOrder,
    required this.closedLose,
    required this.isQuotation,
    required this.confirmQuotation,
  });

  final String id;
  final String title;
  final int sortOrder;
  final bool closedLose;
  final bool isQuotation;
  final bool confirmQuotation;

  factory PipelineStageDto.fromJson(Map<String, dynamic> json) {
    return PipelineStageDto(
      id: jsonText(jsonAt(json, 'Id')),
      title: jsonText(jsonAt(json, 'Title')),
      sortOrder: jsonInt(jsonAt(json, 'SortOrder')),
      closedLose: jsonFlag(jsonAt(json, 'ClosedLose')),
      isQuotation: jsonFlag(jsonAt(json, 'IsQuotation')),
      confirmQuotation: jsonFlag(jsonAt(json, 'ConfirmQuotation')),
    );
  }

  CrmPipelineStage toEntity() {
    final mapped = LeadStage.fromPersisted(title);
    final byOrder = sortOrder >= 0 && sortOrder < LeadStage.values.length
        ? LeadStage.values[sortOrder]
        : LeadStage.lead;
    final stage = closedLose
        ? LeadStage.closedLost
        : (mapped ?? byOrder);
    return CrmPipelineStage(
      id: id,
      title: title,
      stage: stage,
      sortOrder: sortOrder,
      closedLose: closedLose,
      isQuotation: isQuotation,
      confirmQuotation: confirmQuotation,
    );
  }
}

class NamedLookupDto {
  const NamedLookupDto({required this.id, required this.name});

  final String id;
  final String name;

  factory NamedLookupDto.fromJson(Map<String, dynamic> json) {
    return NamedLookupDto(
      id: jsonText(jsonAt(json, 'Id')),
      name: jsonText(
        jsonAt(json, 'Name') ??
            jsonAt(json, 'UserName') ??
            jsonAt(json, 'Title') ??
            jsonAt(json, 'Description'),
      ),
    );
  }

  CrmNamedOption toEntity() => CrmNamedOption(id: id, name: name);
}

class CampaignLookupDto {
  const CampaignLookupDto({
    required this.id,
    required this.title,
    required this.channels,
  });

  final String id;
  final String title;
  final List<NamedLookupDto> channels;

  factory CampaignLookupDto.fromJson(Map<String, dynamic> json) {
    return CampaignLookupDto(
      id: jsonText(jsonAt(json, 'Id')),
      title: jsonText(jsonAt(json, 'Title')),
      channels: jsonMaps(jsonAt(json, 'CampaignChannels')).map((row) {
        return NamedLookupDto(
          id: jsonText(jsonAt(row, 'Id')),
          name: jsonText(
            jsonAt(row, 'ChannelName') ?? jsonAt(row, 'Title'),
          ),
        );
      }).toList(),
    );
  }

  CrmCampaignLookup toEntity() {
    return CrmCampaignLookup(
      id: id,
      title: title,
      channels: channels.map((e) => e.toEntity()).toList(),
    );
  }
}

class DeleteReasonDto {
  const DeleteReasonDto({required this.id, required this.description});

  final String id;
  final String description;

  factory DeleteReasonDto.fromJson(Map<String, dynamic> json) {
    return DeleteReasonDto(
      id: jsonText(jsonAt(json, 'Id')),
      description: jsonText(jsonAt(json, 'Description')),
    );
  }

  CrmNamedOption toEntity() => CrmNamedOption(id: id, name: description);
}
