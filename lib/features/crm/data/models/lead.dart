import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/lead_attachment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage_history.dart';

class Lead extends Equatable {
  const Lead({
    required this.id,
    required this.name,
    required this.company,
    required this.source,
    required this.stage,

    required this.createdAt,
    this.phone = '',
    this.owner = 'Admin',
    this.quotationNumber,
    this.value = 0,
    this.rating = 0,
    this.quotationFrozen = false,
    this.lossReason,
    this.closeDate,
    this.feedbackNotes,
    this.customerId = '',
    this.pipelineStatusId = '',
    this.campaignId = '',
    this.campaignChannelId = '',
    this.channelId = '',
    this.assignedUserId = '',
    this.fromSource = 0,
    this.fromOther = '',
    List<LeadStageHistoryEntry>? stageHistory,
    List<LeadAttachment>? attachments,
  })  : _stageHistory = stageHistory,
        _attachments = attachments;

  final String id;
  final String name;
  final String company;
  final String source;
  final LeadStage stage;
  final String phone;
  final DateTime createdAt;
  final String owner;
  final String? quotationNumber;
  final double value;
  final int rating;
  final bool quotationFrozen;
  final LeadLossReason? lossReason;
  final DateTime? closeDate;
  final String? feedbackNotes;
  final String customerId;
  final String pipelineStatusId;
  final String campaignId;
  final String campaignChannelId;
  final String channelId;
  final String assignedUserId;
  final int fromSource;
  final String fromOther;
  final List<LeadStageHistoryEntry>? _stageHistory;
  final List<LeadAttachment>? _attachments;

  /// Never null — empty list when unset (safe after hot reload).
  List<LeadStageHistoryEntry> get stageHistory =>
      _stageHistory ?? const <LeadStageHistoryEntry>[];

  /// Never null — empty list when unset (safe after hot reload).
  List<LeadAttachment> get attachments =>
      _attachments ?? const <LeadAttachment>[];

  /// Backward-compatible status string for list filters.
  String get status => stage.badgeLabel;

  /// `GET /api/leads/cards` item. Stage column comes from lookup `StatusId`.
  factory Lead.fromJson(Map<String, dynamic> json) {
    final title = jsonText(jsonAt(json, 'LeadTitle'));
    final customerName = jsonText(jsonAt(json, 'LeadCustomerName'));
    final campaignName = jsonText(jsonAt(json, 'CampaignName'));
    final fromSourceName = jsonText(jsonAt(json, 'FromSourceName'));
    final fromText = jsonText(jsonAt(json, 'FromText'));
    final owner = jsonText(jsonAt(json, 'AssignedUserName'));
    final quotationNumber = jsonText(jsonAt(json, 'QuotationNumber'));
    final source = campaignName.isNotEmpty
        ? campaignName
        : (fromSourceName.isNotEmpty ? fromSourceName : fromText);
    return Lead(
      id: jsonText(jsonAt(json, 'LeadId')),
      name: title.isEmpty ? customerName : title,
      company: customerName,
      source: source,
      stage: LeadStage.lead,
      createdAt: jsonDate(jsonAt(json, 'CreatedAtUtc')) ?? DateTime.now(),
      owner: owner.isEmpty ? 'Admin' : owner,
      quotationNumber: quotationNumber.isEmpty ? null : quotationNumber,
      value: jsonNumber(jsonAt(json, 'TargetAmount')),
      rating: jsonInt(jsonAt(json, 'Rating')),
      quotationFrozen: jsonFlag(jsonAt(json, 'QuotationIsConfirmed')),
      pipelineStatusId: jsonText(jsonAt(json, 'StatusId')),
      fromOther: fromText,
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'Title': name,
      'Rating': rating,
      'CustomerId': customerId,
      'AmountTargeted': value,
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
      'Title': name,
      'Rating': rating,
      'CustomerId': customerId,
      'AmountTargeted': value,
      'AmountClosed': stage.isClosed ? value : 0,
      'PipelineEntityStatusId': _emptyToNull(pipelineStatusId),
      'CampaignId': _emptyToNull(campaignId),
      'CampaignChannelId': _emptyToNull(campaignChannelId),
      'ChannelId': _emptyToNull(channelId),
      'FromOther': _emptyToNull(fromOther),
      'FromSource': fromSource,
      'AssignedUserId': _emptyToNull(assignedUserId),
    };
  }

  String get initial {
    final source = company.trim().isNotEmpty ? company.trim() : name.trim();
    if (source.isEmpty) return '?';
    return source[0].toUpperCase();
  }

  Lead copyWith({
    String? id,
    String? name,
    String? company,
    String? source,
    LeadStage? stage,
    String? phone,
    DateTime? createdAt,
    String? owner,
    String? quotationNumber,
    double? value,
    int? rating,
    bool? quotationFrozen,
    LeadLossReason? lossReason,
    DateTime? closeDate,
    String? feedbackNotes,
    List<LeadStageHistoryEntry>? stageHistory,
    List<LeadAttachment>? attachments,
    String? customerId,
    String? pipelineStatusId,
    String? campaignId,
    String? campaignChannelId,
    String? channelId,
    String? assignedUserId,
    int? fromSource,
    String? fromOther,
    bool clearLossReason = false,
    bool clearCloseDate = false,
    bool clearFeedback = false,
  }) {
    return Lead(
      id: id ?? this.id,
      name: name ?? this.name,
      company: company ?? this.company,
      source: source ?? this.source,
      stage: stage ?? this.stage,

      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      owner: owner ?? this.owner,
      quotationNumber: quotationNumber ?? this.quotationNumber,
      value: value ?? this.value,
      rating: rating ?? this.rating,
      quotationFrozen: quotationFrozen ?? this.quotationFrozen,
      lossReason: clearLossReason ? null : (lossReason ?? this.lossReason),
      closeDate: clearCloseDate ? null : (closeDate ?? this.closeDate),
      feedbackNotes:
          clearFeedback ? null : (feedbackNotes ?? this.feedbackNotes),
      customerId: customerId ?? this.customerId,
      pipelineStatusId: pipelineStatusId ?? this.pipelineStatusId,
      campaignId: campaignId ?? this.campaignId,
      campaignChannelId: campaignChannelId ?? this.campaignChannelId,
      channelId: channelId ?? this.channelId,
      assignedUserId: assignedUserId ?? this.assignedUserId,
      fromSource: fromSource ?? this.fromSource,
      fromOther: fromOther ?? this.fromOther,
      stageHistory: stageHistory ?? _stageHistory,
      attachments: attachments ?? _attachments,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        company,
        source,
        stage,

        phone,
        createdAt,
        owner,
        quotationNumber,
        value,
        rating,
        quotationFrozen,
        lossReason,
        closeDate,
        feedbackNotes,
        customerId,
        pipelineStatusId,
        campaignId,
        campaignChannelId,
        channelId,
        assignedUserId,
        fromSource,
        fromOther,
        stageHistory,
        attachments,
      ];
}

Object? _emptyToNull(String value) => value.trim().isEmpty ? null : value;
