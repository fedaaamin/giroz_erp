import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/crm/data/models/lead_filtter/lead_source_lookup.dart';
import 'package:giroz_erp/features/crm/data/models/lead_info/lead_card.dart';

class LeadAdvancedFilters extends Equatable {
  const LeadAdvancedFilters({
    this.query = '',
    this.salesPerson,
    this.customer,
    this.sourceId,
    this.campaignName,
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
  final String? sourceId;
  final String? campaignName;
  final String? campaignChannelId;
  final String? outsideChannelId;
  final String? fromOther;
  final DateTime? fromDate;
  final DateTime? toDate;

  /// Query params for `GET /api/leads/cards`.
  Map<String, dynamic> toQuery() {
    final source = LeadSourceLookup.toFromSource(sourceId);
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
      if (source > 0) 'sourceId': source,
      if (fromDate != null) 'StartDate': fromDate!.toIso8601String(),
      if (toDate != null) 'EndDate': toDate!.toIso8601String(),
    };
  }

  bool get isActive =>
      query.trim().isNotEmpty ||
      (salesPerson?.isNotEmpty ?? false) ||
      (customer?.isNotEmpty ?? false) ||
      (sourceId?.isNotEmpty ?? false) ||
      (campaignName?.isNotEmpty ?? false) ||
      (campaignChannelId?.isNotEmpty ?? false) ||
      (outsideChannelId?.isNotEmpty ?? false) ||
      (fromOther?.isNotEmpty ?? false) ||
      fromDate != null ||
      toDate != null;

  /// Client-side match on card **names** (ids already resolved upstream).
  bool matches(LeadCard card) {
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      final haystack = [
        card.customerName,
        card.title,
        card.quotationNumber,
        card.assignedUserName,
        card.source,
      ].join(' ').toLowerCase();
      if (!haystack.contains(q)) return false;
    }

    if (salesPerson != null && salesPerson!.isNotEmpty) {
      if (card.assignedUserName.toLowerCase() != salesPerson!.toLowerCase()) {
        return false;
      }
    }
    if (customer != null && customer!.isNotEmpty) {
      final byId =
          card.customerId.isNotEmpty && card.customerId == customer;
      final byName =
          card.customerName.toLowerCase() == customer!.toLowerCase() ||
          card.displayCustomerName.toLowerCase() == customer!.toLowerCase();
      if (!byId && !byName) return false;
    }
    if (sourceId != null &&
        sourceId!.isNotEmpty &&
        !LeadSourceLookup.matchesCard(sourceId!, card)) {
      return false;
    }
    if (campaignName != null && campaignName!.isNotEmpty) {
      if (!card.campaignName.toLowerCase().contains(
            campaignName!.toLowerCase(),
          ) &&
          !card.source.toLowerCase().contains(campaignName!.toLowerCase())) {
        return false;
      }
    }
    if (fromOther != null && fromOther!.trim().isNotEmpty) {
      if (!card.fromText
          .toLowerCase()
          .contains(fromOther!.trim().toLowerCase())) {
        return false;
      }
    }

    final created = card.createdAtUtc;
    if (created == null) {
      if (fromDate != null || toDate != null) return false;
      return true;
    }
    final day = DateTime(created.year, created.month, created.day);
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
    String? sourceId,
    String? campaignName,
    String? campaignChannelId,
    String? outsideChannelId,
    String? fromOther,
    DateTime? fromDate,
    DateTime? toDate,
    bool clearSalesPerson = false,
    bool clearCustomer = false,
    bool clearSourceId = false,
    bool clearCampaignName = false,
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
      sourceId: clearSourceId ? null : (sourceId ?? this.sourceId),
      campaignName:
          clearCampaignName ? null : (campaignName ?? this.campaignName),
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
        sourceId,
        campaignName,
        campaignChannelId,
        outsideChannelId,
        fromOther,
        fromDate,
        toDate,
      ];
}
