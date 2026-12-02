import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';

/// Delivery area derived from the customer catalog.
class TrackerArea {
  const TrackerArea({
    required this.id,
    required this.name,
    required this.nameEn,
  });

  final String id;
  final String name;
  final String nameEn;

  String label(bool isAr) => isAr ? name : (nameEn.isEmpty ? name : nameEn);
}

/// Pure helpers over the customer list (areas, filters, top debtor).
abstract final class TrackerCustomerCatalog {
  /// Unique areas, sorted by Arabic name.
  static List<TrackerArea> areasOf(List<Customer> customers) {
    final areasById = <String, TrackerArea>{};
    for (final customer in customers) {
      if (customer.areaId.isEmpty) continue;
      areasById.putIfAbsent(
        customer.areaId,
        () => TrackerArea(
          id: customer.areaId,
          name: customer.areaName,
          nameEn: customer.areaNameEn,
        ),
      );
    }
    return areasById.values.toList()..sort((a, b) => a.name.compareTo(b.name));
  }

  static List<Customer> inArea(List<Customer> customers, String? areaId) {
    if (areaId == null) return const [];
    return customers.where((customer) => customer.areaId == areaId).toList();
  }

  static List<Customer> inAreas(List<Customer> customers, Set<String> areaIds) {
    if (areaIds.isEmpty) return const [];
    return customers
        .where((customer) => areaIds.contains(customer.areaId))
        .toList();
  }

  /// Customers that can be drawn on a map.
  static List<Customer> withCoordinates(List<Customer> customers) {
    return customers
        .where((customer) => customer.lat != 0 || customer.lng != 0)
        .toList();
  }

  /// Id of the customer with the highest positive balance, or '' when none.
  static String topDebtCustomerId(Iterable<Customer> customers) {
    var topId = '';
    var topBalance = 0.0;
    for (final customer in customers) {
      if (customer.balance <= topBalance) continue;
      topBalance = customer.balance;
      topId = customer.id;
    }
    return topId;
  }
}
