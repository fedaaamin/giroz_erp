import 'package:giroz_erp/features/crm/domain/entities/lead.dart';

abstract final class LeadCustomerKey {
  static String key(Lead lead) {
    final company = lead.company.trim();
    if (company.isNotEmpty) return company.toLowerCase();
    final name = lead.name.trim();
    if (name.isNotEmpty) return name.toLowerCase();
    return lead.id.trim().toLowerCase();
  }

  static bool matches(Lead a, Lead b) => key(a) == key(b);

  static String canonicalCompany(Lead lead) {
    final company = lead.company.trim();
    if (company.isNotEmpty) return company;
    return lead.name.trim();
  }

  static List<Lead> siblingsFor(Lead anchor, List<Lead> leads) {
    final anchorKey = key(anchor);
    return leads
        .where((e) => key(e) == anchorKey)
        .toList(growable: false)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static List<List<Lead>> groupByCustomer(List<Lead> leads) {
    final map = <String, List<Lead>>{};
    for (final lead in leads) {
      final customerKey = key(lead);
      map.putIfAbsent(customerKey, () => []).add(lead);
    }
    final groups = map.values.toList(growable: false);
    for (final group in groups) {
      group.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    groups.sort((a, b) => b.first.createdAt.compareTo(a.first.createdAt));
    return groups;
  }
}
