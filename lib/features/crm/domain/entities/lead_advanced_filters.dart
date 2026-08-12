import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_channel.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead_source_filter.dart';

class LeadAdvancedFilters extends Equatable {
  const LeadAdvancedFilters({
    this.query = '',
    this.salesPerson,
    this.customer,
    this.source,
    this.campaignName,
    this.campaignChannel,
    this.outsideChannel,
    this.fromDate,
    this.toDate,
  });

  static const empty = LeadAdvancedFilters();

  static const campaignNames = [
    'Instagram Ads',
    'Facebook Reach',
    'Outbound Calls',
  ];

  final String query;
  final String? salesPerson;
  final String? customer;
  final LeadSourceFilter? source;
  final String? campaignName;
  final LeadSourceChannel? campaignChannel;
  final LeadSourceChannel? outsideChannel;
  final DateTime? fromDate;
  final DateTime? toDate;

  bool get isActive =>
      query.trim().isNotEmpty ||
      (salesPerson?.isNotEmpty ?? false) ||
      (customer?.isNotEmpty ?? false) ||
      source != null ||
      (campaignName?.isNotEmpty ?? false) ||
      campaignChannel != null ||
      outsideChannel != null ||
      fromDate != null ||
      toDate != null;

  bool matches(Lead lead) {
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      final haystack = [
        lead.company,
        lead.name,
        lead.email,
        lead.quotationNumber ?? '',
        lead.owner,
        lead.source,
      ].join(' ').toLowerCase();
      if (!haystack.contains(q)) return false;
    }

    if (salesPerson != null &&
        salesPerson!.isNotEmpty &&
        lead.owner.toLowerCase() != salesPerson!.toLowerCase()) {
      return false;
    }
    if (customer != null &&
        customer!.isNotEmpty &&
        lead.company.toLowerCase() != customer!.toLowerCase()) {
      return false;
    }
    if (source != null && !source!.matches(lead.source)) {
      return false;
    }
    if (campaignName != null &&
        campaignName!.isNotEmpty &&
        !lead.source.toLowerCase().contains(campaignName!.toLowerCase())) {
      return false;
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
    DateTime? fromDate,
    DateTime? toDate,
    bool clearSalesPerson = false,
    bool clearCustomer = false,
    bool clearSource = false,
    bool clearCampaignName = false,
    bool clearCampaignChannel = false,
    bool clearOutsideChannel = false,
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
        fromDate,
        toDate,
      ];
}
