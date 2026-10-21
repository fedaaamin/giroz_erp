import 'package:giroz_erp/features/sales/data/models/delivery/delivery.dart';

class DeliveryCreateResult {
  const DeliveryCreateResult({
    required this.delivery,
    this.message = '',
  });

  final Delivery delivery;
  final String message;
}
