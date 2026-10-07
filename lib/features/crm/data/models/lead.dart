import 'package:equatable/equatable.dart';
import 'package:giroz_erp/core/networking/json_fields.dart';
import 'package:giroz_erp/features/crm/data/models/lead_attachment.dart';
import 'package:giroz_erp/features/crm/data/models/lead_history_sales_order.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage.dart';
import 'package:giroz_erp/features/crm/data/models/lead_stage_history.dart';

class Lead extends Equatable {
  const Lead({
    required this.id,
    required this.name,
    required this.company,
    required this.source,
    required this.stage,
    this.stageLabel = '',
    required this.createdAt,
    this.customerName = '',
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
    this.number = '',
    this.amountClosed = 0,
    this.closedLoseAmount = 0,
    this.vendorName = '',
    this.vendorPhone = '',
    List<LeadStageHistoryEntry>? stageHistory,
    List<LeadAttachment>? attachments,
    List<LeadHistorySalesOrder>? salesOrders,
  }) : _stageHistory = stageHistory,
       _attachments = attachments,
       _salesOrders = salesOrders;

  final String id;
  final String name;
  final String company;
  final String customerName;
  final String source;
  final LeadStage stage;
  /// StageLookUp `Text` when known — custom names (e.g. teeest) keep this.
  final String stageLabel;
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
  final String number;
  final double amountClosed;
  final double closedLoseAmount;
  final String vendorName;
  final String vendorPhone;
  final List<LeadStageHistoryEntry>? _stageHistory;
  final List<LeadAttachment>? _attachments;
  final List<LeadHistorySalesOrder>? _salesOrders;

  /// Never null — empty list when unset (safe after hot reload).
  List<LeadStageHistoryEntry> get stageHistory =>
      _stageHistory ?? const <LeadStageHistoryEntry>[];

  /// Never null — empty list when unset (safe after hot reload).
  List<LeadAttachment> get attachments =>
      _attachments ?? const <LeadAttachment>[];

  List<LeadHistorySalesOrder> get salesOrders =>
      _salesOrders ?? const <LeadHistorySalesOrder>[];

  /// Pipeline title when set; else enum badge (LEAD / WIN / …).
  String get displayStageLabel {
    final label = stageLabel.trim();
    if (label.isNotEmpty) return label;
    return stage.badgeLabel;
  }

  /// Backward-compatible status string for list filters.
  String get status => displayStageLabel;

  /// Customer label for cards / client row. Not the company legal name.
  String get displayCustomerName {
    if (customerName.trim().isNotEmpty) return customerName.trim();
    if (name.trim().isNotEmpty) return name.trim();
    return company.trim();
  }

  /// `GET /api/leads/cards` item. Stage column comes from lookup `StatusId`.
  factory Lead.fromJson(Map<String, dynamic> json) {
    final title = jsonText(jsonAt(json, 'LeadTitle'));
    final customerName = jsonText(jsonAt(json, 'LeadCustomerName'));
    final companyName = jsonText(jsonAt(json, 'CompanyName'));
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
      company: companyName,
      customerName: customerName,
      source: source,
      stage: LeadStage.lead,
      createdAt: jsonDate(jsonAt(json, 'CreatedAtUtc')) ?? DateTime.now(),
      owner: owner.isEmpty ? 'Admin' : owner,
      quotationNumber: quotationNumber.isEmpty ? null : quotationNumber,
      value: jsonNumber(jsonAt(json, 'TargetAmount')),
      amountClosed: jsonNumber(jsonAt(json, 'ClosedAmount')),
      closedLoseAmount: jsonNumber(jsonAt(json, 'ClosedLoseAmount')),
      rating: jsonInt(jsonAt(json, 'Rating')),
      quotationFrozen: jsonFlag(jsonAt(json, 'QuotationIsConfirmed')),
      pipelineStatusId: jsonText(jsonAt(json, 'StatusId')),
      customerId: jsonText(jsonAt(json, 'CustomerId')),
      campaignId: jsonText(jsonAt(json, 'CampaignId')),
      campaignChannelId: jsonText(jsonAt(json, 'CampaignChannelId')),
      channelId: jsonText(jsonAt(json, 'ChannelId')),
      assignedUserId: jsonText(jsonAt(json, 'AssignedUserId')),
      fromSource: jsonInt(jsonAt(json, 'FromSource')),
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
      'QuotationNumber': _emptyToNull(quotationNumber ?? ''),
    };
  }

  String get initial {
    final source = displayCustomerName;
    if (source.isEmpty) return '?';
    return source[0].toUpperCase();
  }

  /// Initials of [owner] (AssignedUserName) for kanban avatars.
  String get ownerInitial {
    final parts = owner.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Lead copyWith({
    String? id,
    String? name,
    String? company,
    String? customerName,
    String? source,
    LeadStage? stage,
    String? stageLabel,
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
    String? number,
    double? amountClosed,
    double? closedLoseAmount,
    String? vendorName,
    String? vendorPhone,
    List<LeadHistorySalesOrder>? salesOrders,
    bool clearLossReason = false,
    bool clearCloseDate = false,
    bool clearFeedback = false,
  }) {
    return Lead(
      id: id ?? this.id,
      name: name ?? this.name,
      company: company ?? this.company,
      customerName: customerName ?? this.customerName,
      source: source ?? this.source,
      stage: stage ?? this.stage,
      stageLabel: stageLabel ?? this.stageLabel,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      owner: owner ?? this.owner,
      quotationNumber: quotationNumber ?? this.quotationNumber,
      value: value ?? this.value,
      rating: rating ?? this.rating,
      quotationFrozen: quotationFrozen ?? this.quotationFrozen,
      lossReason: clearLossReason ? null : (lossReason ?? this.lossReason),
      closeDate: clearCloseDate ? null : (closeDate ?? this.closeDate),
      feedbackNotes: clearFeedback
          ? null
          : (feedbackNotes ?? this.feedbackNotes),
      customerId: customerId ?? this.customerId,
      pipelineStatusId: pipelineStatusId ?? this.pipelineStatusId,
      campaignId: campaignId ?? this.campaignId,
      campaignChannelId: campaignChannelId ?? this.campaignChannelId,
      channelId: channelId ?? this.channelId,
      assignedUserId: assignedUserId ?? this.assignedUserId,
      fromSource: fromSource ?? this.fromSource,
      fromOther: fromOther ?? this.fromOther,
      number: number ?? this.number,
      amountClosed: amountClosed ?? this.amountClosed,
      closedLoseAmount: closedLoseAmount ?? this.closedLoseAmount,
      vendorName: vendorName ?? this.vendorName,
      vendorPhone: vendorPhone ?? this.vendorPhone,
      stageHistory: stageHistory ?? _stageHistory,
      attachments: attachments ?? _attachments,
      salesOrders: salesOrders ?? _salesOrders,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    company,
    customerName,
    source,
    stage,
    stageLabel,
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
    number,
    amountClosed,
    closedLoseAmount,
    vendorName,
    vendorPhone,
    stageHistory,
    attachments,
    salesOrders,
  ];
}

Object? _emptyToNull(String value) => value.trim().isEmpty ? null : value;
