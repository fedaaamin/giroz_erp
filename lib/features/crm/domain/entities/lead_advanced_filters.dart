import 'package:equatable/equatable.dart';
import 'package:giroz_erp/features/crm/domain/entities/lead.dart';

class LeadAdvancedFilters extends Equatable {
  const LeadAdvancedFilters({
    this.query = '',
    this.salesPerson,
    this.customer,
    this.source,
    this.fromText = '',
    this.channel,
  });

  static const empty = LeadAdvancedFilters();

  final String query;
  final String? salesPerson;
  final String? customer;
  final String? source;
  final String fromText;
  final String? channel;

  bool get isActive =>
      query.trim().isNotEmpty ||
      (salesPerson?.isNotEmpty ?? false) ||
      (customer?.isNotEmpty ?? false) ||
      (source?.isNotEmpty ?? false) ||
      fromText.trim().isNotEmpty ||
      (channel?.isNotEmpty ?? false);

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

    final from = fromText.trim().toLowerCase();
    if (from.isNotEmpty) {
      final haystack = [
        lead.company,
        lead.name,
        lead.email,
        lead.quotationNumber ?? '',
      ].join(' ').toLowerCase();
      if (!haystack.contains(from)) return false;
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
    if (source != null &&
        source!.isNotEmpty &&
        lead.source.toLowerCase() != source!.toLowerCase()) {
      return false;
    }
    if (channel != null &&
        channel!.isNotEmpty &&
        !lead.source.toLowerCase().contains(channel!.toLowerCase())) {
      return false;
    }
    return true;
  }

  LeadAdvancedFilters copyWith({
    String? query,
    String? salesPerson,
    String? customer,
    String? source,
    String? fromText,
    String? channel,
    bool clearSalesPerson = false,
    bool clearCustomer = false,
    bool clearSource = false,
    bool clearChannel = false,
  }) {
    return LeadAdvancedFilters(
      query: query ?? this.query,
      salesPerson:
          clearSalesPerson ? null : (salesPerson ?? this.salesPerson),
      customer: clearCustomer ? null : (customer ?? this.customer),
      source: clearSource ? null : (source ?? this.source),
      fromText: fromText ?? this.fromText,
      channel: clearChannel ? null : (channel ?? this.channel),
    );
  }

  @override
  List<Object?> get props =>
      [query, salesPerson, customer, source, fromText, channel];
}
