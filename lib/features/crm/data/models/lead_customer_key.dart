import 'package:giroz_erp/features/crm/data/models/lead.dart';

abstract final class LeadCustomerKey {
  static String key(Lead lead) {
    final customerId = lead.customerId.trim();
    if (customerId.isNotEmpty) return customerId.toLowerCase();
    final customerName = lead.customerName.trim();
    if (customerName.isNotEmpty) return customerName.toLowerCase();
    final name = lead.name.trim();
    if (name.isNotEmpty) return name.toLowerCase();
    return lead.id.trim().toLowerCase();
  }

  static String closedAmountId(Lead lead) {
    final customerId = lead.customerId.trim();
    if (customerId.isNotEmpty) return customerId;
    return lead.id.trim();
  }

  /// Card `ClosedAmount`, or `ClosedLoseAmount` when closed amount is 0.
  static double closedAmount(Lead lead) {
    if (lead.amountClosed != 0) return lead.amountClosed;
    return lead.closedLoseAmount;
  }

  /// Closed win and closed lose cards for one customer.
  static int closedLeadCount(List<Lead> leads, String customerId) {
    final id = customerId.trim();
    if (id.isEmpty) return 0;
    var count = 0;
    for (final lead in leads) {
      if (!lead.stage.isClosed) continue;
      if (closedAmountId(lead) != id) continue;
      count++;
    }
    return count;
  }

  /// Sum of closed card amounts for one customer. Win and lose both count.
  static double totalForCustomer(List<Lead> leads, String customerId) {
    final id = customerId.trim();
    if (id.isEmpty) return 0;
    var total = 0.0;
    for (final lead in leads) {
      if (!lead.stage.isClosed) continue;
      if (closedAmountId(lead) != id) continue;
      total += closedAmount(lead);
    }
    return total;
  }

  static bool matches(Lead a, Lead b) => key(a) == key(b);

  static String canonicalCompany(Lead lead) {
    final customerName = lead.displayCustomerName;
    if (customerName.isNotEmpty) return customerName;
    return lead.company.trim();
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
