import 'package:flutter_map/flutter_map.dart';
import 'package:flutter/material.dart';
import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';
import 'package:giroz_erp/features/tracker/logic/tracker_customer_catalog.dart';
import 'package:giroz_erp/features/tracker/ui/widgets/manager/customer_map_pin.dart';
import 'package:latlong2/latlong.dart';

/// One map marker per customer. Selected ones are blue, top debtor is red.
List<Marker> buildCustomerMarkers({
  required List<Customer> customers,
  required Set<String> selectedIds,
  required bool isAr,
  required String topOutstandingLabel,
  required ValueChanged<Customer> onTap,
}) {
  final topDebtId = TrackerCustomerCatalog.topDebtCustomerId(customers);
  return [
    for (final customer in customers)
      Marker(
        point: LatLng(customer.lat, customer.lng),
        width: 160,
        height: 72,
        alignment: Alignment.topCenter,
        child: CustomerMapPin(
          customer: customer,
          selected: selectedIds.contains(customer.id),
          isTopDebt: customer.id == topDebtId,
          isAr: isAr,
          topOutstandingLabel: topOutstandingLabel,
          onTap: () => onTap(customer),
        ),
      ),
  ];
}
