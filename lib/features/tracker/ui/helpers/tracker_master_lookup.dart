import 'package:giroz_erp/features/tracker/data/models/tracker_models.dart';

/// Null-safe lookups; `MasterData.customer/product` throw when an id is unknown.
extension TrackerMasterLookup on MasterData {
  Customer? customerOrNull(String id) {
    return customers.where((customer) => customer.id == id).firstOrNull;
  }

  Product? productOrNull(String id) {
    return products.where((product) => product.id == id).firstOrNull;
  }

  PriceList? priceListOrNull(String id) {
    return priceLists.where((priceList) => priceList.id == id).firstOrNull;
  }
}
