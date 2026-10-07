import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/crm/data/models/lead.dart';
import 'package:giroz_erp/features/crm/data/models/lead_source_channel.dart';
import 'package:giroz_erp/features/crm/data/models/lead_source_filter.dart';

class LeadAdvancedFilters extends Equatable {
  const LeadAdvancedFilters({
    this.query = '',
    this.salesPerson,
    this.customer,
    this.source,
    this.campaignName,
    this.campaignChannel,
    this.outsideChannel,
    this.campaignChannelId,
    this.outsideChannelId,
    this.fromOther,
    this.fromDate,
    this.toDate,
  });

  static const empty = LeadAdvancedFilters();

  final String query;
  final String? salesPerson;
  final String? customer;
  final LeadSourceFilter? source;
  final String? campaignName;
  final LeadSourceChannel? campaignChannel;
  final LeadSourceChannel? outsideChannel;
  final String? campaignChannelId;
  final String? outsideChannelId;
  final String? fromOther;
  final DateTime? fromDate;
  final DateTime? toDate;

  /// Query params for `GET /api/leads/cards`.
  Map<String, dynamic> toQuery() {
    return {
      if (query.trim().isNotEmpty) 'SearchQuery': query.trim(),
      if (salesPerson != null && salesPerson!.isNotEmpty)
        'SalesId': salesPerson,
      if (customer != null && customer!.isNotEmpty) 'CustomerId': customer,
      if (campaignName != null && campaignName!.isNotEmpty)
        'CampaignId': campaignName,
      if (campaignChannelId != null && campaignChannelId!.isNotEmpty)
        'CampaignChannelId': campaignChannelId,
      if (outsideChannelId != null && outsideChannelId!.isNotEmpty)
        'channelsOutCampaignId': outsideChannelId,
      if (fromOther != null && fromOther!.trim().isNotEmpty)
        'FromOther': fromOther!.trim(),
      if (source != null) 'sourceId': source!.sourceId,
      if (fromDate != null) 'StartDate': fromDate!.toIso8601String(),
      if (toDate != null) 'EndDate': toDate!.toIso8601String(),
    };
  }

  bool get isActive =>
      query.trim().isNotEmpty ||
      (salesPerson?.isNotEmpty ?? false) ||
      (customer?.isNotEmpty ?? false) ||
      source != null ||
      (campaignName?.isNotEmpty ?? false) ||
      campaignChannel != null ||
      outsideChannel != null ||
      (campaignChannelId?.isNotEmpty ?? false) ||
      (outsideChannelId?.isNotEmpty ?? false) ||
      (fromOther?.isNotEmpty ?? false) ||
      fromDate != null ||
      toDate != null;

  bool matches(Lead lead) {
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      final haystack = [
        lead.company,
        lead.name,
        lead.quotationNumber ?? '',
        lead.owner,
        lead.source,
      ].join(' ').toLowerCase();
      if (!haystack.contains(q)) return false;
    }

    if (salesPerson != null && salesPerson!.isNotEmpty) {
      final byId = lead.assignedUserId.isNotEmpty &&
          lead.assignedUserId == salesPerson;
      final byName =
          lead.owner.toLowerCase() == salesPerson!.toLowerCase();
      if (!byId && !byName) return false;
    }
    if (customer != null && customer!.isNotEmpty) {
      final byId =
          lead.customerId.isNotEmpty && lead.customerId == customer;
      final byName =
          lead.company.toLowerCase() == customer!.toLowerCase();
      if (!byId && !byName) return false;
    }
    if (source != null) {
      if (lead.fromSource > 0) {
        if (lead.fromSource != source!.sourceId) return false;
      } else if (!source!.matches(lead.source)) {
        return false;
      }
    }
    if (campaignName != null && campaignName!.isNotEmpty) {
      final byId =
          lead.campaignId.isNotEmpty && lead.campaignId == campaignName;
      final byName =
          lead.source.toLowerCase().contains(campaignName!.toLowerCase());
      if (!byId && !byName) return false;
    }
    if (campaignChannelId != null &&
        campaignChannelId!.isNotEmpty &&
        lead.campaignChannelId != campaignChannelId) {
      return false;
    }
    if (outsideChannelId != null &&
        outsideChannelId!.isNotEmpty &&
        lead.channelId != outsideChannelId) {
      return false;
    }
    if (fromOther != null && fromOther!.trim().isNotEmpty) {
      if (!lead.fromOther
          .toLowerCase()
          .contains(fromOther!.trim().toLowerCase())) {
        return false;
      }
    }
    if (campaignChannel != null && !campaignChannel!.matches(lead.source)) {
      return false;
    }
    if (outsideChannel != null && !outsideChannel!.matches(lead.source)) {
      return false;
    }

    final day = DateTime(
      lead.createdAt.year,
      lead.createdAt.month,
      lead.createdAt.day,
    );
    if (fromDate != null) {
      final from = DateTime(fromDate!.year, fromDate!.month, fromDate!.day);
      if (day.isBefore(from)) return false;
    }
    if (toDate != null) {
      final to = DateTime(toDate!.year, toDate!.month, toDate!.day);
      if (day.isAfter(to)) return false;
    }

    return true;
  }

  LeadAdvancedFilters copyWith({
    String? query,
    String? salesPerson,
    String? customer,
    LeadSourceFilter? source,
    String? campaignName,
    LeadSourceChannel? campaignChannel,
    LeadSourceChannel? outsideChannel,
    String? campaignChannelId,
    String? outsideChannelId,
    String? fromOther,
    DateTime? fromDate,
    DateTime? toDate,
    bool clearSalesPerson = false,
    bool clearCustomer = false,
    bool clearSource = false,
    bool clearCampaignName = false,
    bool clearCampaignChannel = false,
    bool clearOutsideChannel = false,
    bool clearCampaignChannelId = false,
    bool clearOutsideChannelId = false,
    bool clearFromOther = false,
    bool clearFromDate = false,
    bool clearToDate = false,
  }) {
    return LeadAdvancedFilters(
      query: query ?? this.query,
      salesPerson:
          clearSalesPerson ? null : (salesPerson ?? this.salesPerson),
      customer: clearCustomer ? null : (customer ?? this.customer),
      source: clearSource ? null : (source ?? this.source),
      campaignName:
          clearCampaignName ? null : (campaignName ?? this.campaignName),
      campaignChannel: clearCampaignChannel
          ? null
          : (campaignChannel ?? this.campaignChannel),
      outsideChannel: clearOutsideChannel
          ? null
          : (outsideChannel ?? this.outsideChannel),
      campaignChannelId: clearCampaignChannelId
          ? null
          : (campaignChannelId ?? this.campaignChannelId),
      outsideChannelId: clearOutsideChannelId
          ? null
          : (outsideChannelId ?? this.outsideChannelId),
      fromOther: clearFromOther ? null : (fromOther ?? this.fromOther),
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
    );
  }

  @override
  List<Object?> get props => [
        query,
        salesPerson,
        customer,
        source,
        campaignName,
        campaignChannel,
        outsideChannel,
        campaignChannelId,
        outsideChannelId,
        fromOther,
        fromDate,
        toDate,
      ];
}
